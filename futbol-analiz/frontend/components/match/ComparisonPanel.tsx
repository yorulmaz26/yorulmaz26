"use client";

import Link from "next/link";
import { useState } from "react";
import { MODEL_COLOR, OUTCOME_COLOR } from "@/lib/colors";
import { DASH, int, isNum, num, pct } from "@/lib/format";
import type { Analysis, Markets, ScoreProb } from "@/lib/types";
import { ProbStackBar } from "../charts";
import { AvailabilityBadge, Badge, DiffValue, LevelBadge, Swatch } from "../ui";

const OUT = [
  { k: "home", short: "1", label: "Ev sahibi" },
  { k: "draw", short: "X", label: "Beraberlik" },
  { k: "away", short: "2", label: "Deplasman" },
] as const;

const MARKET_ROWS: { k: keyof Markets; label: string }[] = [
  { k: "over_2_5", label: "Üst 2.5 gol" },
  { k: "btts_yes", label: "KG Var" },
  { k: "over_1_5", label: "Üst 1.5 gol" },
  { k: "over_3_5", label: "Üst 3.5 gol" },
];

function ModelTag({ m }: { m: "A" | "B" }) {
  return (
    <span className="inline-flex items-center gap-1.5 whitespace-nowrap">
      <Swatch color={MODEL_COLOR[m]} />
      Model {m}
    </span>
  );
}

function TopScores({ scores, n = 3 }: { scores: ScoreProb[] | null | undefined; n?: number }) {
  if (!scores || !scores.length) return <span className="text-sm text-ink-3">Veri yok</span>;
  return (
    <ol className="flex flex-wrap gap-1.5">
      {scores.slice(0, n).map((s, i) => (
        <li key={`${s.score}-${i}`} className="tabular rounded-md border border-line bg-surface-2 px-2 py-1 text-sm">
          <span className="font-semibold text-ink">{s.score}</span>{" "}
          <span className="text-ink-2">{pct(s.p)}</span>
        </li>
      ))}
    </ol>
  );
}

