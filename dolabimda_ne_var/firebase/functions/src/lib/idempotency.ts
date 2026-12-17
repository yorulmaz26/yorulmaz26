/**
 * Idempotency decision for at-least-once deliveries (Pub/Sub RTDN, retries).
 * The store layer calls this inside a transaction with the existing marker.
 */
export type Marker = { status: 'processing' | 'done'; startedAt: number } | undefined;

export const STALE_PROCESSING_MS = 10 * 60 * 1000;

export function shouldProcess(marker: Marker, nowMs: number): boolean {
  if (!marker) return true;
  if (marker.status === 'done') return false;
  // A crashed earlier attempt may retry once its claim is stale.
  return nowMs - marker.startedAt > STALE_PROCESSING_MS;
}
