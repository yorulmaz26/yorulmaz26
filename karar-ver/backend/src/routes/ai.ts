import type { FastifyInstance } from "fastify";
import type { AppContext } from "../app.js";
import { consumeAiQuota } from "../ai/quota.js";
import { runAssist } from "../ai/service.js";
import { AiAssistRequestSchema, AiUpstreamError } from "../ai/types.js";
import { hasFeature } from "../billing/entitlement.js";
import { ApiError, parseOrThrow } from "../errors.js";
import { getConsents } from "./me.js";

export function registerAiRoutes(app: FastifyInstance, ctx: AppContext) {
  const { deps, metrics } = ctx;

  // Content of AI requests/responses is never logged or stored; only counters are kept.
  app.post("/v1/ai/assist", { bodyLimit: 64 * 1024 }, async (req) => {
    const userId = await ctx.authenticate(req);
    const body = parseOrThrow(AiAssistRequestSchema, req.body);
    if (!deps.config.flags.ai || !deps.aiClient) throw new ApiError("upstream_unavailable", "AI assistant is not available");
    const now = deps.clock.now();
    if (!(await getConsents(deps.db, userId)).ai) throw new ApiError("consent_required", "AI consent required");
    if (!(await hasFeature(deps.db, userId, "ai_assist", now))) throw new ApiError("entitlement_required", "premium required");
    const retryAfter = await consumeAiQuota(deps.db, userId, now);
    if (retryAfter !== null) {
      metrics.aiRequests.inc({ outcome: "quota" });
      throw new ApiError("rate_limited", "AI quota exceeded", retryAfter);
    }
    try {
      const { response, outcome } = await runAssist(deps.aiClient, body);
      metrics.aiRequests.inc({ outcome });
      return response;
    } catch (err) {
      if (err instanceof AiUpstreamError) {
        metrics.aiRequests.inc({ outcome: `upstream_${err.kind}` });
        req.log.warn({ kind: err.kind }, "ai upstream error");
        throw new ApiError("upstream_unavailable", "AI assistant temporarily unavailable", err.retryAfterSeconds ?? 30);
      }
      throw err;
    }
  });
}
