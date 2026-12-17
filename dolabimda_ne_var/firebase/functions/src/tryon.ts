import { FieldValue, Timestamp } from 'firebase-admin/firestore';
import { onDocumentCreated } from 'firebase-functions/v2/firestore';
import { HttpsError, onCall } from 'firebase-functions/v2/https';
import { onSchedule } from 'firebase-functions/v2/scheduler';
import { bucket, db } from './admin';
import {
  AI_COST_CENTS_TRYON, ENFORCE_APP_CHECK, TRYON_MAX_INPUT_BYTES, TRYON_PROVIDER, TRYON_RETENTION_DAYS,
  TRYON_TIMEOUT_MINUTES,
} from './config';
import { ID_RE, logEvent, obj, reqString, requireAuth } from './common';
import { refund, FeatureUsage, periodKeys } from './lib/quota';
import { consumeInTx, quotaContext, quotaError } from './quotaStore';
import { budgetAlert, releaseAiBudget, reserveInTx } from './budgetStore';
import { checkTryOnInput } from './lib/media';

/**
 * Try-on provider adapter. No adapter ships in this repository: a real,
 * contracted provider must be added here. Until then every entry point
 * answers `tryon_not_configured` and no job or quota is created.
 */
export interface TryOnProvider {
  readonly name: string;
  /** Returns a JPEG preview; must honour the abort signal. */
  render(personImage: Buffer, garmentImage: Buffer, signal: AbortSignal): Promise<Buffer>;
}

const adapters: Record<string, () => TryOnProvider> = {};

/** Names of bundled try-on adapters (empty: none ships yet). */
export const TRYON_ADAPTERS = (): string[] => Object.keys(adapters);

export function configuredTryOnProvider(): TryOnProvider | null {
  const make = adapters[TRYON_PROVIDER.value()];
  return make ? make() : null;
}

type JobStatus = 'queued' | 'running' | 'done' | 'failed' | 'cancelled';

/** Refunds the job's quota unit exactly once. */
async function refundJob(uid: string, jobId: string): Promise<void> {
  const jobRef = db().doc(`users/${uid}/tryOnJobs/${jobId}`);
  await db().runTransaction(async (tx) => {
    const job = await tx.get(jobRef);
    if (!job.exists || job.get('refunded') === true) return;
    const consumedAt = (job.get('consumedAt') as Timestamp).toDate();
    const usageRef = db().doc(`users/${uid}/usage/${periodKeys(consumedAt).month}`);
    const usage = await tx.get(usageRef);
    if (usage.exists) {
      const next = refund(usage.get('tryOn') as FeatureUsage | undefined, consumedAt, new Date());
      tx.set(usageRef, { tryOn: next }, { merge: true });
    }
    tx.update(jobRef, { refunded: true });
  });
  // Released outside the quota transaction (separate doc, idempotent via `refunded`).
  const job = await jobRef.get();
  if (job.get('budgetReleased') !== true && job.get('budgetDay')) {
    await releaseAiBudget({ day: job.get('budgetDay') as string, costCents: (job.get('costCents') as number) ?? 0 });
    await jobRef.update({ budgetReleased: true });
  }
}

