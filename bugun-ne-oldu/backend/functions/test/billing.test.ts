import { AppError } from "../src/errors";
import { handleRtdnCore, obfuscatedAccountId, parseVerifyInput, tokenHash, verifyPurchaseCore } from "../src/billing";
import { SubscriptionPurchaseV2 } from "../src/entitlement";
import { PlayApi, PlayApiError } from "../src/play";
import { MemoryServerStore } from "../src/stores";

const NOW = Date.parse("2026-12-17T10:00:00Z");
const TOKEN = "token-abcdefghijk";

class FakePlay implements PlayApi {
  subs = new Map<string, SubscriptionPurchaseV2>();
  acked: string[] = [];
  failAck = false;
  async getSubscription(t: string) {
    const s = this.subs.get(t);
    if (!s) throw new PlayApiError(404, "nf");
    return s;
  }
  async acknowledge(_p: string, t: string) {
    if (this.failAck) throw new PlayApiError(500, "x");
    this.acked.push(t);
  }
}

const active = (uid: string, extra: Partial<SubscriptionPurchaseV2> = {}): SubscriptionPurchaseV2 => ({
  subscriptionState: "SUBSCRIPTION_STATE_ACTIVE",
  acknowledgementState: "ACKNOWLEDGEMENT_STATE_PENDING",
  externalAccountIdentifiers: { obfuscatedExternalAccountId: obfuscatedAccountId(uid) },
  lineItems: [{ productId: "premium", expiryTime: "2027-01-17T10:00:00Z" }],
  ...extra,
});

async function code(p: Promise<unknown>): Promise<string> {
  try { await p; return "ok"; } catch (e) { return e instanceof AppError ? e.code : `other:${String(e)}`; }
}

describe("verifyPurchase", () => {
  it("rejects unknown product and bad token", () => {
    expect(() => parseVerifyInput({ productId: "x", purchaseToken: TOKEN })).toThrow();
    expect(() => parseVerifyInput({ productId: "premium", purchaseToken: "" })).toThrow();
    expect(() => parseVerifyInput({ productId: "premium", purchaseToken: TOKEN, premium: true })).not.toThrow();
  });

  it("verifies, binds, writes entitlement and acknowledges", async () => {
    const store = new MemoryServerStore(); const play = new FakePlay();
    play.subs.set(TOKEN, active("alice"));
    const e = await verifyPurchaseCore(store, play, "alice", { productId: "premium", purchaseToken: TOKEN }, NOW);
    expect(e.premium).toBe(true);
    expect(store.entitlements.get("alice")?.premium).toBe(true);
    expect(play.acked).toEqual([TOKEN]);
    expect(await store.uidForToken(tokenHash(TOKEN))).toBe("alice");
  });

  it("is idempotent for the same account (restore / new device)", async () => {
    const store = new MemoryServerStore(); const play = new FakePlay();
    play.subs.set(TOKEN, active("alice", { acknowledgementState: "ACKNOWLEDGEMENT_STATE_ACKNOWLEDGED" }));
    await verifyPurchaseCore(store, play, "alice", { productId: "premium", purchaseToken: TOKEN }, NOW);
    const again = await verifyPurchaseCore(store, play, "alice", { productId: "premium", purchaseToken: TOKEN }, NOW);
    expect(again.premium).toBe(true);
    expect(play.acked).toEqual([]);
  });

  it("refuses a token already bound to another account (IDOR / token sharing)", async () => {
    const store = new MemoryServerStore(); const play = new FakePlay();
    play.subs.set(TOKEN, { ...active("alice"), externalAccountIdentifiers: undefined });
    await verifyPurchaseCore(store, play, "alice", { productId: "premium", purchaseToken: TOKEN }, NOW);
    expect(await code(verifyPurchaseCore(store, play, "mallory", { productId: "premium", purchaseToken: TOKEN }, NOW)))
      .toBe("failed-precondition");
    expect(store.entitlements.has("mallory")).toBe(false);
  });

  it("refuses when the purchase was made for another account id", async () => {
    const store = new MemoryServerStore(); const play = new FakePlay();
    play.subs.set(TOKEN, active("alice"));
    expect(await code(verifyPurchaseCore(store, play, "mallory", { productId: "premium", purchaseToken: TOKEN }, NOW)))
      .toBe("permission-denied");
  });

  it("unknown token → invalid-argument; Play outage → unavailable", async () => {
    const store = new MemoryServerStore(); const play = new FakePlay();
    expect(await code(verifyPurchaseCore(store, play, "alice", { productId: "premium", purchaseToken: TOKEN }, NOW)))
      .toBe("invalid-argument");
    play.getSubscription = async () => { throw new PlayApiError(503, "x"); };
    expect(await code(verifyPurchaseCore(store, play, "alice", { productId: "premium", purchaseToken: TOKEN }, NOW)))
      .toBe("unavailable");
  });

  it("pending purchase is not premium and not acknowledged", async () => {
    const store = new MemoryServerStore(); const play = new FakePlay();
    play.subs.set(TOKEN, active("alice", { subscriptionState: "SUBSCRIPTION_STATE_PENDING" }));
    const e = await verifyPurchaseCore(store, play, "alice", { productId: "premium", purchaseToken: TOKEN }, NOW);
    expect(e.premium).toBe(false);
    expect(play.acked).toEqual([]);
  });

  it("ack failure keeps entitlement (retried later)", async () => {
    const store = new MemoryServerStore(); const play = new FakePlay(); play.failAck = true;
    play.subs.set(TOKEN, active("alice"));
    const e = await verifyPurchaseCore(store, play, "alice", { productId: "premium", purchaseToken: TOKEN }, NOW);
    expect(e.premium).toBe(true);
  });

  it("linked token of another account cannot be claimed", async () => {
    const store = new MemoryServerStore(); const play = new FakePlay();
    play.subs.set(TOKEN, { ...active("alice"), externalAccountIdentifiers: undefined });
    await verifyPurchaseCore(store, play, "alice", { productId: "premium", purchaseToken: TOKEN }, NOW);
    const NEW = "token-new-0123456789";
    play.subs.set(NEW, { ...active("x"), externalAccountIdentifiers: undefined, linkedPurchaseToken: TOKEN });
    expect(await code(verifyPurchaseCore(store, play, "mallory", { productId: "premium", purchaseToken: NEW }, NOW)))
      .toBe("failed-precondition");
  });
});

