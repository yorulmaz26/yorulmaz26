import { createHmac } from "node:crypto";
import { describe, expect, it } from "vitest";
import { auth, signIn, TEST_SECRETS, uniqueSub, V } from "./helpers.js";
import { useTestApp } from "./setupApp.js";

describe("Google sign-in", () => {
  const ctx = useTestApp();

  it("creates a user, stores only the peppered sub hash, returns a Session", async () => {
    const sub = uniqueSub("google");
    const res = await ctx.t.app.inject({ method: "POST", url: "/v1/auth/google", headers: V, payload: { idToken: `google:${sub}` } });
    expect(res.statusCode).toBe(200);
    const s = res.json();
    expect(s).toEqual({
      accessToken: expect.any(String),
      accessTokenExpiresAt: ctx.t.clock.now() + 15 * 60 * 1000,
      refreshToken: expect.any(String),
      refreshTokenExpiresAt: ctx.t.clock.now() + 30 * 86_400_000,
      user: { id: expect.stringMatching(/^[0-9a-f-]{36}$/), createdAt: ctx.t.clock.now() },
    });
    const rows = (await ctx.pool.query("SELECT google_sub_hash FROM users WHERE id = $1", [s.user.id])).rows;
    expect(rows).toHaveLength(1);
    expect(rows[0].google_sub_hash).not.toContain(sub);
    expect(rows[0].google_sub_hash).toBe(createHmac("sha256", TEST_SECRETS.SUB_PEPPER).update(`google-sub\u0000${sub}`).digest("hex"));
    // Raw sub appears nowhere in the users table.
    const any = await ctx.pool.query("SELECT count(*)::int AS n FROM users WHERE google_sub_hash = $1", [sub]);
    expect(any.rows[0].n).toBe(0);
    // Refresh token stored hashed only.
    const rt = await ctx.pool.query("SELECT count(*)::int AS n FROM refresh_tokens WHERE token_hash = $1", [s.refreshToken]);
    expect(rt.rows[0].n).toBe(0);

    // Same Google account -> same user.
    const again = await ctx.t.app.inject({ method: "POST", url: "/v1/auth/google", headers: V, payload: { idToken: `google:${sub}` } });
    expect(again.json().user.id).toBe(s.user.id);

    // Access token works and carries the required claims.
    const me = await ctx.t.app.inject({ method: "GET", url: "/v1/me", headers: auth(s) });
    expect(me.statusCode).toBe(200);
    expect(me.json()).toMatchObject({ id: s.user.id, consents: { cloudSync: false, ai: false }, entitlement: { premium: false, state: "none" } });
    const claims = JSON.parse(Buffer.from(s.accessToken.split(".")[1], "base64url").toString());
    expect(claims).toMatchObject({ iss: "karar-ver-api", aud: "karar-ver-android", sub: s.user.id });
    expect(claims.jti).toEqual(expect.any(String));
    expect(claims.exp - claims.iat).toBe(900);
  });

  it("rejects invalid tokens and unverified emails", async () => {
    const bad = await ctx.t.app.inject({ method: "POST", url: "/v1/auth/google", headers: V, payload: { idToken: "garbage-token" } });
    expect(bad.statusCode).toBe(401);
    expect(bad.json().error.code).toBe("unauthorized");
    const unv = await ctx.t.app.inject({ method: "POST", url: "/v1/auth/google", headers: V, payload: { idToken: `google-unverified:${uniqueSub()}` } });
    expect(unv.statusCode).toBe(401);
    const missing = await ctx.t.app.inject({ method: "POST", url: "/v1/auth/google", headers: V, payload: {} });
    expect(missing.statusCode).toBe(400);
    expect(missing.json().error.code).toBe("bad_request");
  });

  it("distinguishes expired from invalid access tokens", async () => {
    const s = await signIn(ctx.t);
    ctx.t.clock.advance(15 * 60 * 1000 + 1000);
    const expired = await ctx.t.app.inject({ method: "GET", url: "/v1/me", headers: auth(s) });
    expect(expired.statusCode).toBe(401);
    expect(expired.json().error.code).toBe("token_expired");
    const tampered = await ctx.t.app.inject({ method: "GET", url: "/v1/me", headers: auth({ accessToken: `${s.accessToken.slice(0, -2)}xx` }) });
    expect(tampered.json().error.code).toBe("unauthorized");
    const none = await ctx.t.app.inject({ method: "GET", url: "/v1/me", headers: V });
    expect(none.statusCode).toBe(401);
  });
});

