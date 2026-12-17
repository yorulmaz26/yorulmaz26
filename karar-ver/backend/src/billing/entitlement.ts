import type { Queryable } from "../db/pool.js";
import type { PlaySubscription } from "./types.js";

export const PRODUCTS = [{ productId: "karar_ver_premium", basePlans: ["monthly", "yearly"] }] as const;
export const KNOWN_PRODUCT_IDS = new Set<string>(PRODUCTS.map((p) => p.productId));

export const PREMIUM_FEATURES = ["unlimited_templates", "advanced_export", "extra_themes", "advanced_sync", "ai_assist"] as const;
export type Feature = (typeof PREMIUM_FEATURES)[number];

export type PurchaseState = "active" | "grace" | "on_hold" | "paused" | "pending" | "canceled" | "expired";
export type EntitlementState = PurchaseState | "none";

export interface Entitlement {
  premium: boolean;
  state: EntitlementState;
  productId: string | null;
  expiresAt: number | null;
  autoRenewing: boolean;
  features: Feature[];
}

/**
 * If no RTDN arrives (missed notification), a stored "active"/"grace" state is not
 * trusted forever: it stops granting premium this long after the stored expiry.
 */
export const STALE_ACTIVE_LEEWAY_MS = 72 * 60 * 60 * 1000;

export function mapSubscriptionState(s: string | undefined): PurchaseState {
  switch (s) {
    case "SUBSCRIPTION_STATE_ACTIVE":
      return "active";
    case "SUBSCRIPTION_STATE_IN_GRACE_PERIOD":
      return "grace";
    case "SUBSCRIPTION_STATE_ON_HOLD":
      return "on_hold";
    case "SUBSCRIPTION_STATE_PAUSED":
      return "paused";
    case "SUBSCRIPTION_STATE_PENDING":
      return "pending";
    case "SUBSCRIPTION_STATE_CANCELED":
      return "canceled";
    case "SUBSCRIPTION_STATE_EXPIRED":
    case "SUBSCRIPTION_STATE_PENDING_PURCHASE_CANCELED":
    default:
      // Unknown / unspecified states never grant access.
      return "expired";
  }
}

export function isPremium(state: EntitlementState, expiresAt: number | null, nowMs: number): boolean {
  switch (state) {
    case "active":
    case "grace":
      return expiresAt === null || expiresAt + STALE_ACTIVE_LEEWAY_MS > nowMs;
    case "canceled":
      return expiresAt !== null && expiresAt > nowMs;
    default:
      return false;
  }
}

export interface ParsedPlaySubscription {
  state: PurchaseState;
  productId: string | null;
  expiresAt: number | null;
  autoRenewing: boolean;
  needsAcknowledge: boolean;
  linkedPurchaseToken: string | null;
  testPurchase: boolean;
}

export function parsePlaySubscription(sub: PlaySubscription, wantedProductId?: string): ParsedPlaySubscription {
  const items = sub.lineItems ?? [];
  const item = (wantedProductId ? items.find((i) => i.productId === wantedProductId) : undefined) ?? items[0];
  let expiresAt: number | null = null;
  for (const i of items) {
    if (!i.expiryTime) continue;
    const t = Date.parse(i.expiryTime);
    if (Number.isFinite(t) && (expiresAt === null || t > expiresAt)) expiresAt = t;
  }
  return {
    state: mapSubscriptionState(sub.subscriptionState),
    productId: item?.productId ?? null,
    expiresAt,
    autoRenewing: items.some((i) => i.autoRenewingPlan?.autoRenewEnabled === true),
    needsAcknowledge: sub.acknowledgementState === "ACKNOWLEDGEMENT_STATE_PENDING",
    linkedPurchaseToken: sub.linkedPurchaseToken ?? null,
    testPurchase: sub.testPurchase !== undefined,
  };
}

export function noEntitlement(): Entitlement {
  return { premium: false, state: "none", productId: null, expiresAt: null, autoRenewing: false, features: [] };
}

interface PurchaseRow {
  product_id: string;
  state: PurchaseState;
  expires_at: Date | null;
  auto_renewing: boolean;
  updated_at: Date;
}

/** Entitlement is always computed on the server from stored, Play-verified purchases. */
export async function computeEntitlement(db: Queryable, userId: string, nowMs: number): Promise<Entitlement> {
  const rows = (
    await db.query<PurchaseRow>(
      "SELECT product_id, state, expires_at, auto_renewing, updated_at FROM purchases WHERE user_id = $1 AND NOT superseded",
      [userId],
    )
  ).rows;
  if (rows.length === 0) return noEntitlement();
  const scored = rows.map((r) => {
    const exp = r.expires_at?.getTime() ?? null;
    return { r, exp, premium: isPremium(r.state, exp, nowMs) };
  });
  scored.sort((a, b) => {
    if (a.premium !== b.premium) return a.premium ? -1 : 1;
    if (a.premium) return (b.exp ?? Number.MAX_SAFE_INTEGER) - (a.exp ?? Number.MAX_SAFE_INTEGER);
    return b.r.updated_at.getTime() - a.r.updated_at.getTime();
  });
  const best = scored[0]!;
  return {
    premium: best.premium,
    state: best.r.state,
    productId: best.r.product_id,
    expiresAt: best.exp,
    autoRenewing: best.r.auto_renewing,
    features: best.premium ? [...PREMIUM_FEATURES] : [],
  };
}

export async function hasFeature(db: Queryable, userId: string, feature: Feature, nowMs: number): Promise<boolean> {
  return (await computeEntitlement(db, userId, nowMs)).features.includes(feature);
}
