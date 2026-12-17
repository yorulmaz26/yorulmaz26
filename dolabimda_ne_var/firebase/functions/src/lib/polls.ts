export interface PollResult {
  counts: number[];
  total: number;
  /** Indexes of the winning options (ties keep all); empty when no votes. */
  leaders: number[];
}

/** Aggregates single votes; invalid option indexes are ignored, never counted. */
export function aggregateVotes(optionIndexes: unknown[], optionCount: number): PollResult {
  const counts = new Array<number>(optionCount).fill(0);
  for (const i of optionIndexes) {
    if (typeof i === 'number' && Number.isInteger(i) && i >= 0 && i < optionCount) counts[i]++;
  }
  const total = counts.reduce((a, b) => a + b, 0);
  const max = Math.max(0, ...counts);
  const leaders = total === 0 ? [] : counts.flatMap((c, i) => (c === max ? [i] : []));
  return { counts, total, leaders };
}
