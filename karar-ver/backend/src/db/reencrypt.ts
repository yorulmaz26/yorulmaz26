import { fileURLToPath } from "node:url";
import { resolve } from "node:path";
import type pg from "pg";
import { loadConfig } from "../config.js";
import { DataCipher } from "../crypto/dataCipher.js";
import { createPool } from "./pool.js";

/**
 * Re-encrypts sync payloads that are not under the active data key (key rotation step 2).
 * Version and seq are unchanged (the plaintext is identical), so clients see no change.
 */
export async function reencryptAll(pool: pg.Pool, cipher: DataCipher, batch = 200): Promise<number> {
  let total = 0;
  for (;;) {
    const client = await pool.connect();
    let n = 0;
    try {
      await client.query("BEGIN");
      const rows = (
        await client.query<{ user_id: string; collection: string; id: string; version: number; key_id: string; iv: Buffer; ciphertext: Buffer; tag: Buffer }>(
          `SELECT user_id, collection, id, version, key_id, iv, ciphertext, tag FROM sync_docs
            WHERE NOT deleted AND key_id <> $1 LIMIT $2 FOR UPDATE SKIP LOCKED`,
          [cipher.activeKey, batch],
        )
      ).rows;
      for (const r of rows) {
        const aad = DataCipher.aad(r.user_id, r.collection, r.id, r.version);
        const enc = cipher.encrypt(cipher.decrypt({ keyId: r.key_id, iv: r.iv, ciphertext: r.ciphertext, tag: r.tag }, aad), aad);
        await client.query(
          "UPDATE sync_docs SET key_id = $4, iv = $5, ciphertext = $6, tag = $7 WHERE user_id = $1 AND collection = $2 AND id = $3",
          [r.user_id, r.collection, r.id, enc.keyId, enc.iv, enc.ciphertext, enc.tag],
        );
      }
      await client.query("COMMIT");
      n = rows.length;
    } catch (err) {
      await client.query("ROLLBACK").catch(() => undefined);
      throw err;
    } finally {
      client.release();
    }
    total += n;
    if (n < batch) return total;
  }
}

const isMain = process.argv[1] !== undefined && resolve(process.argv[1]) === fileURLToPath(import.meta.url);
if (isMain) {
  const config = loadConfig();
  const pool = createPool(config.databaseUrl, 2);
  reencryptAll(pool, new DataCipher(config.dataKeys, config.dataKeyActive))
    .then((n) => console.log(`re-encrypted ${n} documents with key ${config.dataKeyActive}`))
    .catch((err: unknown) => {
      console.error("re-encryption failed:", err instanceof Error ? err.message : String(err));
      process.exitCode = 1;
    })
    .finally(() => pool.end());
}
