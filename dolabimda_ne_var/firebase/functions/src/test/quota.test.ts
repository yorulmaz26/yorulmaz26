import { test } from 'node:test';
import assert from 'node:assert/strict';
import { consume, DEFAULT_QUOTAS, mergeQuotaConfig, periodKeys, refund, resetDates } from '../lib/quota';

const now = new Date('2026-12-17T10:00:00Z');
const lim = { daily: 2, monthly: 3 };

test('consume decrements remaining and records the day', () => {
  const r = consume(undefined, lim, now);
  assert.equal(r.allowed, true);
  assert.deepEqual(r.next, { month: 1, days: { '2026-12-17': 1 } });
  assert.equal(r.remainingDay, 1);
  assert.equal(r.remainingMonth, 2);
  assert.equal(r.dayReset, '2026-12-18T00:00:00.000Z');
  assert.equal(r.monthReset, '2027-01-01T00:00:00.000Z');
});

test('daily limit blocks without changing usage', () => {
  const r1 = consume(undefined, lim, now);
  const r2 = consume(r1.next, lim, now);
  const r3 = consume(r2.next, lim, now);
  assert.equal(r3.allowed, false);
  assert.equal(r3.reason, 'daily_limit');
  assert.deepEqual(r3.next, r2.next);
  assert.equal(r3.remainingDay, 0);
});

test('monthly limit wins over a fresh day', () => {
  const r = consume({ month: 3, days: { '2026-12-16': 2 } }, lim, now);
  assert.equal(r.allowed, false);
  assert.equal(r.reason, 'monthly_limit');
  assert.equal(r.remainingMonth, 0);
});

test('old day counters are dropped; a new day resets daily usage', () => {
  const r = consume({ month: 1, days: { '2026-12-16': 2 } }, lim, now);
  assert.equal(r.allowed, true);
  assert.deepEqual(r.next.days, { '2026-12-17': 1 });
});

test('refund gives back a unit, never below zero, not across months', () => {
  const u = consume(undefined, lim, now).next;
  assert.deepEqual(refund(u, now, now), { month: 0, days: { '2026-12-17': 0 } });
  assert.deepEqual(refund({ month: 0, days: {} }, now, now), { month: 0, days: {} });
  assert.deepEqual(refund(u, now, new Date('2027-01-02T00:00:00Z')), u);
});

test('config merge keeps defaults for missing/invalid values', () => {
  const c = mergeQuotaConfig({ free: { chat: { daily: 9, monthly: -1 } }, premium: 'x' });
  assert.equal(c.free.chat.daily, 9);
  assert.equal(c.free.chat.monthly, DEFAULT_QUOTAS.free.chat.monthly);
  assert.deepEqual(c.premium, DEFAULT_QUOTAS.premium);
  assert.deepEqual(mergeQuotaConfig(null), DEFAULT_QUOTAS);
});

test('period keys and reset at year end', () => {
  const d = new Date('2026-12-31T23:59:00Z');
  assert.deepEqual(periodKeys(d), { day: '2026-12-31', month: '2026-12' });
  assert.equal(resetDates(d).dayReset.toISOString(), '2027-01-01T00:00:00.000Z');
});