describe("playRtdn", () => {
  it("refreshes entitlement on state change (grace → on hold) without deleting data", async () => {
    const store = new MemoryServerStore(); const play = new FakePlay();
    play.subs.set(TOKEN, active("alice"));
    await verifyPurchaseCore(store, play, "alice", { productId: "premium", purchaseToken: TOKEN }, NOW);
    play.subs.set(TOKEN, active("alice", { subscriptionState: "SUBSCRIPTION_STATE_IN_GRACE_PERIOD" }));
    expect(await handleRtdnCore(store, play, { subscriptionNotification: { notificationType: 6, purchaseToken: TOKEN } }, NOW)).toBe("IN_GRACE_PERIOD");
    expect(store.entitlements.get("alice")?.premium).toBe(true);
    play.subs.set(TOKEN, active("alice", { subscriptionState: "SUBSCRIPTION_STATE_ON_HOLD" }));
    expect(await handleRtdnCore(store, play, { subscriptionNotification: { notificationType: 5, purchaseToken: TOKEN } }, NOW)).toBe("ON_HOLD");
    expect(store.entitlements.get("alice")?.premium).toBe(false);
  });

  it("refund (voided) revokes premium", async () => {
    const store = new MemoryServerStore(); const play = new FakePlay();
    play.subs.set(TOKEN, active("alice"));
    await verifyPurchaseCore(store, play, "alice", { productId: "premium", purchaseToken: TOKEN }, NOW);
    expect(await handleRtdnCore(store, play, { voidedPurchaseNotification: { purchaseToken: TOKEN } }, NOW)).toBe("revoked");
    expect(store.entitlements.get("alice")).toMatchObject({ premium: false, state: "REVOKED" });
  });

  it("ignores test and unknown tokens", async () => {
    const store = new MemoryServerStore(); const play = new FakePlay();
    expect(await handleRtdnCore(store, play, { testNotification: {} }, NOW)).toBe("test");
    expect(await handleRtdnCore(store, play, { subscriptionNotification: { purchaseToken: "zzz" } }, NOW)).toBe("unknown_token");
  });
});
