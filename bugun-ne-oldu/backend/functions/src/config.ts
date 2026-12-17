/** Sabitler. Proje kimliği, anahtar veya fiyat burada YOKTUR. */
export const REGION = "europe-west1";

export const GB = 1024 * 1024 * 1024;
export const FREE_QUOTA_BYTES = 1 * GB;
export const PREMIUM_QUOTA_BYTES = 50 * GB;

/** Premium kullanıcı için aylık AI istek hakkı. */
export const AI_MONTHLY_LIMIT = 60;
/** Tek istekte gönderilebilecek kayıt ve karakter sınırı (maliyet ve gizlilik). */
export const AI_MAX_ENTRIES = 200;
export const AI_MAX_CHARS = 120_000;
export const AI_MAX_QUERY_CHARS = 500;
/** Sunucu tarafında Claude çağrısı için süre sınırı (ms). */
export const AI_TIMEOUT_MS = 60_000;
export const AI_MODEL = "claude-opus-5-5";
/** Uygulamadaki onay metninin sürümü; değişirse kullanıcı yeniden onay vermelidir. */
export const AI_CONSENT_VERSION = 1;

/** Play Console'da tanımlanması gereken abonelik ürünü. */
export const PREMIUM_PRODUCT_ID = "premium";
export const ANDROID_PACKAGE = "com.magiclumos.bugunneoldu";
