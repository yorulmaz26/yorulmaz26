export type Role = 'owner' | 'admin' | 'member' | 'viewer';
export type FamilyKind = 'family' | 'couple';

export const ROLES: Role[] = ['owner', 'admin', 'member', 'viewer'];
export const MAX_FAMILY_MEMBERS = 8;
export const MAX_COUPLE_MEMBERS = 2;

export function isRole(v: unknown): v is Role { return typeof v === 'string' && (ROLES as string[]).includes(v); }

export function maxMembers(kind: FamilyKind): number {
  return kind === 'couple' ? MAX_COUPLE_MEMBERS : MAX_FAMILY_MEMBERS;
}

/** Only owner/admin invite; nobody can invite a second owner; couples invite plain members. */
export function canInvite(actor: Role | undefined, invitedRole: Role, kind: FamilyKind): boolean {
  if (actor !== 'owner' && actor !== 'admin') return false;
  if (invitedRole === 'owner') return false;
  if (kind === 'couple') return invitedRole === 'member' && actor === 'owner';
  return actor === 'owner' || invitedRole !== 'admin';
}

/** Owner removes anyone but themselves; admin removes member/viewer only. */
export function canRemove(actor: Role | undefined, target: Role | undefined): boolean {
  if (!actor || !target || target === 'owner') return false;
  if (actor === 'owner') return true;
  return actor === 'admin' && (target === 'member' || target === 'viewer');
}

/** Couple sharing is open only while both adults have consented. */
export function coupleSharingOpen(members: Record<string, Role>, consents: Record<string, boolean>): boolean {
  const uids = Object.keys(members);
  return uids.length === 2 && uids.every((u) => consents[u] === true);
}
