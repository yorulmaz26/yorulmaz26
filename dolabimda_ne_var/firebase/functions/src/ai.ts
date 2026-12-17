import { FieldValue, Timestamp } from 'firebase-admin/firestore';
import { HttpsError, onCall } from 'firebase-functions/v2/https';
import { db } from './admin';
import {
  AI_API_KEY, AI_CACHE_TTL_HOURS, AI_COST_CENTS_CHAT, AI_MAX_FACT_CHARS, AI_MAX_OUTPUT_TOKENS, AI_MODEL,
  AI_PROVIDER, AI_RATE_PER_MINUTE, ENFORCE_APP_CHECK,
} from './config';
import { logEvent, obj, optString, reqString, requireAuth } from './common';
import {
  buildUserMessage, extractJson, GarmentFacts, SYSTEM_PROMPT, toGarmentFacts, validateChatAnswer,
} from './lib/aiSchema';
import { breakerIsOpen, breakerRecord, BreakerState, rateLimitStep, WindowState } from './lib/rateLimit';
import { chatCacheKey, decideRequest, factsFingerprint, isFresh, REQUEST_ID_RE, RequestMarker } from './lib/aiCache';
import { capFacts, sanitizeWeather } from './lib/sanitize';
import { BudgetHold, releaseAiBudget, reserveAiBudget } from './budgetStore';
import { consumeInTx, quotaContext, quotaError, QuotaTicket, refundQuota } from './quotaStore';

export interface AiProvider {
  readonly name: string;
  readonly model: string;
  complete(system: string, user: string, signal: AbortSignal): Promise<string>;
}

/** Anthropic Messages API adapter (key only from Secret Manager). */
export class AnthropicProvider implements AiProvider {
  readonly name = 'anthropic';
  constructor(private apiKey: string, readonly model: string, private maxTokens = 900) {}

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
        max_tokens: this.maxTokens,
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
  if (kind === 'anthropic' && model && key) {
    const maxTokens = Math.min(Math.max(AI_MAX_OUTPUT_TOKENS.value(), 256), 2048);
    return new AnthropicProvider(key, model, maxTokens);
  }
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

function quotaInfo(t: QuotaTicket) {
  return { remainingDay: t.remainingDay, remainingMonth: t.remainingMonth,
    dayReset: t.dayReset, monthReset: t.monthReset, tier: t.tier };
}

export const styleChat = onCall(
  { enforceAppCheck: ENFORCE_APP_CHECK, secrets: [AI_API_KEY], timeoutSeconds: 90 },
  async (req) => {
    const uid = requireAuth(req);
    const data = obj(req.data);
    const text = reqString(data, 'text', MAX_TEXT);
    const locale = optString(data, 'locale', 8) ?? 'en';
    const requestId = data.requestId === undefined ? undefined : reqString(data, 'requestId', 64, REQUEST_ID_RE);
    // Only whitelisted numeric weather fields reach the model.
    const weather = sanitizeWeather(data.weather);

    const user = await db().doc(`users/${uid}`).get();
    if (user.get('consents.ai') !== true) throw new HttpsError('failed-precondition', 'ai_consent_required');

    const provider = configuredAiProvider();
    if (!provider) throw new HttpsError('unavailable', 'ai_not_configured');
    if (breakerIsOpen((await breakerRef().get()).data() as BreakerState | undefined, Date.now())) {
      throw new HttpsError('unavailable', 'ai_temporarily_unavailable', { fallback: 'local' });
    }
    await checkRate(uid);
    const all = await loadGarments(uid);
    const garments = capFacts(all, Math.max(2000, AI_MAX_FACT_CHARS.value()));
    const owned = new Set(garments.map((g) => g.id));

    // 1) Identical request within TTL → stored answer, no provider call, no quota.
    const ttlH = AI_CACHE_TTL_HOURS.value();
    const key = chatCacheKey({ feature: 'chat', text, locale, weather, model: provider.model,
      factsFingerprint: factsFingerprint(garments) });
    const cacheRef = db().doc(`users/${uid}/aiCache/${key}`);
    if (ttlH > 0) {
      const hit = await cacheRef.get();
      const exp = (hit.get('expiresAt') as Timestamp | undefined)?.toMillis();
      if (hit.exists && isFresh(exp, Date.now())) {
        const v = validateChatAnswer(hit.get('answer'), owned);
        if (v.ok) {
          logEvent('ai.chat_cache_hit', { uid });
          return { status: 'ok', answer: v.value, cached: true };
        }
      }
    }

    // 2) Global budget, then quota + idempotency marker in one transaction.
    const budget: BudgetHold = await reserveAiBudget(AI_COST_CENTS_CHAT.value());
    const markerRef = requestId ? db().doc(`users/${uid}/aiRequests/${requestId}`) : null;
    let ticket: QuotaTicket;
    try {
      const ctx = await quotaContext(uid);
      const r = await db().runTransaction(async (tx) => {
        const marker = markerRef ? (await tx.get(markerRef)).data() as RequestMarker : undefined;
        const decision = decideRequest(marker, Date.now());
        if (decision === 'replay') return { decision: 'replay', marker } as const;
        if (decision === 'in_progress') return { decision: 'in_progress' } as const;
        const c = await consumeInTx(tx, uid, 'chat', ctx);
        if (!c.result.allowed) return { decision: 'denied', c } as const;
        c.write();
        if (markerRef) {
          tx.set(markerRef, { status: 'processing', startedAt: Date.now(),
            expiresAt: Timestamp.fromMillis(Date.now() + 86_400_000) });
        }
        return { decision: 'run', c } as const;
      });
      if (r.decision === 'replay') {
        await releaseAiBudget(budget);
        return (r.marker as { response: unknown }).response;
      }
      if (r.decision === 'in_progress') throw new HttpsError('aborted', 'request_in_progress');
      if (r.decision === 'denied') throw quotaError(r.c.ticket, r.c.result.reason!);
      ticket = r.c.ticket;
    } catch (e) {
      await releaseAiBudget(budget);
      throw e;
    }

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
        const response = { status: 'ok', answer: v.value, quota: quotaInfo(ticket) };
        const batch = db().batch();
        batch.create(db().collection(`users/${uid}/aiUsageLog`).doc(), {
          feature: 'chat', provider: provider.name, model: provider.model, droppedIds: v.droppedIds,
          costCentsEstimate: budget.costCents, at: FieldValue.serverTimestamp(),
        });
        if (ttlH > 0) {
          batch.set(cacheRef, { answer: v.value, createdAt: FieldValue.serverTimestamp(),
            expiresAt: Timestamp.fromMillis(Date.now() + ttlH * 3_600_000) });
        }
        if (markerRef) batch.set(markerRef, { status: 'done', response }, { merge: true });
        await batch.commit();
        logEvent('ai.chat_ok', { uid, attempt, droppedIds: v.droppedIds });
        return response;
      } catch (e) {
        await recordProvider(false);
        lastError = e instanceof Error && e.name === 'AbortError' ? 'timeout' : 'provider_error';
        break;
      } finally {
        clearTimeout(timer);
      }
    }
    // Failed or invalid answers never cost quota or budget; the app uses its local engine.
    await refundQuota(ticket);
    await releaseAiBudget(budget);
    if (markerRef) await markerRef.set({ status: 'failed' }, { merge: true });
    logEvent('ai.chat_fallback', { uid, reason: lastError });
    return { status: 'local_fallback', reason: lastError };
  },
);
