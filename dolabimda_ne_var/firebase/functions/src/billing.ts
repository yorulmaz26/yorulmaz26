import { FieldValue, Timestamp } from 'firebase-admin/firestore';
import { google } from 'googleapis';
import { onCall, HttpsError } from 'firebase-functions/v2/https';
import { onMessagePublished } from 'firebase-functions/v2/pubsub';
import { db } from './admin';
import { ENFORCE_APP_CHECK, PLAY_PACKAGE_NAME, PREMIUM_PRODUCT_IDS, csv } from './config';
import { logEvent, obj, reqString, requireAuth } from './common';
import { mapSubscription, SubscriptionV2Like } from './lib/entitlement';
import { shouldProcess, Marker } from './lib/idempotency';
import { sha256Hex } from './lib/tokens';

const SCOPE = 'https://www.googleapis.com/auth/androidpublisher';

function billingConfig(): { pkg: string; products: string[] } {
  const pkg = PLAY_PACKAGE_NAME.value();
  const products = csv(PREMIUM_PRODUCT_IDS.value());
  if (!pkg || products.length === 0) throw new HttpsError('failed-precondition', 'billing_not_configured');
  return { pkg, products };
}

function publisher() {
  // Default service account via ADC; no key file in the repository.
  const auth = new google.auth.GoogleAuth({ scopes: [SCOPE] });
  return google.androidpublisher({ version: 'v3', auth });
}

async function fetchSubscription(pkg: string, token: string): Promise<SubscriptionV2Like & { linkedPurchaseToken?: string | null }> {
  const res = await publisher().purchases.subscriptionsv2.get({ packageName: pkg, token });
  return res.data as SubscriptionV2Like & { linkedPurchaseToken?: string | null };
}

/**
 * Verifies a token, enforces token↔uid ownership and writes the entitlement.
 * Returns the mapped entitlement (as plain JSON) for the client UI.
 */
export async function applyPurchase(uid: string, token: string, opts: { revoked?: boolean } = {}) {
  const { pkg, products } = billingConfig();
  const sub = await fetchSubscription(pkg, token);
  const now = new Date();
  const m = mapSubscription(sub, now, { revoked: opts.revoked, allowedProducts: products });
  if (!m.productId) throw new HttpsError('invalid-argument', 'unknown_product');
  const tokenHash = sha256Hex(token);
  const linkRef = db().doc(`purchaseTokens/${tokenHash}`);
  const entRef = db().doc(`users/${uid}/entitlements/${m.productId}`);
  const linkedHash = sub.linkedPurchaseToken ? sha256Hex(sub.linkedPurchaseToken) : null;

  await db().runTransaction(async (tx) => {
    const link = await tx.get(linkRef);
    const owner = link.get('uid') as string | undefined;
    // A purchase token belongs to exactly one account (anti-fraud / sharing).
    if (owner && owner !== uid) throw new HttpsError('permission-denied', 'token_owned_by_other_account');
    if (linkedHash) {
      const prev = await tx.get(db().doc(`purchaseTokens/${linkedHash}`));
      const prevOwner = prev.get('uid') as string | undefined;
      if (prevOwner && prevOwner !== uid) throw new HttpsError('permission-denied', 'token_owned_by_other_account');
    }
    tx.set(linkRef, { uid, productId: m.productId, updatedAt: FieldValue.serverTimestamp() }, { merge: true });
    tx.set(entRef, {
      productId: m.productId,
      active: m.active,
      state: m.state,
      expiresAt: m.expiresAt ? Timestamp.fromDate(m.expiresAt) : null,
      autoRenewing: m.autoRenewing,
      purchaseTokenHash: tokenHash,
      source: 'google_play',
      updatedAt: FieldValue.serverTimestamp(),
    }, { merge: true });
  });

  if (m.needsAcknowledge) {
    await publisher().purchases.subscriptions.acknowledge({
      packageName: pkg, subscriptionId: m.productId, token, requestBody: {},
    });
  }
  logEvent('billing.applied', { uid, productId: m.productId, state: m.state, active: m.active });
  return {
    productId: m.productId, state: m.state, active: m.active,
    expiresAt: m.expiresAt?.toISOString() ?? null, autoRenewing: m.autoRenewing,
  };
}

export const verifyPurchase = onCall({ enforceAppCheck: ENFORCE_APP_CHECK }, async (req) => {
  const uid = requireAuth(req);
  const data = obj(req.data);
  const token = reqString(data, 'purchaseToken', 4096);
  return applyPurchase(uid, token);
});

/** Restore: re-verifies every token already linked to this account. */
export const restorePurchases = onCall({ enforceAppCheck: ENFORCE_APP_CHECK }, async (req) => {
  const uid = requireAuth(req);
  billingConfig();
  const ents = await db().collection(`users/${uid}/entitlements`).get();
  return { entitlements: ents.docs.map((d) => ({
    productId: d.id, state: d.get('state'), active: d.get('active'),
    expiresAt: (d.get('expiresAt') as Timestamp | null)?.toDate().toISOString() ?? null,
  })) };
});

interface RtdnPayload {
  packageName?: string;
  subscriptionNotification?: { notificationType?: number; purchaseToken?: string; subscriptionId?: string };
  voidedPurchaseNotification?: { purchaseToken?: string; productType?: number; refundType?: number };
  testNotification?: unknown;
}

/** Google Play Real-time developer notifications (topic name from deploy config). */
export const playRtdn = onMessagePublished({ topic: 'play-rtdn', retry: true }, async (event) => {
  const messageId = event.data.message.messageId;
  const payload = event.data.message.json as RtdnPayload;
  if (payload.testNotification) return;
  const markerRef = db().doc(`processedEvents/rtdn_${messageId}`);
  const claim = await db().runTransaction(async (tx) => {
    const snap = await tx.get(markerRef);
    const marker = snap.exists ? (snap.data() as Marker) : undefined;
    if (!shouldProcess(marker, Date.now())) return false;
    tx.set(markerRef, { status: 'processing', startedAt: Date.now(), kind: 'rtdn' });
    return true;
  });
  if (!claim) return;

  const token = payload.subscriptionNotification?.purchaseToken ?? payload.voidedPurchaseNotification?.purchaseToken;
  // SUBSCRIPTION_REVOKED = 12; voided purchase = refund/chargeback.
  const revoked = payload.subscriptionNotification?.notificationType === 12 || !!payload.voidedPurchaseNotification;
  if (token) {
    const link = await db().doc(`purchaseTokens/${sha256Hex(token)}`).get();
    const uid = link.get('uid') as string | undefined;
    if (uid) await applyPurchase(uid, token, { revoked });
    else logEvent('billing.rtdn_unlinked', { messageId });
  }
  await markerRef.set({ status: 'done', startedAt: Date.now(), kind: 'rtdn' });
});
