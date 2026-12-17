import { AppError } from "./errors";

/** Hesap silme için son girişten bu yana izin verilen süre (saniye). */
export const RECENT_LOGIN_SECONDS = 5 * 60;

export function requireRecentLogin(authTime: number | undefined, nowSeconds: number) {
  if (!authTime || nowSeconds - authTime > RECENT_LOGIN_SECONDS) {
    throw new AppError("failed-precondition", "requires_recent_login");
  }
}
