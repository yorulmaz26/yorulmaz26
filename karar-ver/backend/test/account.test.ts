import { randomUUID } from "node:crypto";
import { describe, expect, it } from "vitest";
import { auth, grantPremium, setConsents, signIn, V } from "./helpers.js";
import { useTestApp } from "./setupApp.js";
import { runMaintenance } from "../src/maintenance.js";

const USER_TABLES = ["refresh_tokens", "consents", "consent_events", "sync_docs", "purchases", "ai_usage"];

describe("account export and deletion", () => {
  const ctx = useTestApp();

  async function fullUser() {
    const s = await signIn(ctx.t);
    await setConsents(ctx.t, s, { cloudSync: true, ai: true });
    const token = await grantPremium(ctx.t, s);
    const docId = randomUUID();
    await ctx.t.app.inject({
      method: "POST",
      url: "/v1/sync/push",
      headers: auth(s),
      payload: { changes: [{ collection: "decisions", id: docId, baseVersion: 0, deleted: false, payload: { title: "Ev mi araba mı" } }] },
    });
    await ctx.t.app.inject({
      method: "POST",
      url: "/v1/ai/assist",
      headers: auth(s),
      payload: { task: "criteria", locale: "tr", input: { title: "Ev mi araba mı" } },
    });
    return { s, token, docId };
  }

  it("export returns decrypted docs, consent history and purchases without token hashes", async () => {
    const { s, token, docId } = await fullUser();
    const r = await ctx.t.app.inject({ method: "GET", url: "/v1/me/export", headers: auth(s) });
    expect(r.statusCode).toBe(200);
    const e = r.json();
    expect(e.account).toEqual({ id: s.user.id, createdAt: s.user.createdAt });
    expect(e.consents).toMatchObject({ cloudSync: true, ai: true });
    expect(e.consentHistory).toEqual([
      { field: "cloudSync", value: true, policyVersion: "2026-12", at: ctx.t.clock.now() },
      { field: "ai", value: true, policyVersion: "2026-12", at: ctx.t.clock.now() },
    ]);
    expect(e.syncDocs).toEqual([
      { collection: "decisions", id: docId, version: 1, deleted: false, updatedAt: ctx.t.clock.now(), payload: { title: "Ev mi araba mı" } },
    ]);
    expect(e.purchases).toHaveLength(1);
    expect(e.purchases[0]).toMatchObject({ productId: "karar_ver_premium", state: "active" });
    expect(e.aiUsage.length).toBe(2);
    const text = r.body;
    expect(text).not.toContain(token);
    expect(text).not.toMatch(/token_hash|purchase_token|google_sub|[0-9a-f]{64}/);
  });

  it("DELETE /v1/me removes every user row in one transaction and leaves an anonymized event", async () => {
    const { s } = await fullUser();
    const uid = s.user.id;
    for (const t of USER_TABLES) {
      const n = (await ctx.pool.query(`SELECT count(*)::int AS n FROM ${t} WHERE user_id = $1`, [uid])).rows[0].n;
      expect(n, t).toBeGreaterThan(0);
    }
    const before = (await ctx.pool.query("SELECT count(*)::int AS n FROM security_events WHERE type = 'account_deleted'")).rows[0].n;

    const del = await ctx.t.app.inject({ method: "DELETE", url: "/v1/me", headers: auth(s) });
    expect(del.statusCode).toBe(204);

    expect((await ctx.pool.query("SELECT count(*)::int AS n FROM users WHERE id = $1", [uid])).rows[0].n).toBe(0);
    for (const t of [...USER_TABLES, "security_events"]) {
      const n = (await ctx.pool.query(`SELECT count(*)::int AS n FROM ${t} WHERE user_id = $1`, [uid])).rows[0].n;
      expect(n, t).toBe(0);
    }
    const after = (await ctx.pool.query("SELECT user_id, ip_hash, details FROM security_events WHERE type = 'account_deleted' ORDER BY id DESC LIMIT 1")).rows;
    expect((await ctx.pool.query("SELECT count(*)::int AS n FROM security_events WHERE type = 'account_deleted'")).rows[0].n).toBe(before + 1);
    expect(after[0]).toEqual({ user_id: null, ip_hash: null, details: {} });
    // The user's earlier audit rows are detached and their IP hashes removed.
    const orphan = await ctx.pool.query("SELECT count(*)::int AS n FROM security_events WHERE user_id IS NULL AND type = 'user_created' AND ip_hash IS NOT NULL AND at = $1", [new Date(s.user.createdAt)]);
    expect(orphan.rows[0].n).toBe(0);

    // Old access token no longer works; refresh token is gone.
    expect((await ctx.t.app.inject({ method: "GET", url: "/v1/me", headers: auth(s) })).statusCode).toBe(401);
    expect((await ctx.t.app.inject({ method: "POST", url: "/v1/auth/refresh", headers: V, payload: { refreshToken: s.refreshToken } })).statusCode).toBe(401);
  });

  it("signing in again after deletion creates a fresh, empty account", async () => {
    const { s } = await fullUser();
    await ctx.t.app.inject({ method: "DELETE", url: "/v1/me", headers: auth(s) });
    const again = await signIn(ctx.t, s.sub);
    expect(again.user.id).not.toBe(s.user.id);
    const me = (await ctx.t.app.inject({ method: "GET", url: "/v1/me", headers: auth(again) })).json();
    expect(me).toMatchObject({ consents: { cloudSync: false, ai: false }, entitlement: { premium: false, state: "none" } });
  });

  it("consents: records history with policy version, partial updates keep other fields", async () => {
    const s = await signIn(ctx.t);
    const c1 = await setConsents(ctx.t, s, { ai: true });
    expect(c1).toMatchObject({ cloudSync: false, ai: true });
    const c2 = await setConsents(ctx.t, s, { cloudSync: true });
    expect(c2).toMatchObject({ cloudSync: true, ai: true });
    await setConsents(ctx.t, s, { cloudSync: true }); // no change -> no new event
    const n = (await ctx.pool.query("SELECT count(*)::int AS n FROM consent_events WHERE user_id = $1", [s.user.id])).rows[0].n;
    expect(n).toBe(2);
    const bad = await ctx.t.app.inject({ method: "PUT", url: "/v1/me/consents", headers: auth(s), payload: { ai: true } });
    expect(bad.statusCode).toBe(400);
  });

  it("maintenance purges tombstones after 90 days", async () => {
    const s = await signIn(ctx.t);
    await setConsents(ctx.t, s, { cloudSync: true });
    const id = randomUUID();
    await ctx.t.app.inject({ method: "POST", url: "/v1/sync/push", headers: auth(s), payload: { changes: [{ collection: "decisions", id, baseVersion: 0, deleted: true, payload: null }] } });
    await runMaintenance(ctx.pool, ctx.t.clock.now() + 89 * 86_400_000);
    expect((await ctx.pool.query("SELECT count(*)::int AS n FROM sync_docs WHERE user_id = $1", [s.user.id])).rows[0].n).toBe(1);
    await runMaintenance(ctx.pool, ctx.t.clock.now() + 91 * 86_400_000);
    expect((await ctx.pool.query("SELECT count(*)::int AS n FROM sync_docs WHERE user_id = $1", [s.user.id])).rows[0].n).toBe(0);
  });
});
