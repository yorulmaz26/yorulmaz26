/**
 * Maps a Play Developer API purchases.subscriptionsv2 resource into the
 * server-side entitlement stored at users/{uid}/entitlements/{productId}.
 */
export type EntitlementState =
  | 'active' | 'grace' | 'on_hold' | 'paused' | 'canceled' | 'expired'
  | 'pending' | 'revoked' | 'unknown';

export interface SubscriptionV2Like {
  subscriptionState?: string | null;
  acknowledgementState?: string | null;
  lineItems?: Array<{
    productId?: string | null;
    expiryTime?: string | null;
    autoRenewingPlan?: { autoRenewEnabled?: boolean | null } | null;
  }> | null;
  testPurchase?: unknown;
}

export interface MappedEntitlement {
  productId: string | null;
  state: EntitlementState;
  active: boolean;
  expiresAt: Date | null;
  autoRenewing: boolean;
  needsAcknowledge: boolean;
}

const STATE: Record<string, EntitlementState> = {
  SUBSCRIPTION_STATE_ACTIVE: 'active',
  SUBSCRIPTION_STATE_IN_GRACE_PERIOD: 'grace',
  SUBSCRIPTION_STATE_ON_HOLD: 'on_hold',
  SUBSCRIPTION_STATE_PAUSED: 'paused',
  SUBSCRIPTION_STATE_CANCELED: 'canceled',
  SUBSCRIPTION_STATE_EXPIRED: 'expired',
  SUBSCRIPTION_STATE_PENDING: 'pending',
  SUBSCRIPTION_STATE_PENDING_PURCHASE_CANCELED: 'expired',
};

export function mapSubscription(
  sub: SubscriptionV2Like, now: Date, opts: { revoked?: boolean; allowedProducts?: string[] } = {},
): MappedEntitlement {
  const items = sub.lineItems ?? [];
  const allowed = opts.allowedProducts;
  const item = items.find((i) => !allowed || (i.productId && allowed.includes(i.productId)));
  const expiresAt = item?.expiryTime ? new Date(item.expiryTime) : null;
  let state: EntitlementState = opts.revoked
    ? 'revoked'
    : STATE[sub.subscriptionState ?? ''] ?? 'unknown';
  if (!item) state = 'unknown';
  const notExpired = !!expiresAt && expiresAt.getTime() > now.getTime();
  // Canceled keeps access until the paid period ends; grace keeps access.
  const active = !opts.revoked && notExpired
    && (state === 'active' || state === 'grace' || state === 'canceled');
  return {
    productId: item?.productId ?? null,
    state,
    active,
    expiresAt,
    autoRenewing: !!item?.autoRenewingPlan?.autoRenewEnabled && state === 'active',
    needsAcknowledge: (state === 'active' || state === 'grace')
      && sub.acknowledgementState === 'ACKNOWLEDGEMENT_STATE_PENDING',
  };
}

/** Premium only from server-side entitlements that are active and unexpired. */
export function hasPremium(
  ents: Array<{ active?: unknown; expiresAt?: Date | null }>, now: Date,
): boolean {
  return ents.some((e) => e.active === true && !!e.expiresAt && e.expiresAt.getTime() > now.getTime());
}
