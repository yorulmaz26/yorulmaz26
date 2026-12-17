import { test } from 'node:test';
import assert from 'node:assert/strict';
import { hasPremium, mapSubscription } from '../lib/entitlement';

const now = new Date('2026-12-17T10:00:00Z');
const future = '2027-01-17T10:00:00Z';
const past = '2026-12-01T10:00:00Z';
const sub = (state: string, expiry = future, extra: object = {}) => ({
  subscriptionState: state,
  acknowledgementState: 'ACKNOWLEDGEMENT_STATE_ACKNOWLEDGED',
  lineItems: [{ productId: 'premium_monthly', expiryTime: expiry, autoRenewingPlan: { autoRenewEnabled: true } }],
  ...extra,
});

test('active and grace grant access', () => {
  for (const s of ['SUBSCRIPTION_STATE_ACTIVE', 'SUBSCRIPTION_STATE_IN_GRACE_PERIOD']) {
    assert.equal(mapSubscription(sub(s), now).active, true, s);
  }
});

test('canceled keeps access until expiry, then not', () => {
  const c = mapSubscription(sub('SUBSCRIPTION_STATE_CANCELED'), now);
  assert.equal(c.state, 'canceled');
  assert.equal(c.active, true);
  assert.equal(c.autoRenewing, false);
  assert.equal(mapSubscription(sub('SUBSCRIPTION_STATE_CANCELED', past), now).active, false);
});

test('on hold, paused, pending, expired deny access', () => {
  for (const [s, want] of [
    ['SUBSCRIPTION_STATE_ON_HOLD', 'on_hold'], ['SUBSCRIPTION_STATE_PAUSED', 'paused'],
    ['SUBSCRIPTION_STATE_PENDING', 'pending'], ['SUBSCRIPTION_STATE_EXPIRED', 'expired'],
  ]) {
    const m = mapSubscription(sub(s), now);
    assert.equal(m.state, want);
    assert.equal(m.active, false, s);
  }
});

test('refund/revocation removes access even before expiry', () => {
  const m = mapSubscription(sub('SUBSCRIPTION_STATE_ACTIVE'), now, { revoked: true });
  assert.equal(m.state, 'revoked');
  assert.equal(m.active, false);
});

test('unknown product is rejected', () => {
  const m = mapSubscription(sub('SUBSCRIPTION_STATE_ACTIVE'), now, { allowedProducts: ['premium_yearly'] });
  assert.equal(m.productId, null);
  assert.equal(m.active, false);
});

test('pending acknowledgement is flagged only for granted states', () => {
  const pend = { acknowledgementState: 'ACKNOWLEDGEMENT_STATE_PENDING' };
  assert.equal(mapSubscription(sub('SUBSCRIPTION_STATE_ACTIVE', future, pend), now).needsAcknowledge, true);
  assert.equal(mapSubscription(sub('SUBSCRIPTION_STATE_PENDING', future, pend), now).needsAcknowledge, false);
});

test('hasPremium needs active and unexpired', () => {
  assert.equal(hasPremium([{ active: true, expiresAt: new Date(future) }], now), true);
  assert.equal(hasPremium([{ active: true, expiresAt: new Date(past) }], now), false);
  assert.equal(hasPremium([{ active: 'true', expiresAt: new Date(future) }], now), false);
  assert.equal(hasPremium([], now), false);
});
