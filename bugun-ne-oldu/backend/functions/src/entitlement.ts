import { PREMIUM_PRODUCT_ID, PREMIUM_QUOTA_BYTES } from "./config";

/**
 * Play Developer API purchases.subscriptionsv2.get yanıtının kullandığımız kısmı.
 * https://developers.google.com/android-publisher/api-ref/rest/v3/purchases.subscriptionsv2
 */
export interface SubscriptionPurchaseV2 {
  subscriptionState?: string;
  acknowledgementState?: string;
  linkedPurchaseToken?: string;
  externalAccountIdentifiers?: { obfuscatedExternalAccountId?: string };
  lineItems?: Array<{
    productId?: string;
    expiryTime?: string;
    autoRenewingPlan?: { autoRenewEnabled?: boolean };
  }>;
}

export interface Entitlement {
  premium: boolean;
  state: string;
  productId: string | null;
  expiryTime: number | null;
  autoRenewing: boolean;
  quotaBytes: number;
  updatedAt: number;
}

/**
 * Abonelik durumundan yetkiyi hesaplar. İstemciden gelen hiçbir "premium" bilgisine güvenilmez.
 * - ACTIVE, IN_GRACE_PERIOD: Premium.
 * - CANCELED: süre bitene kadar Premium (kullanıcı ödediği dönemi kullanır).
 * - ON_HOLD (hesap askıda), PAUSED, EXPIRED, PENDING, REVOKED (iade): Premium değil.
 * Premium bitince hiçbir veri silinmez; yalnızca Premium özellikler kapanır.
 */
export function computeEntitlement(p: SubscriptionPurchaseV2, now: number): Entitlement {
  const state = p.subscriptionState ?? "SUBSCRIPTION_STATE_UNSPECIFIED";
  const item = (p.lineItems ?? []).find((li) => li.productId === PREMIUM_PRODUCT_ID) ?? null;
  const expiry = item?.expiryTime ? Date.parse(item.expiryTime) : NaN;
  const expiryTime = Number.isFinite(expiry) ? expiry : null;
  const notExpired = expiryTime !== null && expiryTime > now;

  let premium = false;
  switch (state) {
    case "SUBSCRIPTION_STATE_ACTIVE":
    case "SUBSCRIPTION_STATE_IN_GRACE_PERIOD":
      premium = item !== null;
      break;
    case "SUBSCRIPTION_STATE_CANCELED":
      premium = item !== null && notExpired;
      break;
    default:
      premium = false;
  }
  return {
    premium,
    state: state.replace("SUBSCRIPTION_STATE_", ""),
    productId: item?.productId ?? null,
    expiryTime,
    autoRenewing: item?.autoRenewingPlan?.autoRenewEnabled ?? false,
    quotaBytes: premium ? PREMIUM_QUOTA_BYTES : 0,
    updatedAt: now,
  };
}

/** İade/iptal (voided) bildirimi sonrası yetki. */
export function revokedEntitlement(now: number): Entitlement {
  return {
    premium: false, state: "REVOKED", productId: PREMIUM_PRODUCT_ID, expiryTime: null,
    autoRenewing: false, quotaBytes: 0, updatedAt: now,
  };
}
