import { computeEntitlement } from "../src/entitlement";
import { PREMIUM_QUOTA_BYTES } from "../src/config";

const NOW = Date.parse("2026-12-17T10:00:00Z");
const future = "2027-01-17T10:00:00Z";
const past = "2026-12-01T10:00:00Z";
const sub = (state: string, expiry = future, productId = "premium") => ({
  subscriptionState: `SUBSCRIPTION_STATE_${state}`,
  lineItems: [{ productId, expiryTime: expiry, autoRenewingPlan: { autoRenewEnabled: true } }],
});

describe("computeEntitlement", () => {
  it.each(["ACTIVE", "IN_GRACE_PERIOD"])("%s → premium", (s) => {
    const e = computeEntitlement(sub(s), NOW);
    expect(e.premium).toBe(true);
    expect(e.quotaBytes).toBe(PREMIUM_QUOTA_BYTES);
    expect(e.expiryTime).toBe(Date.parse(future));
  });
  it("canceled keeps premium until expiry", () => {
    expect(computeEntitlement(sub("CANCELED", future), NOW).premium).toBe(true);
    expect(computeEntitlement(sub("CANCELED", past), NOW).premium).toBe(false);
  });
  it.each(["ON_HOLD", "PAUSED", "EXPIRED", "PENDING", "PENDING_PURCHASE_CANCELED", "UNSPECIFIED"])("%s → not premium", (s) => {
    const e = computeEntitlement(sub(s), NOW);
    expect(e.premium).toBe(false);
    expect(e.quotaBytes).toBe(0);
  });
  it("unknown product never grants premium", () => {
    expect(computeEntitlement(sub("ACTIVE", future, "other"), NOW).premium).toBe(false);
  });
  it("missing line items is safe", () => {
    expect(computeEntitlement({}, NOW).premium).toBe(false);
  });
});
