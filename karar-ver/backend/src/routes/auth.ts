import type { FastifyInstance } from "fastify";
import { z } from "zod";
import type { AppContext } from "../app.js";
import { RefreshReuseError, revokeFamilyByToken, rotateRefreshToken, signInWithGoogleSub } from "../auth/sessions.js";
import { ApiError, parseOrThrow } from "../errors.js";

const GoogleBody = z.object({ idToken: z.string().min(10).max(8192) });
const RefreshBody = z.object({ refreshToken: z.string().min(16).max(512) });

const AUTH_RATE_LIMIT = { rateLimit: { max: 20, timeWindow: "1 minute" } };

export function registerAuthRoutes(app: FastifyInstance, ctx: AppContext) {
  const { deps, metrics } = ctx;

  app.post("/v1/auth/google", { config: AUTH_RATE_LIMIT, bodyLimit: 16 * 1024 }, async (req) => {
    const body = parseOrThrow(GoogleBody, req.body);
    let identity;
    try {
      identity = await deps.googleIdVerifier.verify(body.idToken);
    } catch {
      metrics.securityEvents.inc({ type: "google_token_rejected" });
      throw new ApiError("unauthorized", "invalid Google ID token");
    }
    if (!identity.emailVerified) {
      metrics.securityEvents.inc({ type: "google_token_rejected" });
      throw new ApiError("unauthorized", "Google account email is not verified");
    }
    const { session } = await signInWithGoogleSub(deps.db, deps.config, identity.sub, deps.clock.now(), ctx.ipHash(req));
    return session;
  });

  app.post("/v1/auth/refresh", { config: AUTH_RATE_LIMIT, bodyLimit: 16 * 1024 }, async (req) => {
    const body = parseOrThrow(RefreshBody, req.body);
    try {
      return await rotateRefreshToken(deps.db, deps.config, body.refreshToken, deps.clock.now(), ctx.ipHash(req));
    } catch (err) {
      if (err instanceof RefreshReuseError) {
        metrics.securityEvents.inc({ type: "refresh_token_reuse" });
        req.log.warn("refresh token reuse detected; session family revoked");
        throw new ApiError("unauthorized", "session revoked");
      }
      throw err;
    }
  });

  app.post("/v1/auth/logout", { config: AUTH_RATE_LIMIT, bodyLimit: 16 * 1024 }, async (req, reply) => {
    const body = parseOrThrow(RefreshBody, req.body);
    await revokeFamilyByToken(deps.db, deps.config, body.refreshToken, deps.clock.now(), ctx.ipHash(req));
    return reply.status(204).send();
  });
}
