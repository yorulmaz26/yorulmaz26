import type pg from "pg";
import { z } from "zod";
import { DataCipher } from "../crypto/dataCipher.js";
import { withTx, type Queryable } from "../db/pool.js";
import { ApiError } from "../errors.js";

export const COLLECTIONS = ["decisions", "templates"] as const;
export type Collection = (typeof COLLECTIONS)[number];
export const MAX_PAYLOAD_BYTES = 256 * 1024;
export const MAX_CHANGES = 100;
export const MAX_PULL_LIMIT = 500;
export const TOMBSTONE_RETENTION_MS = 90 * 24 * 60 * 60 * 1000;

const PayloadSchema = z.record(z.string(), z.unknown());

export const PushSchema = z.object({
  changes: z
    .array(
      z.object({
        collection: z.enum(COLLECTIONS),
        id: z.uuid(),
        baseVersion: z.number().int().min(0).max(2_000_000_000),
        deleted: z.boolean(),
        payload: PayloadSchema.nullable().optional(),
      }),
    )
    .max(MAX_CHANGES),
});
export type PushChange = z.infer<typeof PushSchema>["changes"][number];

export interface Doc {
  collection: Collection;
  id: string;
  version: number;
  deleted: boolean;
  updatedAt: number;
  payload: Record<string, unknown> | null;
}

export type PushResult =
  | { id: string; status: "applied"; version: number; updatedAt: number }
  | { id: string; status: "conflict"; server: Doc | null };

interface DocRow {
  collection: Collection;
  id: string;
  version: number;
  deleted: boolean;
  updated_at: Date;
  key_id: string | null;
  iv: Buffer | null;
  ciphertext: Buffer | null;
  tag: Buffer | null;
  seq: string;
}

export function rowToDoc(cipher: DataCipher, userId: string, r: DocRow): Doc {
  let payload: Record<string, unknown> | null = null;
  if (!r.deleted && r.ciphertext && r.iv && r.tag && r.key_id) {
    const plain = cipher.decrypt(
      { keyId: r.key_id, iv: r.iv, ciphertext: r.ciphertext, tag: r.tag },
      DataCipher.aad(userId, r.collection, r.id, r.version),
    );
    payload = JSON.parse(plain.toString("utf8")) as Record<string, unknown>;
  }
  return { collection: r.collection, id: r.id, version: r.version, deleted: r.deleted, updatedAt: r.updated_at.getTime(), payload };
}

/** Validates sizes up front so a too-large change rejects the whole request before any write. */
export function preparePush(changes: PushChange[]): { change: PushChange; plaintext: Buffer | null }[] {
  return changes.map((change) => {
    if (change.deleted) return { change, plaintext: null };
    if (change.payload == null) throw new ApiError("bad_request", "payload is required unless deleted");
    const plaintext = Buffer.from(JSON.stringify(change.payload), "utf8");
    if (plaintext.length > MAX_PAYLOAD_BYTES) throw new ApiError("payload_too_large", "payload exceeds 256 KB");
    return { change, plaintext };
  });
}

