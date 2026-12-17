/**
 * Access revocation. `auth().revokeRefreshTokens(uid)` sets tokensValidAfterTime;
 * already issued ID tokens stay cryptographically valid for up to an hour, so
 * sensitive callables compare the token's auth_time with that timestamp.
 */
export function tokenRevoked(authTimeSec: unknown, tokensValidAfterTime: string | undefined | null): boolean {
  if (!tokensValidAfterTime) return false;
  const after = Date.parse(tokensValidAfterTime);
  if (Number.isNaN(after)) return false;
  if (typeof authTimeSec !== 'number') return true;
  return authTimeSec * 1000 < after - 1000; // 1 s tolerance (second precision)
}
