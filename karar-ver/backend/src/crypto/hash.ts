import { createHmac, randomBytes, timingSafeEqual } from "node:crypto";

/**
 * Keyed one-way hashing (HMAC-SHA-256 with a server-side pepper) with domain separation,
 * so a hash of one kind of value can never be confused with another.
 */
export type HashDomain = "google-sub" | "refresh-token" | "purchase-token" | "ip";

export function pepperedHash(pepper: string, domain: HashDomain, value: string): string {
  return createHmac("sha256", pepper).update(`${domain}\u0000${value}`).digest("hex");
}

export function randomToken(bytes = 32): string {
  return randomBytes(bytes).toString("base64url");
}

export function constantTimeEquals(a: string, b: string): boolean {
  const ab = Buffer.from(a, "utf8");
  const bb = Buffer.from(b, "utf8");
  if (ab.length !== bb.length) {
    // Still do a comparison to keep timing roughly constant.
    timingSafeEqual(ab, ab);
    return false;
  }
  return timingSafeEqual(ab, bb);
}
