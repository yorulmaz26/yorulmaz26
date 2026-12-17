import { test } from 'node:test';
import assert from 'node:assert/strict';
import { roundCoord, validLatLon, weatherCacheKey } from '../lib/geo';
import { shouldProcess, STALE_PROCESSING_MS } from '../lib/idempotency';
import { aggregateVotes } from '../lib/polls';
import { breakerIsOpen, breakerRecord, BREAKER_THRESHOLD, BreakerState, rateLimitStep } from '../lib/rateLimit';
import { inviteExpiry, isExpired, isWellFormedToken, newInviteToken, sha256Hex } from '../lib/tokens';
import { canInvite, canRemove, coupleSharingOpen } from '../lib/family';

test('coordinates are rounded to 0.1 degree', () => {
  assert.equal(roundCoord(41.0137), 41);
  assert.equal(roundCoord(28.9784), 29);
  assert.equal(roundCoord(12.36), 12.4);
  assert.equal(weatherCacheKey(41.0137, 28.9484, '2026-12-17'), '41.0_28.9_2026-12-17');
  assert.equal(validLatLon(91, 0), false);
  assert.equal(validLatLon('1', 2), false);
  assert.equal(validLatLon(41, 29), true);
  assert.throws(() => roundCoord(NaN));
});

test('invitation tokens: only the hash is stored, 7 day expiry', () => {
  const t = newInviteToken();
  assert.ok(isWellFormedToken(t));
  assert.equal(sha256Hex(t).length, 64);
  assert.notEqual(sha256Hex(t), t);
  assert.equal(sha256Hex('abc'), 'ba7816bf8f01cfea414140de5dae2223b00361a396177a9cb410ff61f20015ad');
  const now = new Date('2026-12-17T00:00:00Z');
  const exp = inviteExpiry(now);
  assert.equal(exp.toISOString(), '2026-12-24T00:00:00.000Z');
  assert.equal(isExpired(exp, now), false);
  assert.equal(isExpired(exp, new Date('2026-12-24T00:00:00Z')), true);
  assert.equal(isExpired(null, now), true);
  assert.equal(isWellFormedToken('../../x'), false);
});

test('idempotency: done never reprocessed, stale claim retried', () => {
  assert.equal(shouldProcess(undefined, 1000), true);
  assert.equal(shouldProcess({ status: 'done', startedAt: 0 }, 1e12), false);
  assert.equal(shouldProcess({ status: 'processing', startedAt: 1000 }, 2000), false);
  assert.equal(shouldProcess({ status: 'processing', startedAt: 0 }, STALE_PROCESSING_MS + 1), true);
});

test('poll aggregation counts only valid votes and keeps ties', () => {
  assert.deepEqual(aggregateVotes([0, 1, 1, 0, 5, -1, 'x', 1.5], 3), { counts: [2, 2, 0], total: 4, leaders: [0, 1] });
  assert.deepEqual(aggregateVotes([], 2), { counts: [0, 0], total: 0, leaders: [] });
});

test('rate limit window', () => {
  let s = rateLimitStep(undefined, 0, 2);
  s = rateLimitStep(s.next, 10, 2);
  const blocked = rateLimitStep(s.next, 20, 2);
  assert.equal(blocked.allowed, false);
  assert.equal(blocked.retryAfterMs, 59_980);
  assert.equal(rateLimitStep(blocked.next, 60_000, 2).allowed, true);
});

test('circuit breaker opens after threshold and closes on success', () => {
  let b: BreakerState | undefined;
  for (let i = 0; i < BREAKER_THRESHOLD - 1; i++) b = breakerRecord(b, false, 1000);
  assert.equal(breakerIsOpen(b, 2000), false);
  b = breakerRecord(b, false, 1000);
  assert.equal(breakerIsOpen(b, 2000), true);
  assert.equal(breakerIsOpen(b, 1000 + 5 * 60_000 + 1), false);
  assert.equal(breakerIsOpen(breakerRecord(b, true, 2000), 2000), false);
});

test('family roles', () => {
  assert.equal(canInvite('owner', 'admin', 'family'), true);
  assert.equal(canInvite('admin', 'admin', 'family'), false);
  assert.equal(canInvite('admin', 'member', 'family'), true);
  assert.equal(canInvite('member', 'viewer', 'family'), false);
  assert.equal(canInvite('owner', 'owner', 'family'), false);
  assert.equal(canInvite('owner', 'viewer', 'couple'), false);
  assert.equal(canRemove('owner', 'admin'), true);
  assert.equal(canRemove('admin', 'admin'), false);
  assert.equal(canRemove('admin', 'owner'), false);
  assert.equal(canRemove('member', 'viewer'), false);
  assert.equal(coupleSharingOpen({ a: 'owner', b: 'member' }, { a: true, b: true }), true);
  assert.equal(coupleSharingOpen({ a: 'owner', b: 'member' }, { a: true, b: false }), false);
  assert.equal(coupleSharingOpen({ a: 'owner' }, { a: true }), false);
});
