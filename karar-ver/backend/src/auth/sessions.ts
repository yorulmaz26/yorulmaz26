import { randomUUID } from "node:crypto";
import type pg from "pg";
import type { Config } from "../config.js";
import { pepperedHash, randomToken } from "../crypto/hash.js";
import { withTx, type Queryable } from "../db/pool.js";
import { ApiError } from "../errors.js";
import { writeSecurityEvent } from "../lib/securityEvents.js";
import { signAccessToken } from "./accessToken.js";

export interface Session {
  accessToken: string;
  accessTokenExpiresAt: number;
  refreshToken: string;
  refreshTokenExpiresAt: number;
  user: { id: string; createdAt: number };
}

async function insertRefreshToken(db: Queryable, config: Config, userId: string, familyId: string, nowMs: number) {
  const raw = randomToken(32);
  const id = randomUUID();
  const expiresAt = nowMs + config.refreshTokenTtlMs;
  await db.query(
    "INSERT INTO refresh_tokens(id, user_id, family_id, token_hash, expires_at, created_at) VALUES ($1, $2, $3, $4, $5, $6)",
    [id, userId, familyId, pepperedHash(config.subPepper, "refresh-token", raw), new Date(expiresAt), new Date(nowMs)],
  );
  return { id, raw, expiresAt };
}

async function buildSession(
  db: Queryable,
  config: Config,
  user: { id: string; createdAt: number },
  familyId: string,
  nowMs: number,
): Promise<{ session: Session; refreshId: string }> {
  const rt = await insertRefreshToken(db, config, user.id, familyId, nowMs);
  const at = await signAccessToken(config, user.id, nowMs);
  return {
    refreshId: rt.id,
    session: {
      accessToken: at.token,
      accessTokenExpiresAt: at.expiresAt,
      refreshToken: rt.raw,
      refreshTokenExpiresAt: rt.expiresAt,
      user,
    },
  };
}

/** Finds or creates the user for a verified Google subject and opens a new session family. */
export async function signInWithGoogleSub(
  pool: pg.Pool,
  config: Config,
  sub: string,
  nowMs: number,
  ipHash: string | null,
): Promise<{ session: Session; created: boolean }> {
  const subHash = pepperedHash(config.subPepper, "google-sub", sub);
  return withTx(pool, async (c) => {
    const ins = await c.query<{ id: string; created_at: Date }>(
      "INSERT INTO users(google_sub_hash, created_at) VALUES ($1, $2) ON CONFLICT (google_sub_hash) DO NOTHING RETURNING id, created_at",
      [subHash, new Date(nowMs)],
    );
    let row = ins.rows[0];
    const created = row !== undefined;
    if (!row) {
      row = (await c.query<{ id: string; created_at: Date }>("SELECT id, created_at FROM users WHERE google_sub_hash = $1", [subHash]))
        .rows[0];
      if (!row) throw new ApiError("internal", "user lookup failed");
    } else {
      await c.query("INSERT INTO consents(user_id, cloud_sync, ai, updated_at) VALUES ($1, false, false, $2)", [row.id, new Date(nowMs)]);
      await writeSecurityEvent(c, { type: "user_created", userId: row.id, ipHash, at: nowMs });
    }
    const { session } = await buildSession(c, config, { id: row.id, createdAt: row.created_at.getTime() }, randomUUID(), nowMs);
    return { session, created };
  });
}

interface RefreshRow {
  id: string;
  user_id: string;
  family_id: string;
  expires_at: Date;
  revoked_at: Date | null;
  replaced_by: string | null;
  user_created_at: Date;
}

export class RefreshReuseError extends Error {}

/**
 * Rotates a refresh token. A token that was already rotated or revoked is treated as
 * stolen: the whole family is revoked, a security event is written, and 401 is returned.
 */
export async function rotateRefreshToken(
  pool: pg.Pool,
  config: Config,
  rawToken: string,
  nowMs: number,
  ipHash: string | null,
): Promise<Session> {
  const hash = pepperedHash(config.subPepper, "refresh-token", rawToken);
  let reuse = false;
  const result = await withTx(pool, async (c) => {
    const row = (
      await c.query<RefreshRow>(
        `SELECT rt.id, rt.user_id, rt.family_id, rt.expires_at, rt.revoked_at, rt.replaced_by, u.created_at AS user_created_at
           FROM refresh_tokens rt JOIN users u ON u.id = rt.user_id
          WHERE rt.token_hash = $1 FOR UPDATE OF rt`,
        [hash],
      )
    ).rows[0];
    if (!row) return null;
    if (row.revoked_at !== null || row.replaced_by !== null) {
      await c.query("UPDATE refresh_tokens SET revoked_at = $2 WHERE family_id = $1 AND revoked_at IS NULL", [
        row.family_id,
        new Date(nowMs),
      ]);
      await writeSecurityEvent(c, { type: "refresh_token_reuse", userId: row.user_id, ipHash, at: nowMs });
      reuse = true;
      return null;
    }
    if (row.expires_at.getTime() <= nowMs) return null;
    const { session, refreshId } = await buildSession(
      c,
      config,
      { id: row.user_id, createdAt: row.user_created_at.getTime() },
      row.family_id,
      nowMs,
    );
    await c.query("UPDATE refresh_tokens SET revoked_at = $2, replaced_by = $3 WHERE id = $1", [row.id, new Date(nowMs), refreshId]);
    return session;
  });
  if (!result) {
    if (reuse) throw new RefreshReuseError("refresh token reuse");
    throw new ApiError("unauthorized", "invalid refresh token");
  }
  return result;
}

/** Revokes the whole session family of the given token. Unknown tokens are ignored (idempotent). */
export async function revokeFamilyByToken(pool: pg.Pool, config: Config, rawToken: string, nowMs: number, ipHash: string | null) {
  const hash = pepperedHash(config.subPepper, "refresh-token", rawToken);
  await withTx(pool, async (c) => {
    const row = (await c.query<{ family_id: string; user_id: string }>("SELECT family_id, user_id FROM refresh_tokens WHERE token_hash = $1", [hash]))
      .rows[0];
    if (!row) return;
    await c.query("UPDATE refresh_tokens SET revoked_at = $2 WHERE family_id = $1 AND revoked_at IS NULL", [row.family_id, new Date(nowMs)]);
    await writeSecurityEvent(c, { type: "logout", userId: row.user_id, ipHash, at: nowMs });
  });
}
