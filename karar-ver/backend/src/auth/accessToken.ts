import { randomUUID } from "node:crypto";
import { errors, jwtVerify, SignJWT } from "jose";
import type { Config } from "../config.js";
import { ApiError } from "../errors.js";

export async function signAccessToken(config: Config, userId: string, nowMs: number): Promise<{ token: string; expiresAt: number }> {
  const iat = Math.floor(nowMs / 1000);
  const exp = iat + Math.floor(config.accessTokenTtlMs / 1000);
  const token = await new SignJWT({})
    .setProtectedHeader({ alg: "HS256", typ: "JWT" })
    .setIssuer(config.jwtIssuer)
    .setAudience(config.jwtAudience)
    .setSubject(userId)
    .setIssuedAt(iat)
    .setExpirationTime(exp)
    .setJti(randomUUID())
    .sign(config.jwtSecret);
  return { token, expiresAt: exp * 1000 };
}

/** Returns the user id (sub). Throws ApiError 401 (token_expired | unauthorized). */
export async function verifyAccessToken(config: Config, token: string, nowMs: number): Promise<string> {
  try {
    const { payload } = await jwtVerify(token, config.jwtSecret, {
      issuer: config.jwtIssuer,
      audience: config.jwtAudience,
      algorithms: ["HS256"],
      currentDate: new Date(nowMs),
      requiredClaims: ["sub", "exp", "jti", "iat"],
    });
    if (typeof payload.sub !== "string" || !/^[0-9a-f-]{36}$/.test(payload.sub)) throw new ApiError("unauthorized", "invalid token");
    return payload.sub;
  } catch (err) {
    if (err instanceof ApiError) throw err;
    if (err instanceof errors.JWTExpired) throw new ApiError("token_expired", "access token expired");
    throw new ApiError("unauthorized", "invalid access token");
  }
}
