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
