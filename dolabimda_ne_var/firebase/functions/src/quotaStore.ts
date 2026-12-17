import { FieldValue, Timestamp } from 'firebase-admin/firestore';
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

/** Atomically consumes one unit; throws resource-exhausted with reset info. */
export async function consumeQuota(uid: string, feature: QuotaFeature, now = new Date()): Promise<QuotaTicket> {
  const tier: Tier = (await isPremium(uid, now)) ? 'premium' : 'free';
  const cfg = mergeQuotaConfig((await db().doc('config/quotas').get()).data());
  const ref = db().doc(`users/${uid}/usage/${periodKeys(now).month}`);
  const res = await db().runTransaction(async (tx) => {
    const snap = await tx.get(ref);
    const r = consume(snap.get(feature) as FeatureUsage | undefined, cfg[tier][feature], now);
    if (r.allowed) tx.set(ref, { [feature]: r.next, updatedAt: FieldValue.serverTimestamp() }, { merge: true });
    return r;
  });
  if (!res.allowed) {
    throw new HttpsError('resource-exhausted', res.reason!, {
      remainingDay: res.remainingDay, remainingMonth: res.remainingMonth,
      dayReset: res.dayReset, monthReset: res.monthReset, tier,
    });
  }
  return { uid, feature, consumedAt: now, tier, remainingDay: res.remainingDay,
    remainingMonth: res.remainingMonth, dayReset: res.dayReset, monthReset: res.monthReset };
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
