"use client";

import { useMemo, useState } from "react";
import { ReliabilityChart, StackedShareRows } from "@/components/charts";
import {
  Badge,
  Card,
  EmptyState,
  ErrorState,
  LoadingCards,
  PageHeader,
  Segmented,
  Swatch,
  TableScroll,
  cx,
} from "@/components/ui";
import { getBacktest } from "@/lib/api";
import { MODEL_COLOR, SOURCE_COLOR } from "@/lib/colors";
import {
  DASH,
  dateTime,
  int,
  isNum,
  marketLabel,
  metricLabel,
  modeLabel,
  num,
  pct,
  pval,
  signed,
  sourceKeyLabel,
} from "@/lib/format";
import type { BacktestSummary, BreakdownRow, CalibrationCurve, GoalMarket, GoalMarketsMode, MetricRow } from "@/lib/types";
import { useResource } from "@/lib/useResource";

const MARKETS = ["1X2", "OU25", "BTTS"] as const;
const MODEL_NAME: Record<string, string> = {
  A: "Model A",
  B: "Model B",
  MARKET: "Piyasa referansı",
  DC: "Dixon-Coles (ham)",
  TABAN: "Lig taban frekansı",
};
const OUTCOME_NAME: Record<string, string> = {
  home: "Ev sahibi (1)",
  draw: "Beraberlik (X)",
  away: "Deplasman (2)",
  over: "Üst 2.5",
  yes: "KG Var",
};

function modelName(k: string): string {
  return MODEL_NAME[k] ?? k;
}

export default function BacktestPage() {
  const res = useResource("backtest", getBacktest);
  return (
    <div>
      <PageHeader
        title="Geriye dönük test"
        subtitle="Walk-forward (sezon bazında) değerlendirme: Model A, Model B ve yalnızca piyasa oranlarına dayalı referans aynı maçlarda karşılaştırılır."
      />
      {res.error ? <ErrorState error={res.error} title="Geriye dönük test sonuçları alınamadı" onRetry={res.reload} /> : null}
      {res.loading ? <LoadingCards count={4} height="h-40" /> : null}
      {res.data ? <BacktestView data={res.data} /> : null}
    </div>
  );
}

