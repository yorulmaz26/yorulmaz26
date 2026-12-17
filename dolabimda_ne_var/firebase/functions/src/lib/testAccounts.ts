/**
 * Test-account cleanup selection (pure). Only accounts that match BOTH an
 * explicit email list supplied by the operator AND an allowed test domain are
 * selected; anything else is skipped. No wildcard "delete everyone" path.
 */
export interface AccountLike { uid: string; email?: string | null }

export function selectTestAccounts(
  users: AccountLike[], explicitEmails: string[], allowedDomains: string[],
): { selected: AccountLike[]; skipped: AccountLike[] } {
  const wanted = new Set(explicitEmails.map((e) => e.trim().toLowerCase()).filter(Boolean));
  const domains = allowedDomains.map((d) => d.trim().toLowerCase().replace(/^@/, '')).filter(Boolean);
  const selected: AccountLike[] = [];
  const skipped: AccountLike[] = [];
  for (const u of users) {
    const email = (u.email ?? '').toLowerCase();
    const domain = email.split('@')[1] ?? '';
    const ok = !!email && wanted.has(email) && domains.length > 0 && domains.includes(domain);
    (ok ? selected : skipped).push(u);
  }
  return { selected, skipped };
}

/** Refuses to run against anything that is not an emulator/demo project unless confirmed by exact id. */
export function projectAllowed(projectId: string, confirmProject: string | undefined, emulator: boolean): boolean {
  if (emulator || projectId.startsWith('demo-')) return true;
  return !!confirmProject && confirmProject === projectId;
}
