import { requireNotRevoked } from './session';
import { FieldValue, Timestamp } from 'firebase-admin/firestore';
import { HttpsError, onCall } from 'firebase-functions/v2/https';
import { bucket, db } from './admin';
import { ENFORCE_APP_CHECK } from './config';
import { ID_RE, logEvent, obj, reqString, requireAuth } from './common';
import { canInvite, canRemove, FamilyKind, isRole, maxMembers, Role } from './lib/family';
import { inviteExpiry, isExpired, isWellFormedToken, newInviteToken, sha256Hex } from './lib/tokens';

const famRef = (fid: string) => db().doc(`families/${fid}`);

/** Deletes every shared snapshot (doc + photo) a member placed in a family. */
export async function deleteMemberShares(fid: string, uid: string): Promise<void> {
  const shared = await db().collection(`families/${fid}/shared`).where('ownerId', '==', uid).get();
  const batch = db().batch();
  shared.docs.forEach((d) => batch.delete(d.ref));
  await batch.commit();
  await bucket().deleteFiles({ prefix: `families/${fid}/shared/${uid}_` });
}

/** Deletes a family, its shared content and open invitations. */
export async function deleteFamilyCascade(fid: string): Promise<void> {
  await db().recursiveDelete(famRef(fid));
  await bucket().deleteFiles({ prefix: `families/${fid}/` });
  const inv = await db().collection('invitations').where('familyId', '==', fid).get();
  const b = db().batch();
  inv.docs.forEach((d) => b.delete(d.ref));
  await b.commit();
}

/** Kullanıcının üye olduğu aileler (cihazlar arası keşif; kurallar istemcinin
 * üyeliğe göre sorgulamasına izin vermez). */
export const listMyFamilies = onCall({ enforceAppCheck: ENFORCE_APP_CHECK }, async (req) => {
  const uid = requireAuth(req);
  const snap = await db().collection('families')
    .where(`members.${uid}`, 'in', ['owner', 'admin', 'member', 'viewer']).limit(20).get();
  return { familyIds: snap.docs.map((d) => d.id) };
});

export const createFamily = onCall({ enforceAppCheck: ENFORCE_APP_CHECK }, async (req) => {
  const uid = requireAuth(req);
  const kind = reqString(obj(req.data), 'kind', 10) as FamilyKind;
  if (kind !== 'family' && kind !== 'couple') throw new HttpsError('invalid-argument', 'invalid_kind');
  const owned = await db().collection('families').where('ownerId', '==', uid).count().get();
  if (owned.data().count >= 3) throw new HttpsError('resource-exhausted', 'too_many_families');
  const ref = db().collection('families').doc();
  await ref.create({
    kind, ownerId: uid, members: { [uid]: 'owner' }, consents: { [uid]: false },
    createdAt: FieldValue.serverTimestamp(),
  });
  logEvent('family.created', { uid, familyId: ref.id, kind });
  return { familyId: ref.id };
});

export const inviteMember = onCall({ enforceAppCheck: ENFORCE_APP_CHECK }, async (req) => {
  const uid = requireAuth(req);
  const data = obj(req.data);
  const fid = reqString(data, 'familyId', 64, ID_RE);
  const role = data.role ?? 'member';
  if (!isRole(role)) throw new HttpsError('invalid-argument', 'invalid_role');
  const fam = await famRef(fid).get();
  if (!fam.exists) throw new HttpsError('not-found', 'family_not_found');
  const members = fam.get('members') as Record<string, Role>;
  const kind = fam.get('kind') as FamilyKind;
  if (!canInvite(members[uid], role, kind)) throw new HttpsError('permission-denied', 'not_allowed');
  if (Object.keys(members).length >= maxMembers(kind)) throw new HttpsError('resource-exhausted', 'family_full');

  const token = newInviteToken();
  const hash = sha256Hex(token);
  const expiresAt = inviteExpiry(new Date());
  await db().doc(`invitations/${hash}`).create({
    familyId: fid, role, invitedBy: uid, status: 'pending',
    expiresAt: Timestamp.fromDate(expiresAt), createdAt: FieldValue.serverTimestamp(),
  });
  logEvent('family.invited', { uid, familyId: fid, role });
  // The raw token is returned once (to share as a link) and never stored.
  return { token, inviteId: hash, expiresAt: expiresAt.toISOString() };
});

