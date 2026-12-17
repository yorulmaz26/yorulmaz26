import type { FastifyInstance } from "fastify";
import { z } from "zod";
import type { AppContext } from "../app.js";
import { computeEntitlement } from "../billing/entitlement.js";
import { withTx, type Queryable } from "../db/pool.js";
import { ApiError, parseOrThrow } from "../errors.js";
import { writeSecurityEvent } from "../lib/securityEvents.js";
import { exportDocs } from "../sync/service.js";

export interface Consents {
  cloudSync: boolean;
  ai: boolean;
  updatedAt: number;
}

const ConsentsBody = z.object({
  cloudSync: z.boolean().optional(),
  ai: z.boolean().optional(),
  policyVersion: z.string().regex(/^[A-Za-z0-9._-]{1,32}$/),
});

interface ConsentRow {
  cloud_sync: boolean;
  ai: boolean;
  policy_version: string | null;
  updated_at: Date;
}

export async function getConsents(db: Queryable, userId: string): Promise<Consents> {
  const r = (await db.query<ConsentRow>("SELECT cloud_sync, ai, policy_version, updated_at FROM consents WHERE user_id = $1", [userId])).rows[0];
  if (!r) return { cloudSync: false, ai: false, updatedAt: 0 };
  return { cloudSync: r.cloud_sync, ai: r.ai, updatedAt: r.updated_at.getTime() };
}

