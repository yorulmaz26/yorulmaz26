import type pg from "pg";
import { z } from "zod";
import type { Config } from "../config.js";
import { pepperedHash } from "../crypto/hash.js";
import { withTx, type Queryable } from "../db/pool.js";
import { ApiError } from "../errors.js";
import { writeSecurityEvent } from "../lib/securityEvents.js";
import { computeEntitlement, parsePlaySubscription, type Entitlement, type ParsedPlaySubscription } from "./entitlement.js";
import { PlayApiError, type PlayApi } from "./types.js";

const ACKABLE = new Set(["active", "grace", "canceled", "on_hold", "paused"]);

async function upsertPurchase(
  c: Queryable,
  args: { tokenHash: string; userId: string | null; parsed: ParsedPlaySubscription; productId: string; linkedHash: string | null; nowMs: number },
) {
  const { parsed } = args;
  await c.query(
    `INSERT INTO purchases(purchase_token_hash, user_id, product_id, state, expires_at, auto_renewing, linked_purchase_token_hash,
                           test_purchase, created_at, updated_at)
     VALUES ($1, $2, $3, $4, $5, $6, $7, $8, $9, $9)
     ON CONFLICT (purchase_token_hash) DO UPDATE SET
       user_id = COALESCE(purchases.user_id, EXCLUDED.user_id),
       product_id = EXCLUDED.product_id,
       state = EXCLUDED.state,
       expires_at = EXCLUDED.expires_at,
       auto_renewing = EXCLUDED.auto_renewing,
       linked_purchase_token_hash = COALESCE(EXCLUDED.linked_purchase_token_hash, purchases.linked_purchase_token_hash),
       test_purchase = EXCLUDED.test_purchase,
       acknowledged = purchases.acknowledged OR NOT $10,
       updated_at = EXCLUDED.updated_at`,
    [
      args.tokenHash,
      args.userId,
      args.productId,
      parsed.state,
      parsed.expiresAt === null ? null : new Date(parsed.expiresAt),
      parsed.autoRenewing,
      args.linkedHash,
      parsed.testPurchase,
      new Date(args.nowMs),
      parsed.needsAcknowledge,
    ],
  );
  if (!parsed.needsAcknowledge) {
    await c.query("UPDATE purchases SET acknowledged = true WHERE purchase_token_hash = $1", [args.tokenHash]);
  }
  if (args.linkedHash) {
    // Upgrade/downgrade/resubscribe: the old token no longer grants anything.
    await c.query("UPDATE purchases SET superseded = true, updated_at = $2 WHERE purchase_token_hash = $1", [
      args.linkedHash,
      new Date(args.nowMs),
    ]);
  }
}

async function acknowledgeIfNeeded(
  pool: pg.Pool,
  play: PlayApi,
  parsed: ParsedPlaySubscription,
  productId: string,
  token: string,
  tokenHash: string,
) {
  if (!parsed.needsAcknowledge || !ACKABLE.has(parsed.state)) return;
  await play.acknowledge(productId, token);
  await pool.query("UPDATE purchases SET acknowledged = true WHERE purchase_token_hash = $1", [tokenHash]);
}

export async function verifyPurchase(
  pool: pg.Pool,
  config: Config,
  play: PlayApi,
  userId: string,
  productId: string,
  token: string,
  nowMs: number,
  ipHash: string | null,
): Promise<Entitlement> {
  const tokenHash = pepperedHash(config.subPepper, "purchase-token", token);
  const conflict = async () => {
    await writeSecurityEvent(pool, { type: "purchase_token_conflict", userId, ipHash, at: nowMs });
    return new ApiError("conflict", "purchase is linked to another account");
  };
  const existing = (await pool.query<{ user_id: string | null }>("SELECT user_id FROM purchases WHERE purchase_token_hash = $1", [tokenHash]))
    .rows[0];
  if (existing?.user_id && existing.user_id !== userId) throw await conflict();

  let sub;
  try {
    sub = await play.getSubscriptionV2(token);
  } catch (err) {
    if (err instanceof PlayApiError) throw new ApiError("upstream_unavailable", "billing provider unavailable");
    throw err;
  }
  if (!sub) throw new ApiError("bad_request", "invalid purchase token");
  if (!(sub.lineItems ?? []).some((i) => i.productId === productId)) throw new ApiError("bad_request", "product mismatch");
  const parsed = parsePlaySubscription(sub, productId);
  const linkedHash = parsed.linkedPurchaseToken ? pepperedHash(config.subPepper, "purchase-token", parsed.linkedPurchaseToken) : null;

  const conflicted = await withTx(pool, async (c) => {
    const row = (await c.query<{ user_id: string | null }>("SELECT user_id FROM purchases WHERE purchase_token_hash = $1 FOR UPDATE", [tokenHash]))
      .rows[0];
    if (row?.user_id && row.user_id !== userId) return true;
    await upsertPurchase(c, { tokenHash, userId, parsed, productId, linkedHash, nowMs });
    await c.query("UPDATE purchases SET user_id = $2 WHERE purchase_token_hash = $1 AND user_id IS NULL", [tokenHash, userId]);
    return false;
  });
  if (conflicted) throw await conflict();

  try {
    await acknowledgeIfNeeded(pool, play, parsed, productId, token, tokenHash);
  } catch (err) {
    // The client still holds the token and will retry verify; without acknowledgement
    // Google refunds the purchase after 3 days, so this must surface as retryable.
    if (err instanceof PlayApiError) throw new ApiError("upstream_unavailable", "billing provider unavailable");
    throw err;
  }
  return computeEntitlement(pool, userId, nowMs);
}

