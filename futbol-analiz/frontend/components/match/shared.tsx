"use client";

import { DASH, isNum, num, pct } from "@/lib/format";
import type { Interval, Markets, ScoreProb } from "@/lib/types";
import { MeterBar, ScoreHeatmap } from "../charts";
import { Card, EmptyState } from "../ui";

const MK: { k: keyof Markets; label: string; complement: string }[] = [
  { k: "over_1_5", label: "Üst 1.5", complement: "Alt 1.5" },
  { k: "over_2_5", label: "Üst 2.5", complement: "Alt 2.5" },
  { k: "over_3_5", label: "Üst 3.5", complement: "Alt 3.5" },
  { k: "btts_yes", label: "KG Var", complement: "KG Yok" },
];

export function MarketsCard({
  markets,
  expectedGoals,
  title = "Gol piyasaları",
  note,
  intervals,
  intervalNote,
}: {
  markets: Markets | null | undefined;
  expectedGoals?: { home: number | null; away: number | null } | null;
  title?: string;
  note?: string | null;
  /** Yalnızca modelin verdiği aralıklar (ör. Model A: over_2_5, btts_yes) */
  intervals?: Partial<Record<string, Interval>> | null;
  intervalNote?: string | null;
}) {
  const rows = MK.filter((r) => isNum(markets?.[r.k]));
  const hasIv = rows.some((r) => {
    const iv = intervals?.[r.k];
    return !!iv && isNum(iv[0]) && isNum(iv[1]);
  });
  return (
    <Card title={title} subtitle={note ?? undefined}>
      {rows.length ? (
        <ul className="space-y-2.5">
          {rows.map((r) => {
            const v = markets![r.k] as number;
            return (
              <li key={r.k} className="grid grid-cols-[4.5rem_minmax(0,1fr)] items-center gap-2">
                <span className="text-sm text-ink-2">{r.label}</span>
                <div>
                  <MeterBar value={v} color="#338ced" label={r.label} />
                  <div className="mt-0.5 text-[0.7rem] text-ink-3">
                    {r.complement}: {pct(1 - v)}
                    {(() => {
                      const iv = intervals?.[r.k];
                      return iv && isNum(iv[0]) && isNum(iv[1]) ? ` · %90 aralık ${pct(iv[0])} – ${pct(iv[1])}` : null;
                    })()}
                  </div>
                </div>
              </li>
            );
          })}
        </ul>
      ) : (
        <EmptyState title="Gol piyasası olasılığı yok" />
      )}
      {hasIv && intervalNote ? <p className="mt-2 text-xs text-ink-3">{intervalNote}</p> : null}
      {expectedGoals ? (
        <p className="mt-3 text-sm text-ink-2">
          Beklenen gol: <strong className="text-ink">{num(expectedGoals.home, 2)}</strong> (ev) –{" "}
          <strong className="text-ink">{num(expectedGoals.away, 2)}</strong> (dep.)
        </p>
      ) : null}
    </Card>
  );
}

export function TopScoresList({ scores, max = 10 }: { scores: ScoreProb[] | null | undefined; max?: number }) {
  if (!scores?.length) return <EmptyState title="En olası skor verisi yok" />;
  const top = scores.slice(0, max);
  const peak = Math.max(...top.map((s) => s.p ?? 0), 1e-9);
  return (
    <ol className="space-y-1.5">
      {top.map((s, i) => (
        <li key={`${s.score}-${i}`} className="grid grid-cols-[1.5rem_2.75rem_minmax(0,1fr)] items-center gap-2">
          <span className="text-xs text-ink-3">{i + 1}.</span>
          <span className="tabular text-sm font-semibold text-ink">{s.score ?? DASH}</span>
          <MeterBar value={s.p} max={peak} color="#519ced" label={`Skor ${s.score}`} valueText={pct(s.p)} />
        </li>
      ))}
    </ol>
  );
}

export function ScoresCard({
  matrix,
  scores,
  homeName,
  awayName,
  note,
}: {
  matrix: (number | null)[][] | null | undefined;
  scores: ScoreProb[] | null | undefined;
  homeName: string;
  awayName: string;
  note?: string | null;
}) {
  return (
    <Card title="Skor olasılıkları" subtitle="Skor matrisi (0–6 gol) ve en olası 10 skor">
      <div className="grid gap-5 md:grid-cols-[minmax(0,1.3fr)_minmax(0,1fr)]">
        <ScoreHeatmap matrix={matrix} homeName={homeName} awayName={awayName} />
        <div>
          <h3 className="mb-2 text-sm font-semibold text-ink">En olası skorlar</h3>
          <TopScoresList scores={scores} />
        </div>
      </div>
      {note ? <p className="mt-3 text-xs text-ink-3">{note}</p> : null}
      <p className="mt-1 text-xs text-ink-3">
        Skor ve Üst/Alt 1.5–3.5 olasılıkları geriye dönük testte ham Dixon-Coles ve lig taban frekansıyla karşılaştırılır
        (Doğrulama → “Gol pazarları ve kesin skor”); kaynakta bu pazarların oranı olmadığından piyasa referansı yoktur.
      </p>
    </Card>
  );
}
