import { FieldValue } from 'firebase-admin/firestore';
import { HttpsError, onCall } from 'firebase-functions/v2/https';
import { onSchedule } from 'firebase-functions/v2/scheduler';
import { db } from './admin';
import {
  AI_API_KEY, AI_MODEL, AI_PROVIDER, ENFORCE_APP_CHECK, PLAY_PACKAGE_NAME, PREMIUM_PRODUCT_IDS,
  TRYON_PROVIDER, WEATHER_PROVIDER, csv,
} from './config';
import { logEvent, requireAuth } from './common';
import { Capabilities, computeCapabilities } from './lib/capabilities';
import { TRYON_ADAPTERS } from './tryon';

export const AI_PROVIDERS = ['anthropic'];
export const WEATHER_ADAPTERS = ['open-meteo'];

/** Evaluated inside the deployed runtime, from live params and the bound secret. */
export function liveCapabilities(): Capabilities {
  let key = '';
  try { key = AI_API_KEY.value(); } catch { key = ''; }
  return computeCapabilities({
    aiProvider: AI_PROVIDER.value(), aiModel: AI_MODEL.value(), aiKeyPresent: key.length > 0,
    supportedAiProviders: AI_PROVIDERS,
    playPackage: PLAY_PACKAGE_NAME.value(), premiumProductIds: csv(PREMIUM_PRODUCT_IDS.value()),
    tryOnProvider: TRYON_PROVIDER.value(), tryOnAdapters: TRYON_ADAPTERS(),
    weatherProvider: WEATHER_PROVIDER.value(), weatherAdapters: WEATHER_ADAPTERS,
    functionsDeployed: true,
  });
}

export async function writeCapabilities(c: Capabilities): Promise<void> {
  await db().doc('config/capabilities').set({ ...c, updatedAt: FieldValue.serverTimestamp() });
  logEvent('capabilities.written', { ...c });
}

/** Admin-only (custom claim `admin: true`). */
export const refreshCapabilities = onCall(
  { enforceAppCheck: ENFORCE_APP_CHECK, secrets: [AI_API_KEY] },
  async (req) => {
    requireAuth(req);
    if (req.auth?.token.admin !== true) throw new HttpsError('permission-denied', 'admin_only');
    const c = liveCapabilities();
    await writeCapabilities(c);
    return c;
  },
);

/** Keeps the document honest after config/secret changes (daily). */
export const refreshCapabilitiesDaily = onSchedule(
  { schedule: 'every 24 hours', secrets: [AI_API_KEY] },
  async () => { await writeCapabilities(liveCapabilities()); },
);