export function ComparisonPanel({ analysis }: { analysis: Analysis }) {
  const A = analysis.model_a;
  const B = analysis.model_b;
  const cmp = analysis.comparison;
  const dq = analysis.data_quality;
  const sim = B?.similar;
  const [showDq, setShowDq] = useState(false);

  const diffOf = (k: "home" | "draw" | "away") => {
    const d = cmp?.diff?.[k];
    if (isNum(d)) return d;
    const a = A?.probs?.[k];
    const b = B?.probs?.[k];
    return isNum(a) && isNum(b) ? b - a : null;
  };
  const mDiff = (k: keyof Markets) => {
    const d = cmp?.markets_diff?.[k];
    if (isNum(d)) return d;
    const a = A?.markets?.[k];
    const b = B?.markets?.[k];
    return isNum(a) && isNum(b) ? b - a : null;
  };

  return (
    <section aria-labelledby="karsilastirma-baslik" className="rounded-xl border border-line bg-surface" data-testid="comparison-panel">
      <div className="flex flex-wrap items-center justify-between gap-2 border-b border-line px-4 py-3">
        <h2 id="karsilastirma-baslik" className="text-base font-semibold text-ink">
          Karşılaştırma paneli
        </h2>
        <div className="flex flex-wrap items-center gap-2 text-xs text-ink-2">
          <span>Uyum:</span>
          <LevelBadge kind="agreement" level={cmp?.agreement ?? null} />
        </div>
      </div>

      <div className="grid gap-4 p-4 lg:grid-cols-[minmax(0,1.35fr)_minmax(0,1fr)]">
        {/* 1/X/2 */}
        <div className="min-w-0 space-y-4">
          <div className="space-y-2">
            <div className="grid grid-cols-[5.5rem_minmax(0,1fr)] items-center gap-2">
              <span className="text-xs font-medium text-ink-2">
                <ModelTag m="A" />
              </span>
              <ProbStackBar probs={A?.probs} label="Model A 1/X/2" />
            </div>
            <div className="grid grid-cols-[5.5rem_minmax(0,1fr)] items-center gap-2">
              <span className="text-xs font-medium text-ink-2">
                <ModelTag m="B" />
              </span>
              {B ? (
                <ProbStackBar probs={B.probs} label="Model B 1/X/2" />
              ) : (
                <span className="text-xs text-ink-3">Hesaplanamadı</span>
              )}
            </div>
          </div>

          <div className="relative overflow-x-auto">
            <table className="data-table" aria-label="1/X/2 olasılıkları: Model A, Model B ve fark">
              <thead>
                <tr>
                  <th scope="col">Sonuç</th>
                  <th scope="col" className="num">
                    Model A
                  </th>
                  <th scope="col" className="num">
                    Model B
                  </th>
                  <th scope="col" className="num">
                    <span className="sm:hidden">B−A</span>
                    <span className="hidden sm:inline">Fark (B−A)</span>
                  </th>
                </tr>
              </thead>
              <tbody>
                {OUT.map((o) => (
                  <tr key={o.k}>
                    <th scope="row" className="!border-b-line/60 !bg-transparent font-medium text-ink">
                      <span className="inline-flex items-center gap-1.5">
                        <Swatch color={OUTCOME_COLOR[o.k]} />
                        <span className="font-bold">{o.short}</span>
                        <span className="hidden text-ink-2 sm:inline">{o.label}</span>
                      </span>
                    </th>
                    <td className="num text-[0.95rem] font-semibold">{pct(A?.probs?.[o.k])}</td>
                    <td className="num text-[0.95rem] font-semibold">{B ? pct(B.probs?.[o.k]) : DASH}</td>
                    <td className="num">
                      <DiffValue value={B ? diffOf(o.k) : null} unit="" />
                    </td>
                  </tr>
                ))}
              </tbody>
            </table>
          </div>
          <p className="text-xs text-ink-3">B−A farkı yüzde puan olarak verilir (▲ Model B daha yüksek, ▼ daha düşük).</p>

          {cmp?.summary ? (
            <p className="rounded-lg border border-line bg-surface-2 px-3 py-2 text-sm text-ink" data-testid="comparison-summary">
              {cmp.summary}
            </p>
          ) : null}

          {!B ? (
            <div role="note" className="rounded-lg border border-warn/40 bg-warn/10 px-3 py-2 text-sm text-ink">
              <strong className="font-semibold">Model B bu maç için hesaplanamadı.</strong>{" "}
              <span className="text-ink-2">{analysis.model_b_unavailable_reason ?? "Neden bildirilmedi."}</span>
            </div>
          ) : null}
          {B?.validation && B.validation.evaluated === false ? (
            <div role="note" className="rounded-lg border border-warn/40 bg-warn/10 px-3 py-2 text-sm text-ink" data-testid="model-b-unvalidated">
              <strong className="font-semibold">Model B bu lig/mod için geriye dönük doğrulanmadı.</strong>{" "}
              <span className="text-ink-2">{B.validation.reason}</span>
            </div>
          ) : null}
        </div>

        {/* Yan bilgiler */}
        <div className="min-w-0 space-y-3">
          <div className="grid grid-cols-2 gap-2">
            <div className="rounded-lg border border-line bg-surface-2 p-3">
              <div className="text-xs text-ink-3">Veri kalitesi</div>
              <div className="mt-1 flex items-baseline gap-2">
                <span className="text-xl font-semibold text-ink">{isNum(dq?.score) ? int(dq!.score) : DASH}</span>
                <span className="text-xs text-ink-3">/ 100</span>
              </div>
              <div className="mt-1">
                <LevelBadge kind="quality" level={dq?.level ?? null} />
              </div>
            </div>
            <div className="rounded-lg border border-line bg-surface-2 p-3">
              <div className="text-xs text-ink-3">Belirsizlik (Model A)</div>
              <div className="mt-1.5">
                <LevelBadge kind="uncertainty" level={A?.uncertainty?.level ?? null} />
              </div>
              <div className="mt-1 text-xs text-ink-3">
                Entropi {num(A?.uncertainty?.entropy, 2)}
              </div>
              {B ? (
                <div className="mt-1 text-[0.7rem] leading-tight text-ink-3">Model B için ayrı belirsizlik aralığı hesaplanmıyor.</div>
              ) : null}
            </div>
            <div className="col-span-2 rounded-lg border border-line bg-surface-2 p-3">
              <div className="text-xs text-ink-3">Model B&apos;nin bulduğu benzer tarihsel maçlar</div>
              {sim ? (
                <div className="mt-1 flex flex-wrap items-baseline gap-x-4 gap-y-1">
                  <span>
                    <span className="text-xl font-semibold text-ink">{int(sim.k)}</span>{" "}
                    <span className="text-xs text-ink-3">komşu (k)</span>
                  </span>
                  <span>
                    <span className="text-xl font-semibold text-ink">{num(sim.effective_n, 1)}</span>{" "}
                    <span className="text-xs text-ink-3">etkin örnek</span>
                  </span>
                  {isNum(sim.n_candidates) ? (
                    <span className="text-xs text-ink-3">{int(sim.n_candidates)} aday arasından</span>
                  ) : null}
                </div>
              ) : (
                <div className="mt-1 text-sm text-ink-3">{B ? "Benzer maç verisi yok" : "Model B yok"}</div>
              )}
            </div>
          </div>

          {dq?.items?.length ? (
            <div className="rounded-lg border border-line">
              <button
                type="button"
                aria-expanded={showDq}
                onClick={() => setShowDq((v) => !v)}
                className="flex w-full items-center justify-between px-3 py-2 text-left text-sm text-ink hover:bg-surface-2"
              >
                Veri kalitesi ayrıntıları ({dq.items.length})
                <span aria-hidden className="text-ink-3">
                  {showDq ? "▴" : "▾"}
                </span>
              </button>
              {showDq ? (
                <ul className="space-y-2 border-t border-line px-3 py-2">
                  {dq.items.map((it, i) => (
                    <li key={`${it.key}-${i}`} className="flex items-start justify-between gap-2 text-sm">
                      <div className="min-w-0">
                        <div className="text-ink">{it.label}</div>
                        {it.detail ? <div className="break-words text-xs text-ink-3">{it.detail}</div> : null}
                      </div>
                      <AvailabilityBadge status={it.status} />
                    </li>
                  ))}
                  {dq.score_note ? <li className="text-xs text-ink-3">{dq.score_note}</li> : null}
                </ul>
              ) : null}
            </div>
          ) : null}

          <div className="rounded-lg border border-line p-3">
            <div className="mb-2 text-xs font-medium text-ink-2">En olası skorlar</div>
            <div className="space-y-2">
              <div className="grid grid-cols-[5.5rem_minmax(0,1fr)] items-center gap-2">
                <span className="text-xs text-ink-2">
                  <ModelTag m="A" />
                </span>
                <TopScores scores={A?.top_scores} />
              </div>
              <div className="grid grid-cols-[5.5rem_minmax(0,1fr)] items-center gap-2">
                <span className="text-xs text-ink-2">
                  <ModelTag m="B" />
                </span>
                {B ? <TopScores scores={B.top_scores} /> : <span className="text-sm text-ink-3">{DASH}</span>}
              </div>
            </div>
            {B ? (
              <p className="mt-2 text-[0.7rem] leading-tight text-ink-3">
                Model B&apos;nin skor dağılımı Model A&apos;nın Dixon-Coles matrisinin Model B marjinallerine (1X2, Üst 2.5, KG)
                uyarlanmasıdır. Skor olasılıklarının örneklem dışı doğruluğu Doğrulama sayfasında (“Gol pazarları ve kesin skor”).
              </p>
            ) : null}
          </div>
        </div>
      </div>

      <div className="border-t border-line p-4">
        <h3 className="mb-2 text-sm font-semibold text-ink">Gol piyasaları</h3>
        <div className="relative overflow-x-auto">
          <table className="data-table" aria-label="Alt/Üst ve KG olasılıkları: Model A, Model B ve fark">
            <thead>
              <tr>
                <th scope="col">Piyasa</th>
                <th scope="col" className="num">
                  Model A
                </th>
                <th scope="col" className="num">
                  Model B
                </th>
                <th scope="col" className="num">
                  <span className="sm:hidden">B−A</span>
                  <span className="hidden sm:inline">Fark (B−A)</span>
                </th>
              </tr>
            </thead>
            <tbody>
              {MARKET_ROWS.filter((r) => isNum(A?.markets?.[r.k]) || isNum(B?.markets?.[r.k])).map((r) => (
                <tr key={r.k}>
                  <th scope="row" className="!bg-transparent font-medium text-ink">
                    {r.label}
                  </th>
                  <td className="num font-semibold">{pct(A?.markets?.[r.k])}</td>
                  <td className="num font-semibold">{B ? pct(B.markets?.[r.k]) : DASH}</td>
                  <td className="num">
                    <DiffValue value={B ? mDiff(r.k) : null} unit="" />
                  </td>
                </tr>
              ))}
            </tbody>
          </table>
        </div>
        {!MARKET_ROWS.some((r) => isNum(A?.markets?.[r.k]) || isNum(B?.markets?.[r.k])) ? (
          <p className="text-sm text-ink-3">Gol piyasası olasılığı yok.</p>
        ) : null}
        {B ? (
          <p className="mt-2 text-xs text-ink-3">
            {B.markets_note ??
              "KG için tarihsel piyasa oranı yoktur; Model B'nin KG olasılığı Model A ve benzer maçların gerçek KG sıklığından hesaplanır."}
          </p>
        ) : null}
        {B?.validation?.markets?.length ? (
          <div className="mt-3 rounded-lg border border-line bg-surface-2 px-3 py-2 text-xs text-ink-2" data-testid="validation-context">
            <div className="mb-1 font-medium text-ink">
              Geriye dönük test bağlamı ({B.validation.period ?? DASH}
              {B.validation.evaluated ? "" : "; bu lig/mod testte yok"})
            </div>
            <ul className="space-y-0.5">
              {B.validation.markets.map((v) => (
                <li key={v.market}>
                  <span className="font-medium text-ink">{v.label}:</span> {v.text}
                </li>
              ))}
            </ul>
            {B.validation.scope_note ? <p className="mt-1 text-ink-3">{B.validation.scope_note}</p> : null}
            <Link href="/dogrulama/" className="mt-1 inline-block text-accent underline underline-offset-2">
              Doğrulama sayfası
            </Link>
          </div>
        ) : null}
        <div className="mt-2 flex flex-wrap gap-2">
          {A?.expected_goals ? (
            <Badge>
              Beklenen gol (A): {num(A.expected_goals.home, 2)} – {num(A.expected_goals.away, 2)}
            </Badge>
          ) : null}
          {B?.expected_goals ? (
            <Badge>
              Beklenen gol (B): {num(B.expected_goals.home, 2)} – {num(B.expected_goals.away, 2)}
            </Badge>
          ) : null}
        </div>
      </div>
    </section>
  );
}
