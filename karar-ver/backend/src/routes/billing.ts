import type { FastifyInstance } from "fastify";
import { z } from "zod";
import type { AppContext } from "../app.js";
import { KNOWN_PRODUCT_IDS, PRODUCTS } from "../billing/entitlement.js";
import { processRtdn, PubSubPushSchema, verifyPurchase } from "../billing/service.js";
import { ApiError, parseOrThrow } from "../errors.js";

const VerifyBody = z.object({
  productId: z.string().min(1).max(100),
  purchaseToken: z.string().min(1).max(4096),
});

export function registerBillingRoutes(app: FastifyInstance, ctx: AppContext) {
  const { deps, metrics } = ctx;

  app.get("/v1/billing/products", async () => ({
    subscriptions: PRODUCTS.map((p) => ({ productId: p.productId, basePlans: [...p.basePlans] })),
  }));

  app.post("/v1/billing/verify", { bodyLimit: 16 * 1024 }, async (req) => {
    const userId = await ctx.authenticate(req);
    const body = parseOrThrow(VerifyBody, req.body);
    if (!deps.config.flags.billing || !deps.playApi) throw new ApiError("upstream_unavailable", "billing is not available");
    if (!KNOWN_PRODUCT_IDS.has(body.productId)) throw new ApiError("bad_request", "unknown productId");
    try {
      const ent = await verifyPurchase(deps.db, deps.config, deps.playApi, userId, body.productId, body.purchaseToken, deps.clock.now(), ctx.ipHash(req));
      metrics.billingEvents.inc({ kind: "verify", outcome: ent.state });
      return ent;
    } catch (err) {
      if (err instanceof ApiError) {
        metrics.billingEvents.inc({ kind: "verify", outcome: err.code });
        if (err.code === "conflict") metrics.securityEvents.inc({ type: "purchase_token_conflict" });
      }
      throw err;
    }
  });

  // Google Cloud Pub/Sub push endpoint for Play Real-time Developer Notifications.
  app.post("/v1/billing/rtdn", { bodyLimit: 128 * 1024 }, async (req, reply) => {
    const h = req.headers.authorization ?? "";
    const token = h.startsWith("Bearer ") ? h.slice(7).trim() : "";
    try {
      if (!token) throw new Error("missing");
      await deps.pubSubVerifier.verify(token);
    } catch {
      metrics.securityEvents.inc({ type: "rtdn_auth_failed" });
      throw new ApiError("unauthorized", "invalid push token");
    }
    if (!deps.playApi) throw new ApiError("upstream_unavailable", "billing is not configured");
    const parsed = PubSubPushSchema.safeParse(req.body);
    if (!parsed.success) {
      metrics.billingEvents.inc({ kind: "rtdn", outcome: "malformed" });
      return reply.status(204).send();
    }
    const outcome = await processRtdn(deps.db, deps.config, deps.playApi, parsed.data.message.data, deps.clock.now());
    metrics.billingEvents.inc({ kind: "rtdn", outcome });
    return reply.status(204).send();
  });
}