export const acceptInvitation = onCall({ enforceAppCheck: ENFORCE_APP_CHECK }, async (req) => {
  const uid = requireAuth(req);
  const token = obj(req.data).token;
  if (!isWellFormedToken(token)) throw new HttpsError('invalid-argument', 'invalid_token');
  const invRef = db().doc(`invitations/${sha256Hex(token)}`);
  const fid = await db().runTransaction(async (tx) => {
    const inv = await tx.get(invRef);
    if (!inv.exists || inv.get('status') !== 'pending') throw new HttpsError('not-found', 'invitation_invalid');
    if (isExpired((inv.get('expiresAt') as Timestamp).toDate(), new Date())) {
      tx.update(invRef, { status: 'expired' });
      return null;
    }
    const familyId = inv.get('familyId') as string;
    const fam = await tx.get(famRef(familyId));
    if (!fam.exists) throw new HttpsError('not-found', 'family_not_found');
    const members = fam.get('members') as Record<string, Role>;
    if (members[uid]) throw new HttpsError('already-exists', 'already_member');
    if (Object.keys(members).length >= maxMembers(fam.get('kind'))) {
      throw new HttpsError('resource-exhausted', 'family_full');
    }
    tx.update(famRef(familyId), {
      [`members.${uid}`]: inv.get('role'), [`consents.${uid}`]: false,
    });
    tx.update(invRef, { status: 'accepted', acceptedBy: uid, acceptedAt: FieldValue.serverTimestamp() });
    return familyId;
  });
  if (!fid) throw new HttpsError('deadline-exceeded', 'invitation_expired');
  logEvent('family.joined', { uid, familyId: fid });
  return { familyId: fid };
});

export const revokeInvitation = onCall({ enforceAppCheck: ENFORCE_APP_CHECK }, async (req) => {
  const uid = requireAuth(req);
  const inviteId = reqString(obj(req.data), 'inviteId', 64, /^[a-f0-9]{64}$/);
  const ref = db().doc(`invitations/${inviteId}`);
  const inv = await ref.get();
  if (!inv.exists) throw new HttpsError('not-found', 'invitation_invalid');
  const fam = await famRef(inv.get('familyId')).get();
  const role = (fam.get('members') as Record<string, Role> | undefined)?.[uid];
  if (role !== 'owner' && role !== 'admin' && inv.get('invitedBy') !== uid) {
    throw new HttpsError('permission-denied', 'not_allowed');
  }
  if (inv.get('status') === 'pending') await ref.update({ status: 'revoked' });
  return { revoked: true };
});

async function dropMember(fid: string, target: string): Promise<void> {
  await famRef(fid).update({
    [`members.${target}`]: FieldValue.delete(), [`consents.${target}`]: FieldValue.delete(),
  });
  await deleteMemberShares(fid, target);
}

export const removeMember = onCall({ enforceAppCheck: ENFORCE_APP_CHECK }, async (req) => {
  const uid = requireAuth(req);
  const data = obj(req.data);
  const fid = reqString(data, 'familyId', 64, ID_RE);
  const target = reqString(data, 'memberUid', 128);
  const fam = await famRef(fid).get();
  if (!fam.exists) throw new HttpsError('not-found', 'family_not_found');
  const members = fam.get('members') as Record<string, Role>;
  if (!canRemove(members[uid], members[target])) throw new HttpsError('permission-denied', 'not_allowed');
  await dropMember(fid, target);
  logEvent('family.removed', { uid, familyId: fid });
  return { removed: true };
});

export const transferOwnership = onCall({ enforceAppCheck: ENFORCE_APP_CHECK }, async (req) => {
  const uid = requireAuth(req);
  const data = obj(req.data);
  const fid = reqString(data, 'familyId', 64, ID_RE);
  const to = reqString(data, 'toUid', 128);
  await requireNotRevoked(req, uid);
  await db().runTransaction(async (tx) => {
    const fam = await tx.get(famRef(fid));
    const members = fam.get('members') as Record<string, Role> | undefined;
    if (!members || members[uid] !== 'owner') throw new HttpsError('permission-denied', 'not_allowed');
    if (!members[to] || to === uid) throw new HttpsError('invalid-argument', 'invalid_target');
    tx.update(famRef(fid), { ownerId: to, [`members.${to}`]: 'owner', [`members.${uid}`]: 'admin' });
  });
  return { transferred: true };
});

export const leaveFamily = onCall({ enforceAppCheck: ENFORCE_APP_CHECK }, async (req) => {
  const uid = requireAuth(req);
  const fid = reqString(obj(req.data), 'familyId', 64, ID_RE);
  const fam = await famRef(fid).get();
  const members = fam.get('members') as Record<string, Role> | undefined;
  if (!members?.[uid]) throw new HttpsError('not-found', 'not_member');
  if (members[uid] === 'owner') {
    if (Object.keys(members).length > 1) throw new HttpsError('failed-precondition', 'transfer_ownership_first');
    await deleteFamilyCascade(fid);
    return { left: true, deleted: true };
  }
  await dropMember(fid, uid);
  return { left: true, deleted: false };
});

/** Each adult's own consent for couple sharing; withdrawing closes it immediately. */
export const setCoupleConsent = onCall({ enforceAppCheck: ENFORCE_APP_CHECK }, async (req) => {
  const uid = requireAuth(req);
  const data = obj(req.data);
  const fid = reqString(data, 'familyId', 64, ID_RE);
  if (typeof data.consent !== 'boolean') throw new HttpsError('invalid-argument', 'invalid_consent');
  const fam = await famRef(fid).get();
  if (fam.get('kind') !== 'couple') throw new HttpsError('failed-precondition', 'not_a_couple');
  if (!(fam.get('members') as Record<string, Role>)[uid]) throw new HttpsError('permission-denied', 'not_member');
  await famRef(fid).update({ [`consents.${uid}`]: data.consent });
  if (!data.consent) await deleteMemberShares(fid, uid);
  return { consent: data.consent };
});
