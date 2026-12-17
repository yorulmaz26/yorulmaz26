import { FieldValue, Timestamp } from 'firebase-admin/firestore';
import { onDocumentUpdated } from 'firebase-functions/v2/firestore';
import { onSchedule } from 'firebase-functions/v2/scheduler';
import { db } from './admin';
import { logEvent } from './common';
import { aggregateVotes } from './lib/polls';

/** Writes the backend-only result summary (counts only; voters never listed). */
export async function finalizePoll(pollId: string): Promise<void> {
  const pollRef = db().doc(`polls/${pollId}`);
  const poll = await pollRef.get();
  if (!poll.exists) return;
  const options = (poll.get('options') as unknown[] | undefined) ?? [];
  const votes = await pollRef.collection('votes').get();
  const r = aggregateVotes(votes.docs.map((v) => v.get('optionIndex')), options.length);
  await pollRef.collection('results').doc('summary').set({
    ...r, finalizedAt: FieldValue.serverTimestamp(),
  });
  if (poll.get('closed') !== true) await pollRef.update({ closed: true });
  logEvent('poll.finalized', { pollId, total: r.total });
}

export const closeExpiredPolls = onSchedule('every 10 minutes', async () => {
  const due = await db().collection('polls')
    .where('closed', '==', false).where('expiresAt', '<=', Timestamp.now()).limit(300).get();
  for (const p of due.docs) await finalizePoll(p.id);
});

/** Owner closed the poll early → summarize right away. */
export const onPollClosed = onDocumentUpdated('polls/{pollId}', async (event) => {
  const before = event.data?.before.get('closed');
  const after = event.data?.after.get('closed');
  if (before !== true && after === true) {
    const summary = await db().doc(`polls/${event.params.pollId}/results/summary`).get();
    if (!summary.exists) await finalizePoll(event.params.pollId);
  }
});
