import { FieldValue, Transaction } from 'firebase-admin/firestore';
import { HttpsError } from 'firebase-functions/v2/https';
import { logger } from 'firebase-functions/v2';
import { db } from './admin';
import { AI_DAILY_BUDGET_CENTS } from './config';
import { BudgetState, releaseBudget, reserveBudget } from './lib/budget';
import { periodKeys } from './lib/quota';

export const budgetRef = (day: string) => db().doc(`system/aiBudget/days/${day}`);

export interface BudgetHold { day: string; costCents: number }

function alert(day: string, crossed: number[], spentCents: number, capCents: number): void {
  // One structured WARNING per threshold and day → log-based metric / alert policy.
  for (const t of crossed) {
    logger.warn('ai.budget_threshold', { day, thresholdPct: t, spentCents, capCents });
  }
}

/** Reads the budget doc inside `tx` and returns the step (caller writes). */
export async function reserveInTx(tx: Transaction, costCents: number, now = new Date()) {
  const day = periodKeys(now).day;
  const ref = budgetRef(day);
  const snap = await tx.get(ref);
  const cap = AI_DAILY_BUDGET_CENTS.value();
  const step = reserveBudget(snap.data() as BudgetState | undefined, costCents, cap);
  return {
    step, day, cap,
    write: () => tx.set(ref, { ...step.next, capCents: cap, updatedAt: FieldValue.serverTimestamp() }, { merge: true }),
  };
}

/** Standalone reservation (own transaction). Throws unavailable when the cap is reached. */
export async function reserveAiBudget(costCents: number, now = new Date()): Promise<BudgetHold> {
  const r = await db().runTransaction(async (tx) => {
    const x = await reserveInTx(tx, costCents, now);
    x.write();
    return x;
  });
  alert(r.day, r.step.crossed, r.step.next.spentCents, r.cap);
  if (!r.step.allowed) throw new HttpsError('unavailable', 'ai_budget_exhausted');
  return { day: r.day, costCents };
}

export async function releaseAiBudget(hold: BudgetHold | undefined | null): Promise<void> {
  if (!hold || hold.costCents <= 0) return;
  await db().runTransaction(async (tx) => {
    const ref = budgetRef(hold.day);
    const snap = await tx.get(ref);
    if (!snap.exists) return;
    tx.set(ref, { ...releaseBudget(snap.data() as BudgetState, hold.costCents), updatedAt: FieldValue.serverTimestamp() },
      { merge: true });
  });
}

export { alert as budgetAlert };