export async function push(
  pool: pg.Pool,
  cipher: DataCipher,
  userId: string,
  changes: PushChange[],
  nowMs: number,
): Promise<PushResult[]> {
  const prepared = preparePush(changes);
  return withTx(pool, async (c) => {
    const results: PushResult[] = new Array(prepared.length);
    // Lock rows in a deterministic order to avoid deadlocks between concurrent pushes;
    // results are reported in request order.
    const order = prepared
      .map((p, idx) => ({ ...p, idx }))
      .sort((a, b) => (a.change.collection + a.change.id).localeCompare(b.change.collection + b.change.id) || a.idx - b.idx);
    for (const { change, plaintext, idx } of order) {
      const cur = (
        await c.query<DocRow>(
          "SELECT collection, id, version, deleted, updated_at, key_id, iv, ciphertext, tag, seq FROM sync_docs WHERE user_id = $1 AND collection = $2 AND id = $3 FOR UPDATE",
          [userId, change.collection, change.id],
        )
      ).rows[0];
      const currentVersion = cur?.version ?? 0;
      if (change.baseVersion !== currentVersion) {
        results[idx] = { id: change.id, status: "conflict", server: cur ? rowToDoc(cipher, userId, cur) : null };
        continue;
      }
      const version = currentVersion + 1;
      const enc = plaintext ? cipher.encrypt(plaintext, DataCipher.aad(userId, change.collection, change.id, version)) : null;
      const params = [
        userId,
        change.collection,
        change.id,
        version,
        change.deleted,
        new Date(nowMs),
        enc?.keyId ?? null,
        enc?.iv ?? null,
        enc?.ciphertext ?? null,
        enc?.tag ?? null,
      ];
      if (cur) {
        await c.query(
          `UPDATE sync_docs SET version = $4, deleted = $5, updated_at = $6, key_id = $7, iv = $8, ciphertext = $9, tag = $10,
                  seq = nextval('sync_seq')
            WHERE user_id = $1 AND collection = $2 AND id = $3`,
          params,
        );
      } else {
        const ins = await c.query(
          `INSERT INTO sync_docs(user_id, collection, id, version, deleted, updated_at, key_id, iv, ciphertext, tag)
           VALUES ($1, $2, $3, $4, $5, $6, $7, $8, $9, $10) ON CONFLICT DO NOTHING`,
          params,
        );
        if (ins.rowCount === 0) {
          // A concurrent push created the document first: never overwrite, report a conflict.
          const raced = (
            await c.query<DocRow>(
              "SELECT collection, id, version, deleted, updated_at, key_id, iv, ciphertext, tag, seq FROM sync_docs WHERE user_id = $1 AND collection = $2 AND id = $3 FOR UPDATE",
              [userId, change.collection, change.id],
            )
          ).rows[0];
          results[idx] = { id: change.id, status: "conflict", server: raced ? rowToDoc(cipher, userId, raced) : null };
          continue;
        }
      }
      results[idx] = { id: change.id, status: "applied", version, updatedAt: nowMs };
    }
    return results;
  });
}

export function encodeCursor(seq: string | bigint | number): string {
  return Buffer.from(`v1:${seq.toString()}`, "utf8").toString("base64url");
}

export function decodeCursor(cursor: string | undefined): string {
  if (cursor === undefined || cursor === "") return "0";
  if (!/^[A-Za-z0-9_-]{1,64}$/.test(cursor)) throw new ApiError("bad_request", "invalid cursor");
  const m = /^v1:(\d{1,19})$/.exec(Buffer.from(cursor, "base64url").toString("utf8"));
  if (!m) throw new ApiError("bad_request", "invalid cursor");
  return m[1]!;
}

export async function pull(
  db: Queryable,
  cipher: DataCipher,
  userId: string,
  since: string | undefined,
  limit: number,
): Promise<{ changes: Doc[]; cursor: string; hasMore: boolean }> {
  const after = decodeCursor(since);
  const rows = (
    await db.query<DocRow>(
      `SELECT collection, id, version, deleted, updated_at, key_id, iv, ciphertext, tag, seq::text AS seq
         FROM sync_docs d WHERE d.user_id = $1 AND d.seq > $2::bigint ORDER BY d.seq ASC LIMIT $3`,
      [userId, after, limit + 1],
    )
  ).rows;
  const hasMore = rows.length > limit;
  const page = hasMore ? rows.slice(0, limit) : rows;
  const last = page[page.length - 1];
  return {
    changes: page.map((r) => rowToDoc(cipher, userId, r)),
    cursor: encodeCursor(last ? last.seq : after),
    hasMore,
  };
}

export async function exportDocs(db: Queryable, cipher: DataCipher, userId: string): Promise<Doc[]> {
  const rows = (
    await db.query<DocRow>(
      "SELECT collection, id, version, deleted, updated_at, key_id, iv, ciphertext, tag, seq::text AS seq FROM sync_docs d WHERE d.user_id = $1 ORDER BY d.seq",
      [userId],
    )
  ).rows;
  return rows.map((r) => rowToDoc(cipher, userId, r));
}
