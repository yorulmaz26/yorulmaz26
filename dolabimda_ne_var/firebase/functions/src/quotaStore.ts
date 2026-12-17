import { FieldValue, Timestamp, Transaction } from 'firebase-admin/firestore';
import { HttpsError } from 'firebase-functions/v2/https';
import { db } from './admin';
import { hasPremium } from './lib/entitlement';
import { consume, FeatureUsage, mergeQuotaConfig, periodKeys, QuotaFeature, refund, Tier } from './lib/quota';

export async function isPremium(uid: string, now = new Date()): Promise<boolean> {
  const snap = await db().collection(`users/${uid}/entitlements`).where('active', '==', true).get();
  return hasPremium(snap.docs.map((d) => ({
    active: d.get('active'),
    expiresAt: (d.get('expiresAt') as Timestamp | undefined)?.toDate() ?? null,
  })), now);
}

export interface QuotaTicket {
  uid: string; feature: QuotaFeature; consumedAt: Date;
  remainingDay: number; remainingMonth: number; dayReset: string; monthReset: string; tier: Tier;
}

/** Tier and limits are read outside the transaction (entitlements are backend-written). */
export async function quotaContext(uid: string, now = new Date()): Promise<{ tier: Tier; cfg: ReturnType<typeof mergeQuotaConfig> }> {
  const tier: Tier = (await isPremium(uid, now)) ? 'premium' : 'free';
  const cfg = mergeQuotaConfig((await db().doc('config/quotas').get()).data());
  return { tier, cfg };
}

/**
 * Reads usage inside `tx` (call before any write in the same transaction) and
 * returns a writer. Lets callers combine quota with an idempotency marker or
 * job creation atomically, so a retried request is never charged twice.
 */
export async function consumeInTx(
  tx: Transaction, uid: string, feature: QuotaFeature,
  ctx: { tier: Tier; cfg: ReturnType<typeof mergeQuotaConfig> }, now = new Date(),
) {
  const ref = db().doc(`users/${uid}/usage/${periodKeys(now).month}`);
  const snap = await tx.get(ref);
  const r = consume(snap.get(feature) as FeatureUsage | undefined, ctx.cfg[ctx.tier][feature], now);
  const ticket: QuotaTicket = { uid, feature, consumedAt: now, tier: ctx.tier, remainingDay: r.remainingDay,
    remainingMonth: r.remainingMonth, dayReset: r.dayReset, monthReset: r.monthReset };
  return {
    result: r, ticket,
    write: () => { if (r.allowed) tx.set(ref, { [feature]: r.next, updatedAt: FieldValue.serverTimestamp() }, { merge: true }); },
  };
}

export function quotaError(t: QuotaTicket, reason: string): HttpsError {
  return new HttpsError('resource-exhausted', reason, {
    remainingDay: t.remainingDay, remainingMonth: t.remainingMonth,
    dayReset: t.dayReset, monthReset: t.monthReset, tier: t.tier,
  });
}

/** Atomically consumes one unit; throws resource-exhausted with reset info. */
export async function consumeQuota(uid: string, feature: QuotaFeature, now = new Date()): Promise<QuotaTicket> {
  const ctx = await quotaContext(uid, now);
  const res = await db().runTransaction(async (tx) => {
    const c = await consumeInTx(tx, uid, feature, ctx, now);
    c.write();
    return c;
  });
  if (!res.result.allowed) throw quotaError(res.ticket, res.result.reason!);
  return res.ticket;
}

/** Gives a unit back after a failed provider call (failures never cost quota). */
export async function refundQuota(t: QuotaTicket, now = new Date()): Promise<void> {
  const ref = db().doc(`users/${t.uid}/usage/${periodKeys(t.consumedAt).month}`);
  await db().runTransaction(async (tx) => {
    const snap = await tx.get(ref);
    if (!snap.exists) return;
    const next = refund(snap.get(t.feature) as FeatureUsage | undefined, t.consumedAt, now);
    tx.set(ref, { [t.feature]: next, updatedAt: FieldValue.serverTimestamp() }, { merge: true });
  });
}