// ---- RTDN -----------------------------------------------------------------

export const PubSubPushSchema = z.object({
  message: z.object({
    data: z.string().max(64 * 1024),
    messageId: z.string().optional(),
    message_id: z.string().optional(),
    publishTime: z.string().optional(),
  }),
  subscription: z.string().optional(),
});

const DeveloperNotificationSchema = z.object({
  version: z.string().optional(),
  packageName: z.string(),
  eventTimeMillis: z.union([z.string(), z.number()]).optional(),
  subscriptionNotification: z
    .object({ version: z.string().optional(), notificationType: z.number().int(), purchaseToken: z.string().min(1).max(4096), subscriptionId: z.string().optional() })
    .optional(),
  voidedPurchaseNotification: z
    .object({ purchaseToken: z.string().min(1).max(4096), orderId: z.string().optional(), productType: z.number().int().optional() })
    .optional(),
  testNotification: z.object({ version: z.string().optional() }).optional(),
  oneTimeProductNotification: z.unknown().optional(),
});

export type RtdnOutcome = "test" | "ignored" | "updated" | "invalid_token";

export function decodeRtdn(data: string) {
  let json: unknown;
  try {
    json = JSON.parse(Buffer.from(data, "base64").toString("utf8"));
  } catch {
    return null;
  }
  const res = DeveloperNotificationSchema.safeParse(json);
  return res.success ? res.data : null;
}

export async function processRtdn(
  pool: pg.Pool,
  config: Config,
  play: PlayApi,
  data: string,
  nowMs: number,
): Promise<RtdnOutcome> {
  const n = decodeRtdn(data);
  if (!n) return "ignored"; // malformed: acknowledge so Pub/Sub stops redelivering poison messages
  if (n.packageName !== config.playPackageName) return "ignored";
  if (n.testNotification) return "test";
  const token =
    n.subscriptionNotification?.purchaseToken ??
    (n.voidedPurchaseNotification && n.voidedPurchaseNotification.productType !== 2 ? n.voidedPurchaseNotification.purchaseToken : undefined);
  if (!token) return "ignored";

  const tokenHash = pepperedHash(config.subPepper, "purchase-token", token);
  const sub = await play.getSubscriptionV2(token); // PlayApiError propagates -> 500 -> Pub/Sub retry
  if (!sub) {
    await pool.query("UPDATE purchases SET state = 'expired', updated_at = $2 WHERE purchase_token_hash = $1", [tokenHash, new Date(nowMs)]);
    return "invalid_token";
  }
  const parsed = parsePlaySubscription(sub, n.subscriptionNotification?.subscriptionId);
  const productId = parsed.productId ?? n.subscriptionNotification?.subscriptionId ?? "unknown";
  const linkedHash = parsed.linkedPurchaseToken ? pepperedHash(config.subPepper, "purchase-token", parsed.linkedPurchaseToken) : null;

  const linkedUser = await withTx(pool, async (c) => {
    await upsertPurchase(c, { tokenHash, userId: null, parsed, productId, linkedHash, nowMs });
    if (linkedHash) {
      // A replacement purchase inherits the account of the purchase it replaces.
      await c.query(
        `UPDATE purchases p SET user_id = old.user_id FROM purchases old
          WHERE p.purchase_token_hash = $1 AND p.user_id IS NULL AND old.purchase_token_hash = $2 AND old.user_id IS NOT NULL`,
        [tokenHash, linkedHash],
      );
    }
    return (await c.query<{ user_id: string | null }>("SELECT user_id FROM purchases WHERE purchase_token_hash = $1", [tokenHash])).rows[0]
      ?.user_id;
  });

  // Only acknowledge purchases that are linked to an account (entitlement granted);
  // unlinked purchases are acknowledged by the client's verify call.
  if (linkedUser) await acknowledgeIfNeeded(pool, play, parsed, productId, token, tokenHash);
  return "updated";
}
