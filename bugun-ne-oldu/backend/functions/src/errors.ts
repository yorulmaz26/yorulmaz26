/** İş kuralı hatası; index.ts bunu callable HttpsError'a çevirir (çekirdek mantık Functions'tan bağımsız test edilir). */
export type AppErrorCode =
  | "invalid-argument" | "failed-precondition" | "permission-denied" | "resource-exhausted"
  | "deadline-exceeded" | "unavailable" | "unauthenticated" | "internal";

export class AppError extends Error {
  constructor(readonly code: AppErrorCode, message: string) { super(message); }
}
