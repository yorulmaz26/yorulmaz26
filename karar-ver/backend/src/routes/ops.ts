import type { FastifyInstance } from "fastify";
import { z } from "zod";
import type { AppContext } from "../app.js";
import { constantTimeEquals } from "../crypto/hash.js";
import { ApiError, parseOrThrow } from "../errors.js";

const ConfigQuery = z.object({ versionCode: z.string().regex(/^\d{1,9}$/).optional() });

export function registerOpsRoutes(app: FastifyInstance, ctx: AppContext) {
  const { config, db } = ctx.deps;

  app.get("/healthz", async () => ({ status: "ok" }));

  app.get("/readyz", async (_req, reply) => {
    try {
      await db.query("SELECT 1");
      return { status: "ok" };
    } catch {
      return reply.status(503).send({ error: { code: "upstream_unavailable", message: "database unavailable" } });
    }
  });

  app.get("/metrics", async (req, reply) => {
    const h = req.headers.authorization ?? "";
    const token = h.startsWith("Bearer ") ? h.slice(7).trim() : "";
    if (!token || !constantTimeEquals(token, config.metricsToken)) throw new ApiError("unauthorized", "metrics token required");
    return reply.header("content-type", ctx.metrics.registry.contentType).send(await ctx.metrics.registry.metrics());
  });

  app.get("/v1/config", async (req) => {
    parseOrThrow(ConfigQuery, req.query);
    return {
      minSupportedVersionCode: config.minSupportedVersionCode,
      latestVersionCode: config.latestVersionCode,
      policyVersion: config.policyVersion,
      flags: {
        cloudSync: config.flags.cloudSync,
        ai: config.flags.ai && ctx.deps.aiClient !== null,
        billing: config.flags.billing && ctx.deps.playApi !== null,
      },
    };
  });
}
