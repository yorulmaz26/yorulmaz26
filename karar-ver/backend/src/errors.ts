import type { ZodType } from "zod";

export type ErrorCode =
  | "bad_request"
  | "unauthorized"
  | "token_expired"
  | "forbidden"
  | "consent_required"
  | "entitlement_required"
  | "not_found"
  | "conflict"
  | "payload_too_large"
  | "upgrade_required"
  | "rate_limited"
  | "upstream_unavailable"
  | "internal";

export const STATUS_BY_CODE: Record<ErrorCode, number> = {
  bad_request: 400,
  unauthorized: 401,
  token_expired: 401,
  forbidden: 403,
  consent_required: 403,
  entitlement_required: 403,
  not_found: 404,
  conflict: 409,
  payload_too_large: 413,
  upgrade_required: 426,
  rate_limited: 429,
  upstream_unavailable: 503,
  internal: 500,
};

/** An error that is safe to show to clients. Messages must never contain personal data. */
export class ApiError extends Error {
  readonly statusCode: number;
  constructor(
    readonly code: ErrorCode,
    message: string,
    readonly retryAfterSeconds?: number,
  ) {
    super(message);
    this.statusCode = STATUS_BY_CODE[code];
  }
}

export function errorBody(code: ErrorCode, message: string) {
  return { error: { code, message } };
}

/**
 * Validates input with zod. On failure only field paths are reported (never values),
 * so user content can never leak into responses or logs through validation messages.
 */
export function parseOrThrow<T>(schema: ZodType<T>, data: unknown): T {
  const res = schema.safeParse(data);
  if (res.success) return res.data;
  const paths = [...new Set(res.error.issues.map((i) => i.path.map(String).join(".") || "(body)"))].slice(0, 5);
  throw new ApiError("bad_request", `invalid request: ${paths.join(", ")}`);
}
