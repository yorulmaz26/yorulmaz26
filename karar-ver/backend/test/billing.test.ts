import { describe, expect, it } from "vitest";
import { auth, playSub, signIn, uniqueSub, V, type TestApp } from "./helpers.js";
import { useTestApp } from "./setupApp.js";
import type { Session } from "../src/auth/sessions.js";
import { isPremium, mapSubscriptionState } from "../src/billing/entitlement.js";

const DAY = 86_400_000;

async function verify(t: TestApp, s: Session, token: string, productId = "karar_ver_premium") {
  return t.app.inject({ method: "POST", url: "/v1/billing/verify", headers: auth(s), payload: { productId, purchaseToken: token } });
}

function rtdnBody(payload: unknown) {
  return { message: { data: Buffer.from(JSON.stringify(payload)).toString("base64"), messageId: "1" }, subscription: "projects/p/subscriptions/s" };
}

function subNotification(token: string, type = 4) {
  return rtdnBody({
    version: "1.0",
    packageName: "com.magiclumos.kararver",
    eventTimeMillis: "1765000000000",
    subscriptionNotification: { version: "1.0", notificationType: type, purchaseToken: token, subscriptionId: "karar_ver_premium" },
  });
}

describe("entitlement mapping (unit)", () => {
  it("maps every Play subscriptionState", () => {
    expect(mapSubscriptionState("SUBSCRIPTION_STATE_ACTIVE")).toBe("active");
    expect(mapSubscriptionState("SUBSCRIPTION_STATE_IN_GRACE_PERIOD")).toBe("grace");
    expect(mapSubscriptionState("SUBSCRIPTION_STATE_ON_HOLD")).toBe("on_hold");
    expect(mapSubscriptionState("SUBSCRIPTION_STATE_PAUSED")).toBe("paused");
    expect(mapSubscriptionState("SUBSCRIPTION_STATE_PENDING")).toBe("pending");
    expect(mapSubscriptionState("SUBSCRIPTION_STATE_CANCELED")).toBe("canceled");
    expect(mapSubscriptionState("SUBSCRIPTION_STATE_EXPIRED")).toBe("expired");
    expect(mapSubscriptionState("SUBSCRIPTION_STATE_PENDING_PURCHASE_CANCELED")).toBe("expired");
    expect(mapSubscriptionState("SUBSCRIPTION_STATE_UNSPECIFIED")).toBe("expired");
    expect(mapSubscriptionState(undefined)).toBe("expired");
  });
  it("grants premium only for active/grace/canceled-not-expired", () => {
    const now = 1_000_000_000_000;
    expect(isPremium("active", now + DAY, now)).toBe(true);
    expect(isPremium("grace", now + DAY, now)).toBe(true);
    expect(isPremium("canceled", now + DAY, now)).toBe(true);
    expect(isPremium("canceled", now - 1, now)).toBe(false);
    for (const s of ["on_hold", "paused", "pending", "expired", "none"] as const) expect(isPremium(s, now + DAY, now)).toBe(false);
    // Stale "active" (missed RTDN) stops granting 72h after stored expiry.
    expect(isPremium("active", now - 73 * 3600_000, now)).toBe(false);
  });
});

