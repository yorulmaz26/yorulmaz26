import { randomUUID } from "node:crypto";
import Fastify, { LogController, type FastifyBaseLogger, type FastifyInstance, type FastifyRequest } from "fastify";
import helmet from "@fastify/helmet";
import rateLimit from "@fastify/rate-limit";
import { verifyAccessToken } from "./auth/accessToken.js";
import { DataCipher } from "./crypto/dataCipher.js";
import { pepperedHash } from "./crypto/hash.js";
import type { Deps } from "./deps.js";
import { ApiError, errorBody } from "./errors.js";
import { createLogger } from "./logger.js";
import { createMetrics, type Metrics } from "./metrics.js";
import { registerAiRoutes } from "./routes/ai.js";
import { registerAuthRoutes } from "./routes/auth.js";
import { registerBillingRoutes } from "./routes/billing.js";
import { registerMeRoutes } from "./routes/me.js";
import { registerOpsRoutes } from "./routes/ops.js";
import { registerSyncRoutes } from "./routes/sync.js";
import { registerTelemetryRoutes } from "./routes/telemetry.js";

export interface AppContext {
  deps: Deps;
  metrics: Metrics;
  cipher: DataCipher;
  ipHash(req: FastifyRequest): string;
  /** Verifies the bearer access token and that the user still exists. Returns the user id. */
  authenticate(req: FastifyRequest): Promise<string>;
}

export const BODY_LIMIT_BYTES = 4 * 1024 * 1024;

/** Paths that are reachable regardless of X-App-Version (ops, config, and Google's RTDN push). */
const VERSION_EXEMPT = new Set(["/healthz", "/readyz", "/metrics", "/v1/config", "/v1/billing/rtdn"]);
/** Paths excluded from the per-IP global rate limit (infrastructure callers). */
const RATE_LIMIT_EXEMPT = new Set(["/healthz", "/readyz", "/metrics", "/v1/billing/rtdn"]);

function pathOf(url: string): string {
  const q = url.indexOf("?");
  return q === -1 ? url : url.slice(0, q);
}

export async function buildApp(deps: Deps, opts: { collectDefaultMetrics?: boolean } = {}): Promise<FastifyInstance> {
  const { config } = deps;
  const logger = createLogger(config.logLevel, deps.logStream);
  const app = Fastify({
    loggerInstance: logger as FastifyBaseLogger,
    logController: new LogController({ disableRequestLogging: true }),
    trustProxy:
      typeof config.trustProxy === "number"
        ? ((hops: number) => (_addr: string, i: number) => i < hops)(config.trustProxy)
        : config.trustProxy,
    bodyLimit: BODY_LIMIT_BYTES,
    genReqId: () => randomUUID(),
    requestIdHeader: false,
    return503OnClosing: true,
  });

  const metrics = createMetrics(opts.collectDefaultMetrics ?? true);
  const cipher = new DataCipher(config.dataKeys, config.dataKeyActive);
  const ctx: AppContext = {
    deps,
    metrics,
    cipher,
    ipHash: (req) => pepperedHash(config.subPepper, "ip", req.ip),
    async authenticate(req) {
      const h = req.headers.authorization;
      if (!h || !h.startsWith("Bearer ") || h.length > 4096) throw new ApiError("unauthorized", "missing bearer token");
      const userId = await verifyAccessToken(config, h.slice(7).trim(), deps.clock.now());
      const exists = await deps.db.query("SELECT 1 FROM users WHERE id = $1", [userId]);
      if (exists.rowCount === 0) throw new ApiError("unauthorized", "unknown account");
      return userId;
    },
  };

  await app.register(helmet, {
    global: true,
    contentSecurityPolicy: { directives: { defaultSrc: ["'none'"], frameAncestors: ["'none'"] } },
    crossOriginResourcePolicy: { policy: "same-origin" },
    referrerPolicy: { policy: "no-referrer" },
    hsts: { maxAge: 31536000, includeSubDomains: true },
  });

  await app.register(rateLimit, {
    global: true,
    max: 120,
    timeWindow: "1 minute",
    keyGenerator: (req) => req.ip,
    allowList: (req) => RATE_LIMIT_EXEMPT.has(pathOf(req.url)),
    errorResponseBuilder: (_req, c) => new ApiError("rate_limited", "too many requests", Math.max(1, Math.ceil(c.ttl / 1000))),
  });

  app.addHook("onRequest", async (req, reply) => {
    reply.header("x-request-id", req.id);
    reply.header("cache-control", "no-store");
    if (VERSION_EXEMPT.has(pathOf(req.url))) return;
    const raw = req.headers["x-app-version"];
    if (raw === undefined) return;
    const v = Array.isArray(raw) ? raw[0] : raw;
    if (!v || !/^\d{1,9}$/.test(v)) throw new ApiError("bad_request", "invalid X-App-Version");
    if (Number.parseInt(v, 10) < config.minSupportedVersionCode) {
      throw new ApiError("upgrade_required", "this app version is no longer supported; please update");
    }
  });

  app.addHook("onResponse", async (req, reply) => {
    const route = req.routeOptions.url ?? "unmatched";
    const seconds = reply.elapsedTime / 1000;
    metrics.httpRequests.inc({ method: req.method, route, status: String(reply.statusCode) });
    metrics.httpDuration.observe({ method: req.method, route }, seconds);
    // Only metadata: never headers, query strings, bodies or user content.
    req.log.info({ method: req.method, route, status: reply.statusCode, ms: Math.round(reply.elapsedTime) }, "request");
  });

  app.setErrorHandler((err, req, reply) => {
    let apiErr: ApiError;
    if (err instanceof ApiError) {
      apiErr = err;
    } else {
      const e = err as { code?: string; statusCode?: number };
      if (e.code === "FST_ERR_CTP_BODY_TOO_LARGE") apiErr = new ApiError("payload_too_large", "request body too large");
      else if (e.statusCode === 429) apiErr = new ApiError("rate_limited", "too many requests");
      else if (typeof e.statusCode === "number" && e.statusCode >= 400 && e.statusCode < 500)
        apiErr = new ApiError("bad_request", "malformed request");
      else {
        req.log.error({ err, route: req.routeOptions.url }, "unhandled error");
        apiErr = new ApiError("internal", "internal error");
      }
    }
    if (apiErr.retryAfterSeconds !== undefined) reply.header("retry-after", String(apiErr.retryAfterSeconds));
    void reply.status(apiErr.statusCode).send(errorBody(apiErr.code, apiErr.message));
  });

  app.setNotFoundHandler((_req, reply) => {
    void reply.status(404).send(errorBody("not_found", "not found"));
  });

  registerOpsRoutes(app, ctx);
  registerAuthRoutes(app, ctx);
  registerMeRoutes(app, ctx);
  registerSyncRoutes(app, ctx);
  registerBillingRoutes(app, ctx);
  registerAiRoutes(app, ctx);
  registerTelemetryRoutes(app, ctx);

  return app;
}
