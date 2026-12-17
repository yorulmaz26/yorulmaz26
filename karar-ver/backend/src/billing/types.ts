/** Subset of Google Play `SubscriptionPurchaseV2` that the server relies on. */
export interface PlaySubscriptionLineItem {
  productId?: string;
  expiryTime?: string;
  autoRenewingPlan?: { autoRenewEnabled?: boolean };
  prepaidPlan?: Record<string, unknown>;
  offerDetails?: { basePlanId?: string; offerId?: string };
}

export interface PlaySubscription {
  subscriptionState?: string;
  acknowledgementState?: string;
  linkedPurchaseToken?: string;
  lineItems?: PlaySubscriptionLineItem[];
  testPurchase?: Record<string, unknown>;
}

export class PlayApiError extends Error {
  constructor(
    message: string,
    readonly status?: number,
  ) {
    super(message);
  }
}

export interface PlayApi {
  /** Returns null when Google says the token is unknown/invalid (404/410). Throws PlayApiError otherwise. */
  getSubscriptionV2(purchaseToken: string): Promise<PlaySubscription | null>;
  /** purchases.subscriptions.acknowledge (v3). Throws PlayApiError on failure. */
  acknowledge(productId: string, purchaseToken: string): Promise<void>;
}