describe("billing", () => {
  const ctx = useTestApp();

  it("lists products", async () => {
    const r = await ctx.t.app.inject({ method: "GET", url: "/v1/billing/products", headers: V });
    expect(r.json()).toEqual({ subscriptions: [{ productId: "karar_ver_premium", basePlans: ["monthly", "yearly"] }] });
  });

  it("verify active -> premium with all features; token stored only as hash", async () => {
    const s = await signIn(ctx.t);
    const token = `tok-${uniqueSub()}`;
    const exp = ctx.t.clock.now() + 30 * DAY;
    ctx.t.play.subs.set(token, playSub("SUBSCRIPTION_STATE_ACTIVE", { expiry: exp }));
    const r = await verify(ctx.t, s, token);
    expect(r.statusCode).toBe(200);
    expect(r.json()).toEqual({
      premium: true,
      state: "active",
      productId: "karar_ver_premium",
      expiresAt: exp,
      autoRenewing: true,
      features: ["unlimited_templates", "advanced_export", "extra_themes", "advanced_sync", "ai_assist"],
    });
    const rows = (await ctx.pool.query("SELECT purchase_token_hash FROM purchases WHERE user_id = $1", [s.user.id])).rows;
    expect(rows).toHaveLength(1);
    expect(rows[0].purchase_token_hash).not.toBe(token);
    const dump = (await ctx.pool.query("SELECT string_agg(purchases::text, '') AS t FROM purchases")).rows[0].t as string;
    expect(dump).not.toContain(token);
    const me = (await ctx.t.app.inject({ method: "GET", url: "/v1/me", headers: auth(s) })).json();
    expect(me.entitlement.premium).toBe(true);
    expect(ctx.t.play.acks).toHaveLength(0); // already acknowledged
  });

  it("state mapping through verify: pending, expired, grace, canceled (not expired / expired), on_hold", async () => {
    const now = ctx.t.clock.now();
    const cases: [string, number, string, boolean][] = [
      ["SUBSCRIPTION_STATE_PENDING", now + DAY, "pending", false],
      ["SUBSCRIPTION_STATE_EXPIRED", now - DAY, "expired", false],
      ["SUBSCRIPTION_STATE_IN_GRACE_PERIOD", now + DAY, "grace", true],
      ["SUBSCRIPTION_STATE_CANCELED", now + 5 * DAY, "canceled", true],
      ["SUBSCRIPTION_STATE_CANCELED", now - DAY, "canceled", false],
      ["SUBSCRIPTION_STATE_ON_HOLD", now - DAY, "on_hold", false],
      ["SUBSCRIPTION_STATE_PAUSED", now - DAY, "paused", false],
    ];
    for (const [playState, expiry, state, premium] of cases) {
      const s = await signIn(ctx.t);
      const token = `tok-${uniqueSub()}`;
      ctx.t.play.subs.set(token, playSub(playState, { expiry, autoRenew: false }));
      const r = await verify(ctx.t, s, token);
      expect(r.statusCode, playState).toBe(200);
      const e = r.json();
      expect(e.state, playState).toBe(state);
      expect(e.premium, playState).toBe(premium);
      expect(e.features.length > 0, playState).toBe(premium);
    }
  });

  it("acknowledges when acknowledgementState is PENDING (but never a pending payment)", async () => {
    const s = await signIn(ctx.t);
    const token = `tok-${uniqueSub()}`;
    ctx.t.play.subs.set(token, playSub("SUBSCRIPTION_STATE_ACTIVE", { ack: false, expiry: ctx.t.clock.now() + DAY }));
    const r = await verify(ctx.t, s, token);
    expect(r.statusCode).toBe(200);
    expect(ctx.t.play.acks).toEqual([{ productId: "karar_ver_premium", token }]);
    expect((await ctx.pool.query("SELECT acknowledged FROM purchases WHERE user_id = $1", [s.user.id])).rows[0].acknowledged).toBe(true);

    const s2 = await signIn(ctx.t);
    const pendingTok = `tok-${uniqueSub()}`;
    ctx.t.play.subs.set(pendingTok, playSub("SUBSCRIPTION_STATE_PENDING", { ack: false }));
    await verify(ctx.t, s2, pendingTok);
    expect(ctx.t.play.acks).toHaveLength(1);
  });

  it("acknowledge failure -> 503 so the client retries", async () => {
    const s = await signIn(ctx.t);
    const token = `tok-${uniqueSub()}`;
    ctx.t.play.subs.set(token, playSub("SUBSCRIPTION_STATE_ACTIVE", { ack: false, expiry: ctx.t.clock.now() + DAY }));
    ctx.t.play.failAck = true;
    const r = await verify(ctx.t, s, token);
    expect(r.statusCode).toBe(503);
    expect(r.json().error.code).toBe("upstream_unavailable");
    ctx.t.play.failAck = false;
    expect((await verify(ctx.t, s, token)).statusCode).toBe(200);
    expect(ctx.t.play.acks).toHaveLength(1);
  });

  it("token linked to another user -> 409 conflict", async () => {
    const a = await signIn(ctx.t);
    const b = await signIn(ctx.t);
    const token = `tok-${uniqueSub()}`;
    ctx.t.play.subs.set(token, playSub("SUBSCRIPTION_STATE_ACTIVE", { expiry: ctx.t.clock.now() + DAY }));
    expect((await verify(ctx.t, a, token)).statusCode).toBe(200);
    const r = await verify(ctx.t, b, token);
    expect(r.statusCode).toBe(409);
    expect(r.json().error.code).toBe("conflict");
    const meB = (await ctx.t.app.inject({ method: "GET", url: "/v1/me", headers: auth(b) })).json();
    expect(meB.entitlement.premium).toBe(false);
    // Re-verify by the owner is fine.
    expect((await verify(ctx.t, a, token)).statusCode).toBe(200);
  });

  it("linkedPurchaseToken invalidates the old purchase", async () => {
    const s = await signIn(ctx.t);
    const oldTok = `tok-${uniqueSub()}`;
    const newTok = `tok-${uniqueSub()}`;
    ctx.t.play.subs.set(oldTok, playSub("SUBSCRIPTION_STATE_ACTIVE", { expiry: ctx.t.clock.now() + 60 * DAY }));
    await verify(ctx.t, s, oldTok);
    ctx.t.play.subs.set(newTok, playSub("SUBSCRIPTION_STATE_PENDING", { linked: oldTok }));
    const r = await verify(ctx.t, s, newTok);
    // Old purchase no longer counts even though its stored state is still active.
    expect(r.json()).toMatchObject({ premium: false, state: "pending" });
    const rows = (await ctx.pool.query("SELECT state, superseded FROM purchases WHERE user_id = $1 ORDER BY created_at", [s.user.id])).rows;
    expect(rows).toEqual([
      { state: "active", superseded: true },
      { state: "pending", superseded: false },
    ]);
  });

  it("rejects unknown products, mismatched products and invalid tokens", async () => {
    const s = await signIn(ctx.t);
    expect((await verify(ctx.t, s, "whatever", "other_product")).statusCode).toBe(400);
    expect((await verify(ctx.t, s, "unknown-token")).statusCode).toBe(400);
    const token = `tok-${uniqueSub()}`;
    ctx.t.play.subs.set(token, playSub("SUBSCRIPTION_STATE_ACTIVE", { productId: "something_else" }));
    expect((await verify(ctx.t, s, token)).statusCode).toBe(400);
    ctx.t.play.failGet = true;
    expect((await verify(ctx.t, s, `tok-${uniqueSub()}`)).statusCode).toBe(503);
  });

  it("RTDN: bad/missing OIDC token -> 401 and nothing is fetched", async () => {
    const token = `tok-${uniqueSub()}`;
    const none = await ctx.t.app.inject({ method: "POST", url: "/v1/billing/rtdn", payload: subNotification(token) });
    expect(none.statusCode).toBe(401);
    const bad = await ctx.t.app.inject({ method: "POST", url: "/v1/billing/rtdn", headers: { authorization: "Bearer forged" }, payload: subNotification(token) });
    expect(bad.statusCode).toBe(401);
    expect(ctx.t.play.gets).toHaveLength(0);
  });

  it("RTDN: good token re-fetches from Play and updates state", async () => {
    const s = await signIn(ctx.t);
    const token = `tok-${uniqueSub()}`;
    ctx.t.play.subs.set(token, playSub("SUBSCRIPTION_STATE_ACTIVE", { expiry: ctx.t.clock.now() + DAY }));
    await verify(ctx.t, s, token);
    // User cancels and the period ends.
    ctx.t.play.subs.set(token, playSub("SUBSCRIPTION_STATE_EXPIRED", { expiry: ctx.t.clock.now() - 1000, autoRenew: false }));
    const r = await ctx.t.app.inject({
      method: "POST",
      url: "/v1/billing/rtdn",
      headers: { authorization: "Bearer good-oidc-token" },
      payload: subNotification(token, 13),
    });
    expect(r.statusCode).toBe(204);
    const me = (await ctx.t.app.inject({ method: "GET", url: "/v1/me", headers: auth(s) })).json();
    expect(me.entitlement).toMatchObject({ premium: false, state: "expired", autoRenewing: false });
  });

  it("RTDN for an unknown token stores an unlinked row; a later verify links it", async () => {
    const token = `tok-${uniqueSub()}`;
    ctx.t.play.subs.set(token, playSub("SUBSCRIPTION_STATE_ACTIVE", { ack: false, expiry: ctx.t.clock.now() + DAY }));
    const r = await ctx.t.app.inject({
      method: "POST",
      url: "/v1/billing/rtdn",
      headers: { authorization: "Bearer good-oidc-token" },
      payload: subNotification(token, 4),
    });
    expect(r.statusCode).toBe(204);
    const unlinked = (await ctx.pool.query("SELECT user_id, state, acknowledged FROM purchases WHERE product_id = 'karar_ver_premium' AND user_id IS NULL AND updated_at = $1", [new Date(ctx.t.clock.now())])).rows;
    expect(unlinked.length).toBeGreaterThanOrEqual(1);
    expect(ctx.t.play.acks).toHaveLength(0); // not acknowledged until linked to an account
    const s = await signIn(ctx.t);
    const v = await verify(ctx.t, s, token);
    expect(v.statusCode).toBe(200);
    expect(v.json().premium).toBe(true);
    expect(ctx.t.play.acks).toEqual([{ productId: "karar_ver_premium", token }]);
    expect((await ctx.pool.query("SELECT count(*)::int AS n FROM purchases WHERE user_id = $1", [s.user.id])).rows[0].n).toBe(1);
  });

  it("RTDN: test notifications, other packages and malformed data are acknowledged (204)", async () => {
    const h = { authorization: "Bearer good-oidc-token" };
    const test = rtdnBody({ version: "1.0", packageName: "com.magiclumos.kararver", testNotification: { version: "1.0" } });
    expect((await ctx.t.app.inject({ method: "POST", url: "/v1/billing/rtdn", headers: h, payload: test })).statusCode).toBe(204);
    const other = rtdnBody({ packageName: "com.other.app", subscriptionNotification: { notificationType: 4, purchaseToken: "t" } });
    expect((await ctx.t.app.inject({ method: "POST", url: "/v1/billing/rtdn", headers: h, payload: other })).statusCode).toBe(204);
    const garbage = { message: { data: Buffer.from("not json").toString("base64") } };
    expect((await ctx.t.app.inject({ method: "POST", url: "/v1/billing/rtdn", headers: h, payload: garbage })).statusCode).toBe(204);
    expect(ctx.t.play.gets).toHaveLength(0);
  });

  it("RTDN: Play API failure -> 500 so Pub/Sub retries", async () => {
    ctx.t.play.failGet = true;
    const r = await ctx.t.app.inject({
      method: "POST",
      url: "/v1/billing/rtdn",
      headers: { authorization: "Bearer good-oidc-token" },
      payload: subNotification(`tok-${uniqueSub()}`),
    });
    expect(r.statusCode).toBe(500);
  });

  it("RTDN is exempt from the X-App-Version gate", async () => {
    const r = await ctx.t.app.inject({
      method: "POST",
      url: "/v1/billing/rtdn",
      headers: { authorization: "Bearer good-oidc-token", "x-app-version": "1" },
      payload: rtdnBody({ packageName: "com.magiclumos.kararver", testNotification: {} }),
    });
    expect(r.statusCode).toBe(204);
  });
});

describe("billing without service account", () => {
  const ctx = useTestApp({}, { noPlay: true });
  it("verify returns 503 upstream_unavailable", async () => {
    const s = await signIn(ctx.t);
    const r = await verify(ctx.t, s, "x");
    expect(r.statusCode).toBe(503);
    expect(r.json().error.code).toBe("upstream_unavailable");
  });
});
