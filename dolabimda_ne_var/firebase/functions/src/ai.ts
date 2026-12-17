import { FieldValue } from 'firebase-admin/firestore';
import { HttpsError, onCall } from 'firebase-functions/v2/https';
import { db } from './admin';
import { AI_API_KEY, AI_MODEL, AI_PROVIDER, AI_RATE_PER_MINUTE, ENFORCE_APP_CHECK } from './config';
import { logEvent, obj, optString, reqString, requireAuth } from './common';
import {
  buildUserMessage, extractJson, GarmentFacts, SYSTEM_PROMPT, toGarmentFacts, validateChatAnswer,
} from './lib/aiSchema';
import { breakerIsOpen, breakerRecord, BreakerState, rateLimitStep, WindowState } from './lib/rateLimit';
import { consumeQuota, refundQuota } from './quotaStore';

export interface AiProvider {
  readonly name: string;
  complete(system: string, user: string, signal: AbortSignal): Promise<string>;
}

/** Anthropic Messages API adapter (key only from Secret Manager). */
export class AnthropicProvider implements AiProvider {
  readonly name = 'anthropic';
  constructor(private apiKey: string, private model: string) {}

  async complete(system: string, user: string, signal: AbortSignal): Promise<string> {
    const res = await fetch('https://api.anthropic.com/v1/messages', {
      method: 'POST',
      signal,
      headers: {
        'content-type': 'application/json',
        'x-api-key': this.apiKey,
        'anthropic-version': '2023-06-01',
      },
      body: JSON.stringify({
        model: this.model,
        max_tokens: 1500,
        system,
        messages: [{ role: 'user', content: user }],
      }),
    });
    if (!res.ok) throw new Error(`provider_http_${res.status}`);
    const body = (await res.json()) as { content?: Array<{ type: string; text?: string }> };
    const text = (body.content ?? []).filter((c) => c.type === 'text').map((c) => c.text ?? '').join('');
    if (!text) throw new Error('provider_empty');
    return text;
  }
}

/** Returns the configured provider or null (→ ai_not_configured). */
export function configuredAiProvider(): AiProvider | null {
  const kind = AI_PROVIDER.value();
  const model = AI_MODEL.value();
  let key = '';
  try { key = AI_API_KEY.value(); } catch { key = ''; }
  if (kind === 'anthropic' && model && key) return new AnthropicProvider(key, model);
  return null;
}

const MAX_TEXT = 500;
const MAX_GARMENTS = 300;
const TIMEOUT_MS = 30_000;

async function checkRate(uid: string): Promise<void> {
  const ref = db().doc(`users/${uid}/usage/rate_chat`);
  const allowed = await db().runTransaction(async (tx) => {
    const snap = await tx.get(ref);
    const r = rateLimitStep(snap.data() as WindowState | undefined, Date.now(), AI_RATE_PER_MINUTE.value());
    tx.set(ref, r.next);
    return r.allowed;
  });
  if (!allowed) throw new HttpsError('resource-exhausted', 'rate_limited');
}

const breakerRef = () => db().doc('system/aiBreaker');

async function recordProvider(success: boolean): Promise<void> {
  await db().runTransaction(async (tx) => {
    const snap = await tx.get(breakerRef());
    tx.set(breakerRef(), breakerRecord(snap.data() as BreakerState | undefined, success, Date.now()));
  });
}

async function loadGarments(uid: string): Promise<GarmentFacts[]> {
  const snap = await db().collection(`users/${uid}/garments`)
    .where('deletedAt', '==', null).limit(MAX_GARMENTS).get();
  return snap.docs
    .filter((d) => d.get('ownerId') === uid && d.get('archived') !== true)
    .map((d) => toGarmentFacts(d.id, d.data()))
    .filter((g): g is GarmentFacts => g !== null);
}

export const styleChat = onCall(
  { enforceAppCheck: ENFORCE_APP_CHECK, secrets: [AI_API_KEY], timeoutSeconds: 90 },
  async (req) => {
    const uid = requireAuth(req);
    const data = obj(req.data);
    const text = reqString(data, 'text', MAX_TEXT);
    const locale = optString(data, 'locale', 8) ?? 'en';
    const weather = data.weather && typeof data.weather === 'object' ? data.weather : undefined;

    const user = await db().doc(`users/${uid}`).get();
    if (user.get('consents.ai') !== true) throw new HttpsError('failed-precondition', 'ai_consent_required');

    const provider = configuredAiProvider();
    if (!provider) throw new HttpsError('unavailable', 'ai_not_configured');
    if (breakerIsOpen((await breakerRef().get()).data() as BreakerState | undefined, Date.now())) {
      throw new HttpsError('unavailable', 'ai_temporarily_unavailable', { fallback: 'local' });
    }
    await checkRate(uid);
    const garments = await loadGarments(uid);
    const owned = new Set(garments.map((g) => g.id));
    const ticket = await consumeQuota(uid, 'chat');

    const userMsg = buildUserMessage(text, locale, garments, weather);
    let lastError = 'invalid_output';
    for (let attempt = 0; attempt < 2; attempt++) {
      const ctrl = new AbortController();
      const timer = setTimeout(() => ctrl.abort(), TIMEOUT_MS);
      try {
        const out = await provider.complete(SYSTEM_PROMPT, userMsg, ctrl.signal);
        await recordProvider(true);
        let parsed: unknown;
        try { parsed = extractJson(out); } catch { lastError = 'invalid_json'; continue; }
        const v = validateChatAnswer(parsed, owned);
        if (!v.ok) { lastError = v.error; continue; }
        await db().collection(`users/${uid}/aiUsageLog`).add({
          feature: 'chat', provider: provider.name, droppedIds: v.droppedIds,
          at: FieldValue.serverTimestamp(),
        });
        logEvent('ai.chat_ok', { uid, attempt, droppedIds: v.droppedIds });
        return {
          status: 'ok', answer: v.value,
          quota: { remainingDay: ticket.remainingDay, remainingMonth: ticket.remainingMonth,
            dayReset: ticket.dayReset, monthReset: ticket.monthReset, tier: ticket.tier },
        };
      } catch (e) {
        await recordProvider(false);
        lastError = e instanceof Error && e.name === 'AbortError' ? 'timeout' : 'provider_error';
        break;
      } finally {
        clearTimeout(timer);
      }
    }
    // Failed or invalid answers never cost quota; the app uses its local engine.
    await refundQuota(ticket);
    logEvent('ai.chat_fallback', { uid, reason: lastError });
    return { status: 'local_fallback', reason: lastError };
  },
);