export const createTryOnJob = onCall({ enforceAppCheck: ENFORCE_APP_CHECK }, async (req) => {
  const uid = requireAuth(req);
  const data = obj(req.data);
  if (data.profileKind === 'child') throw new HttpsError('permission-denied', 'tryon_disabled_for_children');
  const garmentId = reqString(data, 'garmentId', 64, ID_RE);
  const inputId = reqString(data, 'inputId', 64, ID_RE);

  if (!configuredTryOnProvider()) throw new HttpsError('unavailable', 'tryon_not_configured');
  const user = await db().doc(`users/${uid}`).get();
  if (user.get('consents.tryOn') !== true) throw new HttpsError('failed-precondition', 'tryon_consent_required');
  if (user.get('ageCategory') === 'child') throw new HttpsError('permission-denied', 'tryon_disabled_for_children');

  const garment = await db().doc(`users/${uid}/garments/${garmentId}`).get();
  if (!garment.exists || garment.get('ownerId') !== uid || garment.get('deletedAt') != null) {
    throw new HttpsError('not-found', 'garment_not_found');
  }
  const file = bucket().file(`users/${uid}/tryon/${inputId}/input.jpg`);
  const [inputExists] = await file.exists();
  if (!inputExists) throw new HttpsError('failed-precondition', 'input_photo_missing');
  const [meta] = await file.getMetadata();
  const check = checkTryOnInput({ contentType: meta.contentType, size: Number(meta.size) },
    TRYON_MAX_INPUT_BYTES.value());
  if (!check.ok) {
    await file.delete({ ignoreNotFound: true });
    throw new HttpsError('invalid-argument', check.reason);
  }

  // Job, quota unit and budget reservation are created atomically; a retried
  // call with the same inputId returns the existing job and is not charged again.
  const ctx = await quotaContext(uid);
  const jobRef = db().collection(`users/${uid}/tryOnJobs`).doc(inputId);
  const cost = AI_COST_CENTS_TRYON.value();
  const r = await db().runTransaction(async (tx) => {
    const existing = await tx.get(jobRef);
    if (existing.exists) return { kind: 'existing' as const };
    const q = await consumeInTx(tx, uid, 'tryOn', ctx);
    const b = await reserveInTx(tx, cost);
    if (!q.result.allowed) return { kind: 'quota' as const, q };
    if (!b.step.allowed) { b.write(); return { kind: 'budget' as const, b }; }
    q.write(); b.write();
    tx.create(jobRef, {
      ownerId: uid, garmentId, status: 'queued' as JobStatus,
      consumedAt: Timestamp.fromDate(q.ticket.consumedAt), refunded: false,
      budgetDay: b.day, costCents: cost, budgetReleased: false,
      createdAt: FieldValue.serverTimestamp(), updatedAt: FieldValue.serverTimestamp(),
    });
    return { kind: 'created' as const, q, b };
  });
  if (r.kind === 'existing') {
    return { jobId: jobRef.id, duplicate: true, retentionDays: TRYON_RETENTION_DAYS.value() };
  }
  if (r.kind === 'quota') throw quotaError(r.q.ticket, r.q.result.reason!);
  if (r.kind === 'budget') {
    budgetAlert(r.b.day, r.b.step.crossed, r.b.step.next.spentCents, r.b.cap);
    throw new HttpsError('unavailable', 'ai_budget_exhausted');
  }
  budgetAlert(r.b.day, r.b.step.crossed, r.b.step.next.spentCents, r.b.cap);
  const ticket = r.q.ticket;
  logEvent('tryon.queued', { uid, jobId: jobRef.id });
  return { jobId: jobRef.id, remainingMonth: ticket.remainingMonth, monthReset: ticket.monthReset,
    retentionDays: TRYON_RETENTION_DAYS.value() };
});

export const cancelTryOnJob = onCall({ enforceAppCheck: ENFORCE_APP_CHECK }, async (req) => {
  const uid = requireAuth(req);
  const jobId = reqString(obj(req.data), 'jobId', 64, ID_RE);
  const ref = db().doc(`users/${uid}/tryOnJobs/${jobId}`);
  const cancelled = await db().runTransaction(async (tx) => {
    const job = await tx.get(ref);
    if (!job.exists) throw new HttpsError('not-found', 'job_not_found');
    const st = job.get('status') as JobStatus;
    if (st !== 'queued' && st !== 'running') return false;
    tx.update(ref, { status: 'cancelled', updatedAt: FieldValue.serverTimestamp() });
    return true;
  });
  if (cancelled) await refundJob(uid, jobId);
  return { cancelled };
});

/** Deletes a finished job's input and result files immediately. */
export const deleteTryOnResult = onCall({ enforceAppCheck: ENFORCE_APP_CHECK }, async (req) => {
  const uid = requireAuth(req);
  const jobId = reqString(obj(req.data), 'jobId', 64, ID_RE);
  await bucket().deleteFiles({ prefix: `users/${uid}/tryon/${jobId}/` });
  await db().doc(`users/${uid}/tryOnJobs/${jobId}`).delete();
  return { deleted: true };
});