describe("refresh rotation and reuse detection", () => {
  const ctx = useTestApp();

  it("rotates the refresh token on every use (sliding 30 days)", async () => {
    const s1 = await signIn(ctx.t);
    ctx.t.clock.advance(60_000);
    const r = await ctx.t.app.inject({ method: "POST", url: "/v1/auth/refresh", headers: V, payload: { refreshToken: s1.refreshToken } });
    expect(r.statusCode).toBe(200);
    const s2 = r.json();
    expect(s2.refreshToken).not.toBe(s1.refreshToken);
    expect(s2.accessToken).not.toBe(s1.accessToken);
    expect(s2.refreshTokenExpiresAt).toBe(ctx.t.clock.now() + 30 * 86_400_000);
    expect(s2.user.id).toBe(s1.user.id);
  });

  it("revokes the whole family when a rotated token is reused, and logs a security event", async () => {
    const s1 = await signIn(ctx.t);
    const s2 = (await ctx.t.app.inject({ method: "POST", url: "/v1/auth/refresh", headers: V, payload: { refreshToken: s1.refreshToken } })).json();
    const s3 = (await ctx.t.app.inject({ method: "POST", url: "/v1/auth/refresh", headers: V, payload: { refreshToken: s2.refreshToken } })).json();
    expect(s3.refreshToken).toEqual(expect.any(String));

    // Attacker replays the first (already rotated) token.
    const reuse = await ctx.t.app.inject({ method: "POST", url: "/v1/auth/refresh", headers: V, payload: { refreshToken: s1.refreshToken } });
    expect(reuse.statusCode).toBe(401);
    expect(reuse.json().error.code).toBe("unauthorized");

    // The legitimate latest token is now dead too.
    const after = await ctx.t.app.inject({ method: "POST", url: "/v1/auth/refresh", headers: V, payload: { refreshToken: s3.refreshToken } });
    expect(after.statusCode).toBe(401);
    const live = await ctx.pool.query("SELECT count(*)::int AS n FROM refresh_tokens WHERE user_id = $1 AND revoked_at IS NULL", [s1.user.id]);
    expect(live.rows[0].n).toBe(0);
    const ev = await ctx.pool.query("SELECT type, details FROM security_events WHERE user_id = $1 AND type = 'refresh_token_reuse'", [s1.user.id]);
    // One event for the replayed token (+1 for the now-revoked latest token used afterwards).
    expect(ev.rows.length).toBeGreaterThanOrEqual(1);
    expect(JSON.stringify(ev.rows[0].details)).not.toContain(s1.refreshToken);

  });

  it("other session families survive a reuse incident", async () => {
    const sub = uniqueSub();
    const a = await signIn(ctx.t, sub);
    const b = await signIn(ctx.t, sub);
    await ctx.t.app.inject({ method: "POST", url: "/v1/auth/refresh", headers: V, payload: { refreshToken: a.refreshToken } });
    await ctx.t.app.inject({ method: "POST", url: "/v1/auth/refresh", headers: V, payload: { refreshToken: a.refreshToken } });
    const rb = await ctx.t.app.inject({ method: "POST", url: "/v1/auth/refresh", headers: V, payload: { refreshToken: b.refreshToken } });
    expect(rb.statusCode).toBe(200);
  });

  it("rejects expired and unknown refresh tokens", async () => {
    const s = await signIn(ctx.t);
    ctx.t.clock.advance(30 * 86_400_000 + 1);
    const r = await ctx.t.app.inject({ method: "POST", url: "/v1/auth/refresh", headers: V, payload: { refreshToken: s.refreshToken } });
    expect(r.statusCode).toBe(401);
    const u = await ctx.t.app.inject({ method: "POST", url: "/v1/auth/refresh", headers: V, payload: { refreshToken: "x".repeat(43) } });
    expect(u.statusCode).toBe(401);
  });

  it("logout revokes the family (204) and is idempotent", async () => {
    const s = await signIn(ctx.t);
    const out = await ctx.t.app.inject({ method: "POST", url: "/v1/auth/logout", headers: V, payload: { refreshToken: s.refreshToken } });
    expect(out.statusCode).toBe(204);
    const r = await ctx.t.app.inject({ method: "POST", url: "/v1/auth/refresh", headers: V, payload: { refreshToken: s.refreshToken } });
    expect(r.statusCode).toBe(401);
    const again = await ctx.t.app.inject({ method: "POST", url: "/v1/auth/logout", headers: V, payload: { refreshToken: s.refreshToken } });
    expect(again.statusCode).toBe(204);
  });
});

describe("rate limits", () => {
  const ctx = useTestApp();

  it("limits /v1/auth/* to 20 requests/min per IP with Retry-After", async () => {
    const statuses: number[] = [];
    for (let i = 0; i < 21; i++) {
      const r = await ctx.t.app.inject({ method: "POST", url: "/v1/auth/google", headers: V, payload: { idToken: "garbage-token" } });
      statuses.push(r.statusCode);
      if (r.statusCode === 429) {
        expect(r.json().error.code).toBe("rate_limited");
        expect(Number(r.headers["retry-after"])).toBeGreaterThan(0);
      }
    }
    expect(statuses.slice(0, 20).every((s) => s === 401)).toBe(true);
    expect(statuses[20]).toBe(429);
    // Another IP is not affected.
    const other = await ctx.t.app.inject({ method: "POST", url: "/v1/auth/google", headers: V, payload: { idToken: "garbage-token" }, remoteAddress: "10.1.2.3" });
    expect(other.statusCode).toBe(401);
  });

  it("limits other routes to 120 requests/min per IP", async () => {
    let last = 0;
    for (let i = 0; i < 121; i++) {
      last = (await ctx.t.app.inject({ method: "GET", url: "/v1/billing/products", headers: V, remoteAddress: "10.9.9.9" })).statusCode;
      if (i < 120) expect(last).toBe(200);
    }
    expect(last).toBe(429);
  });
});
