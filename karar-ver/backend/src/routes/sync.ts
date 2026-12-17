import type { FastifyInstance, FastifyRequest } from "fastify";
import { z } from "zod";
import type { AppContext } from "../app.js";
import { ApiError, parseOrThrow } from "../errors.js";
import { MAX_PULL_LIMIT, pull, push, PushSchema } from "../sync/service.js";
import { getConsents } from "./me.js";

const ChangesQuery = z.object({
  since: z.string().max(128).optional(),
  limit: z
    .string()
    .regex(/^\d{1,4}$/)
    .optional()
    .transform((v) => (v === undefined ? 100 : Number.parseInt(v, 10)))
    .refine((n) => n >= 1 && n <= MAX_PULL_LIMIT, "limit must be 1..500"),
});

export function registerSyncRoutes(app: FastifyInstance, ctx: AppContext) {
  const { deps } = ctx;

  async function guard(req: FastifyRequest): Promise<string> {
    const userId = await ctx.authenticate(req);
    if (!deps.config.flags.cloudSync) throw new ApiError("upstream_unavailable", "cloud sync is temporarily disabled");
    if (!(await getConsents(deps.db, userId)).cloudSync) throw new ApiError("consent_required", "cloud sync consent required");
    return userId;
  }

  app.post("/v1/sync/push", async (req) => {
    const userId = await guard(req);
    const body = parseOrThrow(PushSchema, req.body);
    const results = await push(deps.db, ctx.cipher, userId, body.changes, deps.clock.now());
    for (const r of results) ctx.metrics.syncChanges.inc({ status: r.status });
    return { results };
  });

  app.get("/v1/sync/changes", async (req) => {
    const userId = await guard(req);
    const q = parseOrThrow(ChangesQuery, req.query);
    return pull(deps.db, ctx.cipher, userId, q.since, q.limit);
  });
}