export function registerMeRoutes(app: FastifyInstance, ctx: AppContext) {
  const { deps } = ctx;

  app.get("/v1/me", async (req) => {
    const userId = await ctx.authenticate(req);
    const now = deps.clock.now();
    const u = (await deps.db.query<{ created_at: Date }>("SELECT created_at FROM users WHERE id = $1", [userId])).rows[0];
    if (!u) throw new ApiError("unauthorized", "unknown account");
    return {
      id: userId,
      createdAt: u.created_at.getTime(),
      consents: await getConsents(deps.db, userId),
      entitlement: await computeEntitlement(deps.db, userId, now),
    };
  });

  app.put("/v1/me/consents", { bodyLimit: 16 * 1024 }, async (req) => {
    const userId = await ctx.authenticate(req);
    const body = parseOrThrow(ConsentsBody, req.body);
    const now = deps.clock.now();
    return withTx(deps.db, async (c) => {
      let cur = (
        await c.query<ConsentRow>("SELECT cloud_sync, ai, policy_version, updated_at FROM consents WHERE user_id = $1 FOR UPDATE", [userId])
      ).rows[0];
      if (!cur) {
        await c.query("INSERT INTO consents(user_id, cloud_sync, ai, updated_at) VALUES ($1, false, false, $2)", [userId, new Date(now)]);
        cur = { cloud_sync: false, ai: false, policy_version: null, updated_at: new Date(now) };
      }
      const next = { cloudSync: body.cloudSync ?? cur.cloud_sync, ai: body.ai ?? cur.ai };
      const policyChanged = cur.policy_version !== body.policyVersion;
      const events: [string, boolean][] = [];
      if (body.cloudSync !== undefined && (body.cloudSync !== cur.cloud_sync || policyChanged)) events.push(["cloudSync", body.cloudSync]);
      if (body.ai !== undefined && (body.ai !== cur.ai || policyChanged)) events.push(["ai", body.ai]);
      if (events.length === 0) return { cloudSync: cur.cloud_sync, ai: cur.ai, updatedAt: cur.updated_at.getTime() };

      for (const [field, value] of events) {
        await c.query("INSERT INTO consent_events(user_id, field, value, policy_version, at) VALUES ($1, $2, $3, $4, $5)", [
          userId,
          field,
          value,
          body.policyVersion,
          new Date(now),
        ]);
      }
      await c.query("UPDATE consents SET cloud_sync = $2, ai = $3, policy_version = $4, updated_at = $5 WHERE user_id = $1", [
        userId,
        next.cloudSync,
        next.ai,
        body.policyVersion,
        new Date(now),
      ]);
      if (!next.cloudSync) {
        // Withdrawing cloud-sync consent erases all server-side synced data.
        await c.query("DELETE FROM sync_docs WHERE user_id = $1", [userId]);
      }
      return { ...next, updatedAt: now };
    });
  });

  app.get("/v1/me/export", async (req, reply) => {
    const userId = await ctx.authenticate(req);
    const db = deps.db;
    const u = (await db.query<{ created_at: Date }>("SELECT created_at FROM users WHERE id = $1", [userId])).rows[0]!;
    const history = (
      await db.query<{ field: string; value: boolean; policy_version: string; at: Date }>(
        "SELECT field, value, policy_version, at FROM consent_events WHERE user_id = $1 ORDER BY id",
        [userId],
      )
    ).rows;
    const purchases = (
      await db.query<{
        product_id: string;
        state: string;
        expires_at: Date | null;
        auto_renewing: boolean;
        acknowledged: boolean;
        superseded: boolean;
        created_at: Date;
        updated_at: Date;
      }>(
        "SELECT product_id, state, expires_at, auto_renewing, acknowledged, superseded, created_at, updated_at FROM purchases WHERE user_id = $1 ORDER BY created_at",
        [userId],
      )
    ).rows;
    const usage = (
      await db.query<{ window_kind: string; window_start: Date; count: number }>(
        "SELECT window_kind, window_start, count FROM ai_usage WHERE user_id = $1 ORDER BY window_start",
        [userId],
      )
    ).rows;
    const sessions = (
      await db.query<{ created_at: Date; expires_at: Date; revoked_at: Date | null }>(
        "SELECT created_at, expires_at, revoked_at FROM refresh_tokens WHERE user_id = $1 ORDER BY created_at",
        [userId],
      )
    ).rows;
    const secEvents = (
      await db.query<{ type: string; at: Date }>("SELECT type, at FROM security_events WHERE user_id = $1 ORDER BY id", [userId])
    ).rows;
    void reply.header("content-disposition", 'attachment; filename="karar-ver-export.json"');
    return {
      exportedAt: deps.clock.now(),
      account: { id: userId, createdAt: u.created_at.getTime() },
      consents: await getConsents(db, userId),
      consentHistory: history.map((h) => ({ field: h.field, value: h.value, policyVersion: h.policy_version, at: h.at.getTime() })),
      syncDocs: await exportDocs(db, ctx.cipher, userId),
      purchases: purchases.map((p) => ({
        productId: p.product_id,
        state: p.state,
        expiresAt: p.expires_at?.getTime() ?? null,
        autoRenewing: p.auto_renewing,
        acknowledged: p.acknowledged,
        superseded: p.superseded,
        createdAt: p.created_at.getTime(),
        updatedAt: p.updated_at.getTime(),
      })),
      entitlement: await computeEntitlement(db, userId, deps.clock.now()),
      aiUsage: usage.map((x) => ({ window: x.window_kind, windowStart: x.window_start.getTime(), count: x.count })),
      sessions: sessions.map((s) => ({
        createdAt: s.created_at.getTime(),
        expiresAt: s.expires_at.getTime(),
        revokedAt: s.revoked_at?.getTime() ?? null,
      })),
      securityEvents: secEvents.map((e) => ({ type: e.type, at: e.at.getTime() })),
    };
  });

  app.delete("/v1/me", async (req, reply) => {
    const userId = await ctx.authenticate(req);
    const now = deps.clock.now();
    await withTx(deps.db, async (c) => {
      // Detach audit rows from the person before deleting: drop their pseudonymous IP hashes too.
      await c.query("UPDATE security_events SET ip_hash = NULL WHERE user_id = $1", [userId]);
      // Cascades to refresh_tokens, consents, consent_events, sync_docs, purchases, ai_usage;
      // security_events.user_id is set to NULL.
      await c.query("DELETE FROM users WHERE id = $1", [userId]);
      await writeSecurityEvent(c, { type: "account_deleted", userId: null, ipHash: null, at: now });
    });
    return reply.status(204).send();
  });
}
