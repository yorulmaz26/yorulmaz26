import { createHash } from "crypto";
import { AppError } from "./errors";
import { PREMIUM_PRODUCT_ID } from "./config";
import { computeEntitlement, Entitlement, revokedEntitlement } from "./entitlement";
import { PlayApi, PlayApiError } from "./play";
import { hashId, safeLog } from "./safeLog";
import { ServerStore } from "./stores";

export const tokenHash = (token: string) => createHash("sha256").update(token).digest("hex");
/** Uygulama satın alma akışında obfuscatedAccountId olarak bunu gönderir (uid'in kendisi değil). */
export const obfuscatedAccountId = (uid: string) => createHash("sha256").update(`bno:${uid}`).digest("hex").slice(0, 64);

export interface VerifyInput { productId: string; purchaseToken: string }

export function parseVerifyInput(data: unknown): VerifyInput {
  const d = (data ?? {}) as Record<string, unknown>;
  if (d.productId !== PREMIUM_PRODUCT_ID) throw new AppError("invalid-argument", "unknown_product");
  if (typeof d.purchaseToken !== "string" || d.purchaseToken.length < 10 || d.purchaseToken.length > 4096) {
    throw new AppError("invalid-argument", "bad_token");
  }
  return { productId: d.productId, purchaseToken: d.purchaseToken };
}

/**
 * Satın almayı Play'den doğrular, token'ı hesaba bağlar, yetkiyi yazar ve gerekirse onaylar (acknowledge).
 * İstemcinin "premium oldum" demesine güvenilmez; tek doğruluk kaynağı Play yanıtıdır.
 */
export async function verifyPurchaseCore(
  store: ServerStore, play: PlayApi, uid: string, input: VerifyInput, now: number,
): Promise<Entitlement> {
  let sub;
  try {
    sub = await play.getSubscription(input.purchaseToken);
  } catch (e) {
    if (e instanceof PlayApiError && [400, 404, 410].includes(e.status)) {
      throw new AppError("invalid-argument", "token_not_found");
    }
    throw new AppError("unavailable", "play_unavailable");
  }

  const expectedAccount = obfuscatedAccountId(uid);
  const account = sub.externalAccountIdentifiers?.obfuscatedExternalAccountId;
  if (account && account !== expectedAccount) {
    safeLog.warn("purchase account mismatch", { fn: "verifyPurchase", uidHash: hashId(uid) });
    throw new AppError("permission-denied", "account_mismatch");
  }

  const hash = tokenHash(input.purchaseToken);
  const linked = sub.linkedPurchaseToken ? tokenHash(sub.linkedPurchaseToken) : null;
  const bound = await store.bindToken(hash, uid, input.productId, linked, now);
  if (!bound) throw new AppError("failed-precondition", "token_owned_by_other_account");

  const ent = computeEntitlement(sub, now);
  await store.writeEntitlement(uid, ent);

  if (ent.premium && sub.acknowledgementState === "ACKNOWLEDGEMENT_STATE_PENDING") {
    try {
      await play.acknowledge(input.productId, input.purchaseToken);
    } catch {
      // Onaylanmazsa Play 3 gün sonra iade eder; sonraki doğrulama/RTDN yeniden dener.
      safeLog.warn("acknowledge failed; will retry", { fn: "verifyPurchase", uidHash: hashId(uid) });
    }
  }
  safeLog.info("purchase verified", { fn: "verifyPurchase", uidHash: hashId(uid), state: ent.state });
  return ent;
}

/** Play gerçek zamanlı geliştirici bildirimi (Pub/Sub iletisi gövdesi, base64 çözülmüş JSON). */
export interface RtdnMessage {
  packageName?: string;
  subscriptionNotification?: { notificationType?: number; purchaseToken?: string; subscriptionId?: string };
  voidedPurchaseNotification?: { purchaseToken?: string; productType?: number };
  testNotification?: unknown;
}

export async function handleRtdnCore(store: ServerStore, play: PlayApi, msg: RtdnMessage, now: number): Promise<string> {
  if (msg.testNotification) return "test";
  const voided = msg.voidedPurchaseNotification?.purchaseToken;
  if (voided) {
    const uid = await store.uidForToken(tokenHash(voided));
    if (!uid) return "unknown_token";
    await store.writeEntitlement(uid, revokedEntitlement(now));
    safeLog.info("purchase voided", { fn: "playRtdn", uidHash: hashId(uid) });
    return "revoked";
  }
  const token = msg.subscriptionNotification?.purchaseToken;
  if (!token) return "ignored";
  const uid = await store.uidForToken(tokenHash(token));
  // Henüz verifyPurchase ile bağlanmamış token: istemci doğruladığında yetki yazılır.
  if (!uid) return "unknown_token";
  const sub = await play.getSubscription(token); // hata fırlatırsa Pub/Sub yeniden dener
  const ent = computeEntitlement(sub, now);
  await store.writeEntitlement(uid, ent);
  safeLog.info("entitlement refreshed", {
    fn: "playRtdn", uidHash: hashId(uid), state: ent.state,
    notificationType: msg.subscriptionNotification?.notificationType ?? 0,
  });
  return ent.state;
}
