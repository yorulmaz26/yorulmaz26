/**
 * Post-deploy: writes config/capabilities from the project's function params
 * (.env / .env.<projectId>) and Secret Manager, using Application Default
 * Credentials.  Usage: npm run capabilities -- <projectId>
 */
import { existsSync, readFileSync } from 'node:fs';
import { join } from 'node:path';
import { google } from 'googleapis';
import { initializeApp } from 'firebase-admin/app';
import { FieldValue, getFirestore } from 'firebase-admin/firestore';
import { computeCapabilities, parseDotenv } from '../lib/capabilities';

const AI_PROVIDERS = ['anthropic'];
const WEATHER_ADAPTERS = ['open-meteo'];
const TRYON_ADAPTERS: string[] = []; // keep in sync with src/tryon.ts adapters

async function secretHasVersion(projectId: string, name: string): Promise<boolean> {
  const auth = new google.auth.GoogleAuth({ scopes: ['https://www.googleapis.com/auth/cloud-platform'] });
  const sm = google.secretmanager({ version: 'v1', auth });
  try {
    const r = await sm.projects.secrets.versions.list({
      parent: `projects/${projectId}/secrets/${name}`, filter: 'state:ENABLED',
    });
    return (r.data.versions ?? []).length > 0;
  } catch {
    return false;
  }
}

async function functionsDeployed(projectId: string): Promise<boolean> {
  const auth = new google.auth.GoogleAuth({ scopes: ['https://www.googleapis.com/auth/cloud-platform'] });
  const cf = google.cloudfunctions({ version: 'v2', auth });
  try {
    const r = await cf.projects.locations.functions.get({
      name: `projects/${projectId}/locations/europe-west1/functions/refreshCapabilities`,
    });
    return r.data.state === 'ACTIVE';
  } catch {
    return false;
  }
}

async function main() {
  const projectId = process.argv[2] ?? process.env.GCLOUD_PROJECT;
  if (!projectId) throw new Error('usage: npm run capabilities -- <projectId>');
  const root = join(__dirname, '..', '..');
  const env: Record<string, string> = {};
  for (const f of ['.env', `.env.${projectId}`]) {
    const p = join(root, f);
    if (existsSync(p)) Object.assign(env, parseDotenv(readFileSync(p, 'utf8')));
  }
  const caps = computeCapabilities({
    aiProvider: env.AI_PROVIDER ?? '', aiModel: env.AI_MODEL ?? '',
    aiKeyPresent: await secretHasVersion(projectId, 'AI_API_KEY'), supportedAiProviders: AI_PROVIDERS,
    playPackage: env.PLAY_PACKAGE_NAME ?? '',
    premiumProductIds: (env.PREMIUM_PRODUCT_IDS ?? '').split(',').map((s) => s.trim()).filter(Boolean),
    tryOnProvider: env.TRYON_PROVIDER ?? '', tryOnAdapters: TRYON_ADAPTERS,
    weatherProvider: env.WEATHER_PROVIDER ?? '', weatherAdapters: WEATHER_ADAPTERS,
    functionsDeployed: await functionsDeployed(projectId),
  });
  initializeApp({ projectId });
  await getFirestore().doc('config/capabilities').set({ ...caps, updatedAt: FieldValue.serverTimestamp() });
  console.log(JSON.stringify(caps));
}

main().catch((e) => { console.error(e instanceof Error ? e.message : e); process.exit(1); });