export const processTryOnJob = onDocumentCreated(
  { document: 'users/{uid}/tryOnJobs/{jobId}', timeoutSeconds: 540, memory: '1GiB' },
  async (event) => {
    const { uid, jobId } = event.params;
    const ref = db().doc(`users/${uid}/tryOnJobs/${jobId}`);
    const provider = configuredTryOnProvider();
    const started = await db().runTransaction(async (tx) => {
      const job = await tx.get(ref);
      if (!job.exists || job.get('status') !== 'queued') return null;
      tx.update(ref, { status: 'running', updatedAt: FieldValue.serverTimestamp() });
      return job.get('garmentId') as string;
    });
    if (!started) return;
    const fail = async (code: string) => {
      await ref.update({ status: 'failed', errorCode: code, updatedAt: FieldValue.serverTimestamp() });
      await refundJob(uid, jobId);
      logEvent('tryon.failed', { uid, jobId, code });
    };
    if (!provider) return fail('tryon_not_configured');

    const ctrl = new AbortController();
    const timer = setTimeout(() => ctrl.abort(), TRYON_TIMEOUT_MINUTES.value() * 60_000);
    try {
      const garment = await db().doc(`users/${uid}/garments/${started}`).get();
      const photoPath = garment.get('cloudPhotoPath') as string | undefined;
      if (!photoPath || !photoPath.startsWith(`users/${uid}/photos/`)) return fail('garment_photo_missing');
      const [person] = await bucket().file(`users/${uid}/tryon/${jobId}/input.jpg`).download();
      // Re-check the bytes themselves (metadata can lie): JPEG magic + size.
      const bytesCheck = checkTryOnInput({ contentType: 'image/jpeg', size: person.length, head: person.subarray(0, 4) },
        TRYON_MAX_INPUT_BYTES.value());
      if (!bytesCheck.ok) return fail(bytesCheck.reason);
      const [cloth] = await bucket().file(photoPath).download();
      const out = await provider.render(person, cloth, ctrl.signal);
      // Respect a cancel that arrived while rendering.
      if ((await ref.get()).get('status') !== 'running') return;
      await bucket().file(`users/${uid}/tryon/${jobId}/result.jpg`).save(out, { contentType: 'image/jpeg' });
      const expiresAt = new Date(Date.now() + TRYON_RETENTION_DAYS.value() * 86_400_000);
      await ref.update({ status: 'done', expiresAt: Timestamp.fromDate(expiresAt),
        updatedAt: FieldValue.serverTimestamp() });
      logEvent('tryon.done', { uid, jobId });
    } catch (e) {
      await fail(ctrl.signal.aborted ? 'timeout' : 'provider_error');
    } finally {
      clearTimeout(timer);
    }
  },
);

/** Times out stuck jobs (with refund) and deletes expired results. */
export const sweepTryOnJobs = onSchedule('every 15 minutes', async () => {
  const cutoff = Timestamp.fromMillis(Date.now() - TRYON_TIMEOUT_MINUTES.value() * 60_000 * 2);
  const stuck = await db().collectionGroup('tryOnJobs')
    .where('status', 'in', ['queued', 'running']).where('createdAt', '<', cutoff).limit(200).get();
  for (const d of stuck.docs) {
    const uid = d.get('ownerId') as string;
    await d.ref.update({ status: 'failed', errorCode: 'timeout', updatedAt: FieldValue.serverTimestamp() });
    await refundJob(uid, d.id);
  }
  const expired = await db().collectionGroup('tryOnJobs')
    .where('status', '==', 'done').where('expiresAt', '<', Timestamp.now()).limit(200).get();
  for (const d of expired.docs) {
    await bucket().deleteFiles({ prefix: `users/${d.get('ownerId')}/tryon/${d.id}/` });
    await d.ref.delete();
  }
  logEvent('tryon.sweep', { timedOut: stuck.size, expired: expired.size });
});
