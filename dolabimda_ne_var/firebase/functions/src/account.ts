import { DocumentReference, FieldValue, Timestamp } from 'firebase-admin/firestore';
import { onSchedule } from 'firebase-functions/v2/scheduler';
import { HttpsError, onCall } from 'firebase-functions/v2/https';
import { auth, bucket, db } from './admin';
import { ENFORCE_APP_CHECK } from './config';
import { logEvent, requireAuth } from './common';
import { deleteFamilyCascade, deleteMemberShares } from './family';
import { Role } from './lib/family';
import { requireNotRevoked } from './session';
import { EXPORT_MAX_DOCS, EXPORT_RETENTION_DAYS, EXPORT_SKIP_COLLECTIONS, exportFileName, toPlain } from './lib/exportShape';

export const RECENT_LOGIN_SECONDS = 5 * 60;

/** True when the ID token's auth_time is within the re-authentication window. */
export function recentlyAuthenticated(authTimeSec: unknown, nowMs: number): boolean {
  return typeof authTimeSec === 'number' && nowMs / 1000 - authTimeSec <= RECENT_LOGIN_SECONDS;
}

/** Full server-side deletion. Order: jobs → shared spaces → polls → user data → files → Auth. */
export async function deleteUserEverywhere(uid: string): Promise<void> {
  // 1) Stop running try-on jobs (no refund needed: the account goes away).
  const jobs = await db().collection(`users/${uid}/tryOnJobs`).where('status', 'in', ['queued', 'running']).get();
  for (const j of jobs.docs) await j.ref.update({ status: 'cancelled', updatedAt: FieldValue.serverTimestamp() });

  // 2) Families: owned ones are deleted (members lose access); elsewhere membership + shares go.
  const fams = await db().collection('families').where(`members.${uid}`, 'in', ['owner', 'admin', 'member', 'viewer']).get();
  for (const f of fams.docs) {
    const role = (f.get('members') as Record<string, Role>)[uid];
    if (role === 'owner') {
      await deleteFamilyCascade(f.id);
    } else {
      await f.ref.update({ [`members.${uid}`]: FieldValue.delete(), [`consents.${uid}`]: FieldValue.delete() });
      await deleteMemberShares(f.id, uid);
    }
  }
  const invites = await db().collection('invitations').where('invitedBy', '==', uid).get();
  for (const i of invites.docs) await i.ref.delete();

  // 3) Polls they own (with votes/results) and their votes in other polls.
  const polls = await db().collection('polls').where('ownerId', '==', uid).get();
  for (const p of polls.docs) await db().recursiveDelete(p.ref);
  const votes = await db().collectionGroup('votes').where('voterUid', '==', uid).get();
  for (const v of votes.docs) await v.ref.delete();

  // 4) Purchase token links (entitlements are deleted with the user tree).
  const links = await db().collection('purchaseTokens').where('uid', '==', uid).get();
  for (const l of links.docs) await l.ref.delete();

  // 5) User tree (synced data, usage, entitlements, jobs) and Storage files.
  await db().recursiveDelete(db().doc(`users/${uid}`));
  await bucket().deleteFiles({ prefix: `users/${uid}/` });

  // 6) Auth last, so a failure above can be retried by the same signed-in user.
  await auth().deleteUser(uid);
}

export const deleteAccount = onCall({ enforceAppCheck: ENFORCE_APP_CHECK, timeoutSeconds: 540 }, async (req) => {
  const uid = requireAuth(req);
  if (!recentlyAuthenticated(req.auth?.token.auth_time, Date.now())) {
    throw new HttpsError('failed-precondition', 'recent_login_required');
  }
  await requireNotRevoked(req, uid);
  await deleteUserEverywhere(uid);
  logEvent('account.deleted', { uid });
  return { deleted: true };
});

/** "Sign out on all devices": revokes refresh tokens; sensitive callables then reject old sessions. */
export const revokeMySessions = onCall({ enforceAppCheck: ENFORCE_APP_CHECK }, async (req) => {
  const uid = requireAuth(req);
  await auth().revokeRefreshTokens(uid);
  logEvent('account.sessions_revoked', { uid });
  return { revoked: true };
});

