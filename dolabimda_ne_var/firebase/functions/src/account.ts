import { FieldValue } from 'firebase-admin/firestore';
import { HttpsError, onCall } from 'firebase-functions/v2/https';
import { auth, bucket, db } from './admin';
import { ENFORCE_APP_CHECK } from './config';
import { logEvent, requireAuth } from './common';
import { deleteFamilyCascade, deleteMemberShares } from './family';
import { Role } from './lib/family';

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
  await deleteUserEverywhere(uid);
  logEvent('account.deleted', { uid });
  return { deleted: true };
});
