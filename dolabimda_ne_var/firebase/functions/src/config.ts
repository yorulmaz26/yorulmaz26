import { setGlobalOptions } from 'firebase-functions/v2';
import { defineBoolean, defineInt, defineSecret, defineString } from 'firebase-functions/params';

export const REGION = 'europe-west1';
setGlobalOptions({ region: REGION, maxInstances: 10 });

/** App Check enforcement for callables (turn off only in local emulator runs). */
export const ENFORCE_APP_CHECK = defineBoolean('ENFORCE_APP_CHECK', { default: true });

// Billing (Google Play). Empty package name → billing_not_configured.
export const PLAY_PACKAGE_NAME = defineString('PLAY_PACKAGE_NAME', { default: '' });
export const PREMIUM_PRODUCT_IDS = defineString('PREMIUM_PRODUCT_IDS', {
  default: '', description: 'Comma separated Play subscription product ids that grant premium',
});

// AI chat. Empty provider/model or missing secret → ai_not_configured.
export const AI_PROVIDER = defineString('AI_PROVIDER', { default: '', description: '"anthropic" or empty' });
export const AI_MODEL = defineString('AI_MODEL', { default: '' });
export const AI_API_KEY = defineSecret('AI_API_KEY');
export const AI_RATE_PER_MINUTE = defineInt('AI_RATE_PER_MINUTE', { default: 6 });

// Virtual try-on. No adapter is bundled; empty → tryon_not_configured.
export const TRYON_PROVIDER = defineString('TRYON_PROVIDER', { default: '' });
export const TRYON_RETENTION_DAYS = defineInt('TRYON_RETENTION_DAYS', { default: 7 });
export const TRYON_TIMEOUT_MINUTES = defineInt('TRYON_TIMEOUT_MINUTES', { default: 10 });

// Weather. Empty by default → weather_not_configured. Set "open-meteo" only
// with a commercial licence (free tier is non-commercial) — see docs/v2-backend.md.
export const WEATHER_PROVIDER = defineString('WEATHER_PROVIDER', { default: '' });

export function csv(v: string): string[] {
  return v.split(',').map((s) => s.trim()).filter(Boolean);
}

// ── V3 cost controls ──
/** Output-token cap per chat call (keep small; answers are short JSON). */
export const AI_MAX_OUTPUT_TOKENS = defineInt('AI_MAX_OUTPUT_TOKENS', { default: 900 });
/** Max serialized wardrobe facts sent per call (characters ≈ input tokens × 4). */
export const AI_MAX_FACT_CHARS = defineInt('AI_MAX_FACT_CHARS', { default: 16000 });
/** Identical-request cache lifetime (hours); 0 disables the cache. */
export const AI_CACHE_TTL_HOURS = defineInt('AI_CACHE_TTL_HOURS', { default: 6 });
/**
 * Global daily AI spending cap in US cents (all users). 0 disables paid AI calls.
 * The per-call costs below are publisher ESTIMATES from the provider's price
 * list; update them when the model or price changes.
 */
export const AI_DAILY_BUDGET_CENTS = defineInt('AI_DAILY_BUDGET_CENTS', { default: 500 });
export const AI_COST_CENTS_CHAT = defineInt('AI_COST_CENTS_CHAT', { default: 1 });
export const AI_COST_CENTS_TRYON = defineInt('AI_COST_CENTS_TRYON', { default: 10 });
/** Try-on input upload limit (bytes); the app downsizes to ≤1536 px JPEG before upload. */
export const TRYON_MAX_INPUT_BYTES = defineInt('TRYON_MAX_INPUT_BYTES', { default: 4 * 1024 * 1024 });