async function dumpTree(ref: DocumentReference, out: Record<string, unknown>, budget: { left: number }): Promise<void> {
  for (const col of await ref.listCollections()) {
    if (EXPORT_SKIP_COLLECTIONS.has(col.id)) continue;
    const snap = await col.get();
    const docs: Record<string, unknown> = {};
    for (const d of snap.docs) {
      if (budget.left-- <= 0) throw new HttpsError('resource-exhausted', 'export_too_large');
      const sub: Record<string, unknown> = {};
      await dumpTree(d.ref, sub, budget);
      docs[d.id] = Object.keys(sub).length ? { data: toPlain(d.data()), subcollections: sub } : toPlain(d.data());
    }
    out[col.id] = docs;
  }
}

/**
 * Exports everything the backend stores about the caller (account doc, synced
 * data, usage, entitlements, AI usage log, try-on jobs, family memberships,
 * polls and votes, list of stored files) as JSON into the caller's own
 * Storage folder; the app downloads it with the Storage SDK. Device-only data
 * is exported by the app itself (Profile › Privacy › Export).
 */
export const exportMyData = onCall({ enforceAppCheck: ENFORCE_APP_CHECK, timeoutSeconds: 300, memory: '1GiB' },
  async (req) => {
    const uid = requireAuth(req);
    await requireNotRevoked(req, uid);
    const now = new Date();
    const userRef = db().doc(`users/${uid}`);
    const userSnap = await userRef.get();
    const tree: Record<string, unknown> = {};
    await dumpTree(userRef, tree, { left: EXPORT_MAX_DOCS });
    const fams = await db().collection('families')
      .where(`members.${uid}`, 'in', ['owner', 'admin', 'member', 'viewer']).get();
    const polls = await db().collection('polls').where('ownerId', '==', uid).get();
    const votes = await db().collectionGroup('votes').where('voterUid', '==', uid).get();
    const [files] = await bucket().getFiles({ prefix: `users/${uid}/` });
    const payload = {
      format: 'closetnexa-cloud-export', version: 1, exportedAt: now.toISOString(), uid,
      account: toPlain(userSnap.data() ?? null),
      data: tree,
      families: fams.docs.map((f) => ({ id: f.id, kind: f.get('kind') ?? null,
        role: (f.get('members') as Record<string, string>)[uid] })),
      pollsOwned: polls.docs.map((p) => ({ id: p.id, ...(toPlain(p.data()) as object) })),
      votes: votes.docs.map((v) => ({ poll: v.ref.parent.parent?.id ?? null, ...(toPlain(v.data()) as object) })),
      files: files.filter((f) => !f.name.startsWith(`users/${uid}/exports/`))
        .map((f) => ({ path: f.name, size: Number(f.metadata.size ?? 0), contentType: f.metadata.contentType ?? null })),
    };
    const path = `users/${uid}/exports/${exportFileName(now)}`;
    await bucket().file(path).save(JSON.stringify(payload, null, 2), {
      contentType: 'application/json', resumable: false,
      metadata: { cacheControl: 'private, max-age=0, no-store' },
    });
    logEvent('account.exported', { uid });
    return { path, expiresInDays: EXPORT_RETENTION_DAYS };
  });

/** Daily: deletes expired AI cache/idempotency entries and old export files. */
export const sweepExpiredData = onSchedule('every 24 hours', async () => {
  const now = Timestamp.now();
  let removed = 0;
  for (const cg of ['aiCache', 'aiRequests']) {
    for (;;) {
      const snap = await db().collectionGroup(cg).where('expiresAt', '<', now).limit(400).get();
      if (snap.empty) break;
      const b = db().batch();
      snap.docs.forEach((d) => b.delete(d.ref));
      await b.commit();
      removed += snap.size;
      if (snap.size < 400) break;
    }
  }
  const [files] = await bucket().getFiles({ matchGlob: 'users/*/exports/**' });
  const cutoff = Date.now() - EXPORT_RETENTION_DAYS * 86_400_000;
  let exports = 0;
  for (const f of files) {
    const t = Date.parse(String(f.metadata.timeCreated ?? ''));
    if (!Number.isNaN(t) && t < cutoff) { await f.delete({ ignoreNotFound: true }); exports++; }
  }
  logEvent('data.sweep', { aiEntries: removed, exports });
});