function BacktestView({ data }: { data: BacktestSummary }) {
  const results = data.results ?? [];
  const modes = useMemo(() => {
    const s = new Set<string>([...(data.config?.modes ?? []), ...results.map((r) => r.mode)]);
    return [...s].filter(Boolean);
  }, [data.config?.modes, results]);
  const [mode, setMode] = useState<string>(() => (modes.includes("early") ? "early" : modes[0] ?? "early"));
  const [market, setMarket] = useState<string>("1X2");

  const result = results.find((r) => r.mode === mode && r.market === market) ?? null;
  const marketsAvail = new Set(results.filter((r) => r.mode === mode).map((r) => r.market));

  const testSeasons = data.config?.test_seasons;
  const seasonsText = Array.isArray(testSeasons)
    ? testSeasons.join(", ")
    : testSeasons && typeof testSeasons === "object"
      ? (testSeasons as Record<string, string[]>)[mode]?.join(", ")
      : null;

  return (
    <div className="space-y-4">
      <div className="flex flex-wrap items-center gap-2 text-xs text-ink-2">
        {data.run_id != null ? <Badge>Çalıştırma #{data.run_id}</Badge> : null}
        <Badge>Oluşturulma: {dateTime(data.created_at)}</Badge>
        {data.status ? <Badge tone={data.status === "ok" ? "ok" : "warn"}>Durum: {data.status}</Badge> : null}
        {data.config?.leagues?.length ? <Badge>{data.config.leagues.length} lig</Badge> : null}
      </div>

      {/* Filtreler: tek satır, aşağıdaki her şeyi kapsar */}
      <div className="flex flex-wrap items-center gap-3 rounded-xl border border-line bg-surface p-3">
        <div className="flex items-center gap-2">
          <span className="text-xs font-medium text-ink-2">Mod</span>
          <Segmented
            label="Analiz modu"
            value={mode}
            onChange={setMode}
            options={(modes.length ? modes : ["early", "closing"]).map((m) => ({ value: m, label: modeLabel(m) }))}
          />
        </div>
        <div className="flex items-center gap-2">
          <span className="text-xs font-medium text-ink-2">Piyasa</span>
          <Segmented
            label="Piyasa"
            value={market}
            onChange={setMarket}
            options={MARKETS.map((m) => ({ value: m, label: marketLabel(m), disabled: !marketsAvail.has(m) && results.length > 0 }))}
          />
        </div>
      </div>

      {data.conclusion?.length ? (
        <Card title="Sonuçlar">
          <ul className="list-disc space-y-1.5 pl-5 text-sm text-ink">
            {data.conclusion.map((c, i) => (
              <li key={i}>{c}</li>
            ))}
          </ul>
        </Card>
      ) : null}

      <Card
        title={`Metrikler — ${modeLabel(mode)}, ${marketLabel(market)}`}
        subtitle={
          result
            ? `Dönem: ${result.period ?? DASH} · ${int(result.n)} maç${seasonsText ? ` · test sezonları: ${seasonsText}` : ""}. ↓ düşük olan, ↑ yüksek olan daha iyidir; ★ en iyi değer.`
            : undefined
        }
      >
        {result ? (
          <>
            <MetricsTable rows={result.models} market={market} />
            {result.note ? <p className="mt-2 text-xs text-ink-3">{result.note}</p> : null}
          </>
        ) : (
          <EmptyState title="Bu mod ve piyasa için sonuç yok" />
        )}
      </Card>

      {result?.comparisons?.length ? (
        <Card
          title="Karşılaştırmalar"
          subtitle="Eşleşik kayıp farkı (a − b); negatif fark a'nın daha iyi olduğunu gösterir. Lig × hafta blok bootstrap %95 GA. Log-loss karşılaştırmaları tek bir test ailesi sayılır ve Holm ile düzeltilir; karar için GA'nın 0'ı dışlaması ve Holm p < 0,05 birlikte gerekir."
        >
          <ul className="space-y-2 sm:hidden" aria-label="Model karşılaştırmaları">
            {result.comparisons.map((c, i) => {
              const sig = isSig(c);
              return (
                <li key={i} className="rounded-lg border border-line bg-surface-2 px-3 py-2 text-sm">
                  <div className="flex flex-wrap items-center justify-between gap-2">
                    <span className="font-medium text-ink">
                      {modelName(c.a)} − {modelName(c.b)}
                    </span>
                    <span className="text-xs text-ink-3">{metricLabel(c.metric)}</span>
                  </div>
                  <div className="tabular mt-1 text-xs text-ink-2">
                    Fark <strong className="text-ink">{signed(c.diff, 4)}</strong> · %95 GA{" "}
                    {c.ci ? `${signed(c.ci[0], 4)} … ${signed(c.ci[1], 4)}` : DASH} · p {pval(c.p_value)}
                    {isNum(c.p_holm) ? ` · Holm p ${pval(c.p_holm)}` : ""}
                  </div>
                  <div className="mt-1.5">
                    <Badge tone={sig ? "info" : "neutral"} title={verdictTitle(c)}>
                      {c.verdict ?? DASH}
                    </Badge>
                  </div>
                </li>
              );
            })}
          </ul>
          <div className="hidden sm:block">
          <TableScroll label="Model karşılaştırmaları">
            <table className="data-table">
              <thead>
                <tr>
                  <th scope="col">Karşılaştırma</th>
                  <th scope="col">Metrik</th>
                  <th scope="col" className="num">
                    Fark
                  </th>
                  <th scope="col" className="num">
                    %95 GA
                  </th>
                  <th scope="col" className="num">
                    p
                  </th>
                  <th scope="col" className="num">
                    Holm p
                  </th>
                  <th scope="col">Karar</th>
                </tr>
              </thead>
              <tbody>
                {result.comparisons.map((c, i) => {
                  const sig = isSig(c);
                  return (
                    <tr key={i}>
                      <td className="whitespace-nowrap">
                        {modelName(c.a)} − {modelName(c.b)}
                      </td>
                      <td className="whitespace-nowrap">{metricLabel(c.metric)}</td>
                      <td className="num">{signed(c.diff, 4)}</td>
                      <td className="num">{c.ci ? `${signed(c.ci[0], 4)} … ${signed(c.ci[1], 4)}` : DASH}</td>
                      <td className="num">{pval(c.p_value)}</td>
                      <td className="num">{isNum(c.p_holm) ? pval(c.p_holm) : DASH}</td>
                      <td>
                        <Badge tone={sig ? "info" : "neutral"} title={verdictTitle(c)}>
                          {c.verdict ?? DASH}
                        </Badge>
                      </td>
                    </tr>
                  );
                })}
              </tbody>
            </table>
          </TableScroll>
          </div>
        </Card>
      ) : null}

      <CalibrationCard curves={(data.calibration ?? []).filter((c) => c.mode === mode && c.market === market)} />

      <div className="grid gap-4 xl:grid-cols-2">
        <BreakdownCard title="Lig dökümü (1X2)" rows={(data.by_league ?? []).filter((r) => r.mode === mode)} keyField="league_code" keyLabel="Lig" />
        <BreakdownCard title="Sezon dökümü (1X2)" rows={(data.by_season ?? []).filter((r) => r.mode === mode)} keyField="season" keyLabel="Sezon" />
      </div>

      <GoalMarketsCard entry={(data.goal_markets ?? []).find((g) => g.mode === mode) ?? null} />

      <AblationCard data={data} mode={mode} />
      <WeightsCard data={data} mode={mode} />
    </div>
  );
}

function MetricsTable({ rows, market }: { rows: MetricRow[]; market: string }) {
  const metrics: { k: keyof MetricRow; label: string; lowerBetter: boolean; fmt: (v: number | null | undefined) => string }[] = [
    { k: "brier", label: "Brier", lowerBetter: true, fmt: (v) => num(v, 4) },
    { k: "logloss", label: "Log Loss", lowerBetter: true, fmt: (v) => num(v, 4) },
    ...(market === "1X2" || rows.some((r) => isNum(r.rps))
      ? [{ k: "rps" as keyof MetricRow, label: "RPS", lowerBetter: true, fmt: (v: number | null | undefined) => num(v, 4) }]
      : []),
    { k: "accuracy", label: "İsabet", lowerBetter: false, fmt: (v) => pct(v, 1) },
    { k: "ece", label: "ECE", lowerBetter: true, fmt: (v) => num(v, 4) },
  ];
  // Model sütunlar, metrik satırlar: telefonda da sığar
  return (
    <TableScroll label="Metrik tablosu">
      <table className="data-table">
        <thead>
          <tr>
            <th scope="col">Metrik</th>
            {rows.map((r) => (
              <th key={r.model} scope="col" className="num">
                <span className="inline-flex items-center gap-1.5">
                  <Swatch color={MODEL_COLOR[r.model] ?? "#94a3b8"} />
                  {r.model === "MARKET" ? (
                    <>
                      <span className="sm:hidden">Piyasa</span>
                      <span className="hidden sm:inline">{r.label || modelName(r.model)}</span>
                    </>
                  ) : (
                    r.label || modelName(r.model)
                  )}
                </span>
              </th>
            ))}
          </tr>
        </thead>
        <tbody>
          {metrics.map((m) => {
            const vals = rows.map((r) => r[m.k]).filter(isNum) as number[];
            const best = vals.length > 1 ? (m.lowerBetter ? Math.min(...vals) : Math.max(...vals)) : null;
            return (
              <tr key={m.k as string}>
                <th scope="row" className="whitespace-nowrap font-medium">
                  {m.label}
                  <span className="ml-1 text-[0.65rem] font-normal text-ink-3">{m.lowerBetter ? "↓" : "↑"}</span>
                </th>
                {rows.map((r) => {
                  const v = r[m.k] as number | null | undefined;
                  const isBest = isNum(v) && best === v;
                  return (
                    <td key={r.model} className={cx("num", isBest && "font-semibold text-ink")}>
                      {m.fmt(v)}
                      {isBest ? (
                        <span className="ml-1 text-[0.65rem] text-up" title="En iyi">
                          ★<span className="sr-only"> en iyi</span>
                        </span>
                      ) : null}
                    </td>
                  );
                })}
              </tr>
            );
          })}
          <tr>
            <th scope="row" className="font-medium">
              Maç (n)
            </th>
            {rows.map((r) => (
              <td key={r.model} className="num">
                {int(r.n)}
              </td>
            ))}
          </tr>
        </tbody>
      </table>
    </TableScroll>
  );
}

function CalibrationCard({ curves }: { curves: CalibrationCurve[] }) {
  const outcomes = useMemo(() => [...new Set(curves.map((c) => c.outcome))], [curves]);
  const models = useMemo(() => [...new Set(curves.map((c) => c.model))], [curves]);
  const [outcomeSel, setOutcome] = useState<string | null>(null);
  const [hidden, setHidden] = useState<Record<string, boolean>>({});
  const outcome = outcomeSel && outcomes.includes(outcomeSel) ? outcomeSel : outcomes[0] ?? null;
  const shown = curves.filter((c) => c.outcome === outcome && !hidden[c.model]);
  const series = shown.map((c) => ({
    key: c.model,
    name: modelName(c.model),
    color: MODEL_COLOR[c.model] ?? "#94a3b8",
    points: (c.bins ?? [])
      .filter((b) => isNum(b.mean_pred) && isNum(b.obs))
      .map((b) => ({ x: b.mean_pred as number, y: b.obs, lo: b.ci?.[0] ?? null, hi: b.ci?.[1] ?? null, n: b.n })),
  }));
  return (
    <Card
      title="Kalibrasyon (güvenilirlik eğrisi)"
      subtitle="Kova başına ortalama tahmin ile gözlenen sıklık; gölgeli bantlar Wilson %95 GA. Kesikli köşegen kusursuz kalibrasyondur."
    >
      {curves.length ? (
        <div className="space-y-3">
          <div className="flex flex-wrap items-center gap-3">
            {outcomes.length > 1 ? (
              <Segmented
                size="sm"
                label="Sonuç"
                value={outcome ?? ""}
                onChange={setOutcome}
                options={outcomes.map((o) => ({ value: o, label: OUTCOME_NAME[o] ?? o }))}
              />
            ) : (
              <Badge>{OUTCOME_NAME[outcome ?? ""] ?? outcome}</Badge>
            )}
            <fieldset className="flex flex-wrap items-center gap-3">
              <legend className="sr-only">Gösterilecek modeller</legend>
              {models.map((m) => (
                <label key={m} className="inline-flex cursor-pointer items-center gap-1.5 text-xs text-ink-2">
                  <input
                    type="checkbox"
                    checked={!hidden[m]}
                    onChange={(e) => setHidden((h) => ({ ...h, [m]: !e.target.checked }))}
                    className="h-4 w-4"
                    style={{ accentColor: MODEL_COLOR[m] ?? "#94a3b8" }}
                  />
                  <Swatch color={MODEL_COLOR[m] ?? "#94a3b8"} shape="line" />
                  {modelName(m)}
                </label>
              ))}
            </fieldset>
          </div>
          {series.length ? (
            <ReliabilityChart
              series={series}
              ariaLabel={`Güvenilirlik eğrisi, ${OUTCOME_NAME[outcome ?? ""] ?? outcome}: ${series.map((s) => s.name).join(", ")}`}
            />
          ) : (
            <EmptyState title="Gösterilecek model seçilmedi" />
          )}
          <details className="rounded-lg border border-line">
            <summary className="cursor-pointer px-3 py-2 text-sm text-ink-2 hover:text-ink">Tablo olarak göster</summary>
            <div className="space-y-3 p-2">
              {shown.map((c) => (
                <TableScroll key={c.model} label={`${modelName(c.model)} kalibrasyon kovaları`}>
                  <table className="data-table">
                    <caption className="px-2.5 py-1.5 text-left text-xs font-semibold text-ink">{modelName(c.model)}</caption>
                    <thead>
                      <tr>
                        <th scope="col">Kova</th>
                        <th scope="col" className="num">
                          n
                        </th>
                        <th scope="col" className="num">
                          Tahmin ort.
                        </th>
                        <th scope="col" className="num">
                          Gözlenen
                        </th>
                        <th scope="col" className="num">
                          %95 GA
                        </th>
                      </tr>
                    </thead>
                    <tbody>
                      {(c.bins ?? []).map((b, i) => (
                        <tr key={i}>
                          <td className="whitespace-nowrap">
                            {pct(b.lo, 0)} – {pct(b.hi, 0)}
                          </td>
                          <td className="num">{int(b.n)}</td>
                          <td className="num">{pct(b.mean_pred)}</td>
                          <td className="num">{pct(b.obs)}</td>
                          <td className="num">{b.ci ? `${pct(b.ci[0])} – ${pct(b.ci[1])}` : DASH}</td>
                        </tr>
                      ))}
                    </tbody>
                  </table>
                </TableScroll>
              ))}
            </div>
          </details>
        </div>
      ) : (
        <EmptyState title="Kalibrasyon verisi yok" />
      )}
    </Card>
  );
}

function BreakdownCard({
  title,
  rows,
  keyField,
  keyLabel,
}: {
  title: string;
  rows: BreakdownRow[];
  keyField: "league_code" | "season";
  keyLabel: string;
}) {
  const metrics = ["logloss", "brier", "rps", "accuracy"].filter((m) =>
    rows.some((r) => isNum(r.A?.[m as "logloss"]) || isNum(r.B?.[m as "logloss"])),
  );
  const [metric, setMetric] = useState("logloss");
  const mk = (metrics.includes(metric) ? metric : metrics[0] ?? "logloss") as "logloss";
  const fmt = (v: number | null | undefined) => (mk === ("accuracy" as string) ? pct(v, 1) : num(v, 4));
  const lowerBetter = mk !== ("accuracy" as string);
  return (
    <Card
      title={title}
      actions={
        metrics.length > 1 ? (
          <Segmented
            size="sm"
            label={`${title} metriği`}
            value={mk}
            onChange={setMetric}
            options={metrics.map((m) => ({ value: m, label: metricLabel(m) }))}
          />
        ) : null
      }
    >
      {rows.length ? (
        <TableScroll label={title} className="max-h-[28rem] overflow-y-auto">
          <table className="data-table">
            <thead>
              <tr>
                <th scope="col">{keyLabel}</th>
                <th scope="col" className="num">
                  n
                </th>
                {(["A", "B", "MARKET"] as const).map((m) => (
                  <th key={m} scope="col" className="num">
                    <span className="inline-flex items-center gap-1">
                      <Swatch color={MODEL_COLOR[m]} />
                      {m === "MARKET" ? "Piyasa" : m}
                    </span>
                  </th>
                ))}
                <th scope="col" className="num">
                  B − A
                </th>
              </tr>
            </thead>
            <tbody>
              {rows.map((r, i) => {
                const a = r.A?.[mk];
                const b = r.B?.[mk];
                const vals = [a, b, r.MARKET?.[mk]].filter(isNum) as number[];
                const best = vals.length ? (lowerBetter ? Math.min(...vals) : Math.max(...vals)) : null;
                const d = isNum(a) && isNum(b) ? b - a : null;
                const good = d !== null && (lowerBetter ? d < 0 : d > 0);
                return (
                  <tr key={`${r[keyField]}-${i}`}>
                    <th scope="row" className="!bg-transparent whitespace-nowrap font-medium text-ink">
                      {r[keyField] ?? DASH}
                    </th>
                    <td className="num">{int(r.n)}</td>
                    {(["A", "B", "MARKET"] as const).map((m) => {
                      const v = r[m]?.[mk];
                      return (
                        <td key={m} className={cx("num", isNum(v) && v === best && "font-semibold text-ink")}>
                          {fmt(v)}
                        </td>
                      );
                    })}
                    <td className={cx("num", d === null ? "" : good ? "text-up" : "text-down")}>
                      {d === null ? DASH : (
                        <>
                          <span aria-hidden className="mr-0.5 text-[0.6rem]">
                            {good ? "▲" : "▼"}
                          </span>
                          {mk === ("accuracy" as string) ? signed(d * 100, 1) : signed(d, 4)}
                        </>
                      )}
                    </td>
                  </tr>
                );
              })}
            </tbody>
          </table>
        </TableScroll>
      ) : (
        <EmptyState title="Döküm verisi yok" />
      )}
      {rows.length ? (
        <p className="mt-2 text-xs text-ink-3">
          Kalın değer satırdaki en iyisidir. B − A sütununda ▲ Model B&apos;nin daha iyi olduğunu gösterir.
        </p>
      ) : null}
    </Card>
  );
}

function AblationCard({ data, mode }: { data: BacktestSummary; mode: string }) {
  const rows = (data.ablation ?? []).filter((r) => r.mode === mode);
  return (
    <Card
      title="Ablasyon"
      subtitle="Model B'den bir kaynak çıkarıldığında log-loss nasıl değişiyor? Pozitif fark: kaynak çıkarılınca model kötüleşiyor (kaynak katkı sağlıyor). Ablasyonlar ayrı bir test ailesi olarak Holm ile düzeltilir."
    >
      {rows.length ? (
        <TableScroll label="Ablasyon tablosu">
          <table className="data-table">
            <thead>
              <tr>
                <th scope="col">Varyant</th>
                <th scope="col" className="num">
                  n
                </th>
                <th scope="col" className="num">
                  Log Loss
                </th>
                <th scope="col" className="num">
                  B&apos;ye göre fark
                </th>
                <th scope="col" className="num">
                  %95 GA
                </th>
                <th scope="col" className="num">
                  p
                </th>
                <th scope="col" className="num">
                  Holm p
                </th>
              </tr>
            </thead>
            <tbody>
              {rows.map((r) => (
                <tr key={r.variant}>
                  <th scope="row" className="!bg-transparent font-medium text-ink">
                    {r.label}
                  </th>
                  <td className="num">{int(r.n)}</td>
                  <td className="num">{num(r.logloss, 4)}</td>
                  <td className="num">{signed(r.diff_vs_B, 4)}</td>
                  <td className="num">{r.ci ? `${signed(r.ci[0], 4)} … ${signed(r.ci[1], 4)}` : DASH}</td>
                  <td className="num">{pval(r.p_value)}</td>
                  <td className="num">{isNum(r.p_holm) ? pval(r.p_holm) : DASH}</td>
                </tr>
              ))}
            </tbody>
          </table>
        </TableScroll>
      ) : (
        <EmptyState title="Ablasyon verisi yok" />
      )}
    </Card>
  );
}

function WeightsCard({ data, mode }: { data: BacktestSummary; mode: string }) {
  const rows = (data.combiner_weights ?? []).filter((r) => r.mode === mode);
  const keys = useMemo(() => {
    const order = ["model_a", "market", "knn", "patterns"];
    const s = new Set<string>();
    rows.forEach((r) => Object.keys(r.weights ?? {}).forEach((k) => s.add(k)));
    const rank = (k: string) => (order.includes(k) ? order.indexOf(k) : 99);
    return [...s].sort((a, b) => rank(a) - rank(b));
  }, [rows]);
  const labels = Object.fromEntries(keys.map((k) => [k, sourceKeyLabel(k)]));
  return (
    <Card
      title="Birleştirici ağırlıklarının sezonlara göre değişimi"
      subtitle="Her test sezonu için birleştirici yalnızca önceki sezonların örneklem dışı tahminleriyle eğitildi; paylar mutlak katsayılardan hesaplanır."
    >
      {rows.length && keys.length ? (
        <StackedShareRows
          rows={rows.map((r) => ({ label: r.season, values: r.weights ?? {} }))}
          keys={keys}
          colors={SOURCE_COLOR}
          labels={labels}
        />
      ) : (
        <EmptyState title="Ağırlık geçmişi yok" />
      )}
      {rows.some((r) => isNum(r.pattern_gamma)) ? (
        <p className="mt-3 text-xs text-ink-3" data-testid="pattern-gamma-by-season">
          Örüntü terimi olasılık değil sapma olarak girdiği için paylara katılmaz; öğrenilen katsayısı (γ):{" "}
          {rows
            .filter((r) => isNum(r.pattern_gamma))
            .map((r) => `${r.season} ${num(r.pattern_gamma, 4)}`)
            .join(" · ")}
          .
        </p>
      ) : null}
    </Card>
  );
}

/** Karar anlamlılığı: GA 0'ı dışlamalı ve (varsa) Holm düzeltmeli p < 0,05 olmalı. */
function isSig(c: { ci?: [number | null, number | null] | null; p_holm?: number | null }): boolean {
  const ciSig = !!c.ci && isNum(c.ci[0]) && isNum(c.ci[1]) && (c.ci[1] < 0 || c.ci[0] > 0);
  return ciSig && (!isNum(c.p_holm) || c.p_holm < 0.05);
}

function verdictTitle(c: { verdict_uncorrected?: string | null }): string | undefined {
  return c.verdict_uncorrected ? `Holm düzeltmesi öncesi karar: ${c.verdict_uncorrected}` : undefined;
}


// ---------------- Alt/Üst 1.5–3.5 ve kesin skor ----------------

const GOAL_MARKETS = [
  { value: "OU15", label: "Ü/A 1.5" },
  { value: "OU35", label: "Ü/A 3.5" },
  { value: "SCORE", label: "Kesin skor" },
] as const;

function GoalMarketsCard({ entry }: { entry: GoalMarketsMode | null }) {
  const [sel, setSel] = useState<string>("OU15");
  const gm: GoalMarket | null = entry?.markets.find((m) => m.market === sel) ?? entry?.markets[0] ?? null;
  const isScore = gm?.market === "SCORE";
  const metrics: { k: string; label: string; lowerBetter: boolean; fmt: (v: number | null | undefined) => string }[] = isScore
    ? [
        { k: "logloss", label: "Log Loss", lowerBetter: true, fmt: (v) => num(v, 4) },
        { k: "top1_accuracy", label: "En olası skor tuttu", lowerBetter: false, fmt: (v) => pct(v, 1) },
        { k: "top3_hit", label: "İlk 3 skorda", lowerBetter: false, fmt: (v) => pct(v, 1) },
        { k: "mean_p_actual", label: "Gerçek skora verilen ort. olasılık", lowerBetter: false, fmt: (v) => pct(v, 2) },
        { k: "top1_ece", label: "En olası skor ECE", lowerBetter: true, fmt: (v) => num(v, 4) },
      ]
    : [
        { k: "brier", label: "Brier", lowerBetter: true, fmt: (v) => num(v, 4) },
        { k: "logloss", label: "Log Loss", lowerBetter: true, fmt: (v) => num(v, 4) },
        { k: "accuracy", label: "İsabet", lowerBetter: false, fmt: (v) => pct(v, 1) },
        { k: "ece", label: "ECE", lowerBetter: true, fmt: (v) => num(v, 4) },
      ];
  const series = gm
    ? (["A", "B"] as const)
        .filter((k) => gm.calibration?.[k]?.length)
        .map((k) => ({
          key: k,
          name: modelName(k),
          color: MODEL_COLOR[k] ?? "#94a3b8",
          points: (gm.calibration?.[k] ?? [])
            .filter((b) => isNum(b.mean_pred) && isNum(b.obs))
            .map((b) => ({ x: b.mean_pred as number, y: b.obs, lo: b.ci?.[0] ?? null, hi: b.ci?.[1] ?? null, n: b.n })),
        }))
    : [];
  return (
    <Card
      title="Gol pazarları ve kesin skor"
      subtitle={
        entry
          ? `Dönem: ${entry.period ?? DASH} · ${int(entry.n)} maç. Maç ekranındaki Ü1.5/Ü3.5 ve en olası skorlar, modelin 1X2, Üst 2.5 ve KG olasılıklarına IPF ile uydurulmuş Dixon-Coles matrisinden okunur; burada aynı hesap Model B'nin bu moddaki değerlendirme kümesinin her oynanmış maçı için örneklem dışı olarak sınanır.`
          : undefined
      }
    >
      {entry && gm ? (
        <div className="space-y-3" data-testid="goal-markets">
          <Segmented
            label="Gol pazarı"
            size="sm"
            value={gm.market}
            onChange={setSel}
            options={GOAL_MARKETS.map((m) => ({
              value: m.value,
              label: m.label,
              disabled: !entry.markets.some((x) => x.market === m.value),
            }))}
          />
          <TableScroll label={`${gm.label} metrikleri`}>
            <table className="data-table">
              <thead>
                <tr>
                  <th scope="col">Metrik</th>
                  {gm.models.map((r) => (
                    <th key={r.model} scope="col" className="num">
                      <span className="inline-flex items-center gap-1.5">
                        <Swatch color={MODEL_COLOR[r.model] ?? "#94a3b8"} />
                        {r.label || modelName(r.model)}
                      </span>
                    </th>
                  ))}
                </tr>
              </thead>
              <tbody>
                {metrics.map((m) => {
                  const vals = gm.models.map((r) => (r as unknown as Record<string, unknown>)[m.k]).filter(isNum) as number[];
                  const best = vals.length > 1 ? (m.lowerBetter ? Math.min(...vals) : Math.max(...vals)) : null;
                  return (
                    <tr key={m.k}>
                      <th scope="row" className="font-medium">
                        {m.label}
                        <span className="ml-1 text-[0.65rem] font-normal text-ink-3">{m.lowerBetter ? "↓" : "↑"}</span>
                      </th>
                      {gm.models.map((r) => {
                        const v = (r as unknown as Record<string, unknown>)[m.k] as number | null | undefined;
                        const isBest = isNum(v) && best === v;
                        return (
                          <td key={r.model} className={cx("num", isBest && "font-semibold text-ink")}>
                            {m.fmt(v)}
                            {isBest ? (
                              <span className="ml-1 text-[0.65rem] text-up" title="En iyi">
                                ★<span className="sr-only"> en iyi</span>
                              </span>
                            ) : null}
                          </td>
                        );
                      })}
                    </tr>
                  );
                })}
              </tbody>
            </table>
          </TableScroll>
          {isNum(gm.base_rate) ? (
            <p className="text-xs text-ink-3">Gerçekleşme oranı (Üst): {pct(gm.base_rate, 1)}</p>
          ) : null}
          {isScore ? <ScoreCalibration gm={gm} /> : null}
          <ul className="space-y-2" aria-label="Gol pazarı karşılaştırmaları">
            {gm.comparisons.map((c, i) => {
              const sig = isSig(c);
              return (
                <li key={i} className="rounded-lg border border-line bg-surface-2 px-3 py-2 text-sm">
                  <div className="flex flex-wrap items-center justify-between gap-2">
                    <span className="font-medium text-ink">
                      {modelName(c.a)} − {modelName(c.b)}
                    </span>
                    <Badge tone={sig ? "info" : "neutral"}>{c.verdict ?? DASH}</Badge>
                  </div>
                  <div className="tabular mt-1 text-xs text-ink-2">
                    Log-loss farkı <strong className="text-ink">{signed(c.diff, 4)}</strong> · %95 GA{" "}
                    {c.ci ? `${signed(c.ci[0], 4)} … ${signed(c.ci[1], 4)}` : DASH}
                    {isNum(c.p_holm) ? ` · Holm p ${pval(c.p_holm)}` : ""}
                  </div>
                </li>
              );
            })}
          </ul>
          {series.length ? (
            <div>
              <p className="mb-1 text-xs text-ink-2">
                {gm.calibration_note ?? "Kalibrasyon: kova başına ortalama tahmin ile gözlenen sıklık (Wilson %95 GA)."}
              </p>
              <ReliabilityChart series={series} ariaLabel={`${gm.label} kalibrasyon eğrisi`} height={260} />
            </div>
          ) : null}
          {entry.note ? <p className="text-xs text-ink-3">{entry.note}</p> : null}
        </div>
      ) : (
        <EmptyState title="Gol pazarı değerlendirmesi yok">
          Bu geriye dönük test dosyası Ü1.5/Ü3.5 ve kesin skor değerlendirmesini içermiyor (python -m futbol_analiz goal-eval).
        </EmptyState>
      )}
    </Card>
  );
}

function ptDiff(v: number | null | undefined): string {
  return isNum(v) ? `${signed(v * 100, 2)} puan` : DASH;
}

/** Kesin skor: en olası skorun aşırı güveni ve en sık skorlar için tahmin − gözlenen. */
function ScoreCalibration({ gm }: { gm: GoalMarket }) {
  const gaps = gm.models.filter((r) => (r.model === "A" || r.model === "B") && r.top1_gap);
  const cellsA = gm.cells?.A ?? [];
  const cellsB = gm.cells?.B ?? [];
  const scores = (cellsA.length ? cellsA : cellsB).map((c) => c.score);
  const find = (arr: typeof cellsA, sc: string) => arr.find((c) => c.score === sc) ?? null;
  return (
    <div className="space-y-3" data-testid="score-calibration">
      {gaps.length ? (
        <div>
          <h4 className="mb-1 text-sm font-semibold text-ink">En olası skor: ortalama olasılık − tutma oranı</h4>
          <ul className="space-y-1 text-sm">
            {gaps.map((r) => {
              const g = r.top1_gap!;
              const sig = isSig({ ci: g.ci });
              const txt = sig ? (isNum(g.diff) && g.diff > 0 ? "aşırı güvenli" : "temkinli") : "anlamlı sapma yok";
              return (
                <li key={r.model} className="flex flex-wrap items-center gap-x-2 gap-y-1">
                  <Swatch color={MODEL_COLOR[r.model] ?? "#94a3b8"} />
                  <span className="font-medium text-ink">{modelName(r.model)}</span>
                  <span className="tabular text-ink-2">
                    {ptDiff(g.diff)} (%95 GA {g.ci ? `${ptDiff(g.ci[0])} … ${ptDiff(g.ci[1])}` : DASH})
                  </span>
                  <Badge tone={sig ? "warn" : "neutral"}>{txt}</Badge>
                </li>
              );
            })}
          </ul>
        </div>
      ) : null}
      {scores.length ? (
        <div>
          <h4 className="mb-1 text-sm font-semibold text-ink">Tekil skor kalibrasyonu</h4>
          <TableScroll label="Tekil skor kalibrasyonu">
            <table className="data-table">
              <thead>
                <tr>
                  <th scope="col">Skor</th>
                  <th scope="col" className="num">
                    Gözlenen
                  </th>
                  <th scope="col" className="num">
                    Model A
                  </th>
                  <th scope="col" className="num">
                    Model B
                  </th>
                </tr>
              </thead>
              <tbody>
                {scores.map((sc) => {
                  const a = find(cellsA, sc);
                  const b = find(cellsB, sc);
                  const obs = a?.obs ?? b?.obs ?? null;
                  const cellTd = (c: typeof a) => {
                    const sig = c ? isSig({ ci: c.ci }) : false;
                    return (
                      <td className="num">
                        {c ? pct(c.mean_pred, 1) : DASH}
                        {c ? (
                          <span className={cx("ml-1 text-[0.7rem]", sig ? "text-warn" : "text-ink-3")}>
                            ({ptDiff(c.diff)}
                            {sig ? "*" : ""})
                          </span>
                        ) : null}
                      </td>
                    );
                  };
                  return (
                    <tr key={sc}>
                      <th scope="row" className="font-medium">
                        {sc}
                      </th>
                      <td className="num">{pct(obs, 1)}</td>
                      {cellTd(a)}
                      {cellTd(b)}
                    </tr>
                  );
                })}
              </tbody>
            </table>
          </TableScroll>
          <p className="mt-1 text-xs text-ink-3">
            {gm.cells_note ?? "Tahmin − gözlenen farkı."} * %95 GA sıfırı dışlıyor (çoklu test düzeltmesiz; betimleyici).
          </p>
        </div>
      ) : null}
    </div>
  );
}
