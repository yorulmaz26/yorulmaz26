"use client";

import { useMemo, useState } from "react";
import { CategoryBarChart, ReliabilityChart } from "@/components/charts";
import { PatternCard } from "@/components/match/ModelBTab";
import {
  Badge,
  Card,
  EmptyState,
  ErrorState,
  LoadingCards,
  PageHeader,
  Segmented,
  Stat,
  Swatch,
  TableScroll,
} from "@/components/ui";
import { getResearch } from "@/lib/api";
import { FALLBACK_SERIES, OUTCOME_COLOR } from "@/lib/colors";
import { DASH, anyValue, dateShort, dateTime, int, isNum, num, pval, resultLabel } from "@/lib/format";
import type { AnalysisMode, Pattern, ResearchAnalysis, ResearchChart, ResearchSummary } from "@/lib/types";
import { useResource } from "@/lib/useResource";

export default function ResearchPage() {
  const [mode, setMode] = useState<AnalysisMode>("early");
  const res = useResource(`research:${mode}`, (src) => getResearch(src, mode));
  return (
    <div>
      <PageHeader
        title="Oran örüntüleri araştırması"
        subtitle="Tarihsel Bahis Oranları Araştırma Motoru (Model B'nin alt bileşeni): B1–B9 analizleri, çoklu test denetimi ve bağımsız doğrulama."
        actions={
          <Segmented<AnalysisMode>
            label="Araştırma modu"
            value={mode}
            onChange={setMode}
            options={[
              { value: "early", label: "Erken oranlar" },
              { value: "closing", label: "Kapanış oranları" },
            ]}
          />
        }
      />
      {res.error ? <ErrorState error={res.error} title="Araştırma özeti alınamadı" onRetry={res.reload} /> : null}
      {res.loading ? <LoadingCards count={4} height="h-40" /> : null}
      {res.data ? <ResearchView data={res.data} /> : null}
    </div>
  );
}

function ResearchView({ data }: { data: ResearchSummary }) {
  const mt = data.multiple_testing;
  return (
    <div className="space-y-4">
      <div className="flex flex-wrap items-center gap-2">
        {data.run_id != null ? <Badge>Çalıştırma #{data.run_id}</Badge> : null}
        <Badge>Oluşturulma: {dateTime(data.created_at)}</Badge>
        {data.periods?.discovery ? (
          <Badge tone="info">
            Keşif: {dateShort(data.periods.discovery[0])} – {dateShort(data.periods.discovery[1])}
          </Badge>
        ) : null}
        {data.periods?.holdout ? (
          <Badge tone="accent">
            Bağımsız doğrulama: {dateShort(data.periods.holdout[0])} – {dateShort(data.periods.holdout[1])}
          </Badge>
        ) : null}
      </div>

      <Card
        title="Çoklu test özeti"
        subtitle={`Keşif penceresindeki tüm testlere ${mt?.method ?? "Benjamini–Hochberg"} FDR düzeltmesi uygulanır (α = ${num(mt?.alpha, 2)}); anlamlı bulunanlar sonraki dönemde bağımsız olarak sınanır.`}
      >
        {mt ? (
          <>
            <div className="grid grid-cols-2 gap-2 sm:grid-cols-3 lg:grid-cols-4">
              <Stat label="Yapılan test" value={int(mt.n_tests)} hint={isNum(mt.min_n) ? `n ≥ ${int(mt.min_n)} hücreler` : undefined} />
              <Stat label="BH sonrası anlamlı" value={int(mt.n_significant_discovery)} />
              <Stat label="Bonferroni / Holm sonrası" value={`${int(mt.n_significant_bonferroni)} / ${int(mt.n_significant_holm)}`} />
              <Stat label="Beklenen yanlış keşif" value={num(mt.expected_false_discoveries, 2)} hint="anlamlılar × α" />
              <Stat
                label="Doğrulanan"
                value={int(mt.n_validated)}
                hint={mt.holdout_corrected === false ? "bağımsız dönemde, düzeltmesiz ölçüt" : "bağımsız dönemde"}
              />
              <Stat label="Doğrulanamayan" value={int(mt.n_failed_validation)} />
              {isNum(mt.n_insufficient) ? <Stat label="Yetersiz örnek" value={int(mt.n_insufficient)} /> : null}
            </div>
            {mt.by_outcome && Object.keys(mt.by_outcome).length ? (
              <TableScroll label="Sonuca göre test sayıları" className="mt-3">
                <table className="data-table">
                  <thead>
                    <tr>
                      <th scope="col">Sonuç</th>
                      <th scope="col" className="num">
                        Test
                      </th>
                      <th scope="col" className="num">
                        BH sonrası anlamlı
                      </th>
                      <th scope="col" className="num">
                        Doğrulanan
                      </th>
                    </tr>
                  </thead>
                  <tbody>
                    {Object.entries(mt.by_outcome).map(([o, r]) => (
                      <tr key={o}>
                        <th scope="row" className="!bg-transparent font-medium text-ink">
                          {resultLabel(o)}
                        </th>
                        <td className="num">{int(r.tested)}</td>
                        <td className="num">{int(r.significant)}</td>
                        <td className="num">{int(r.validated)}</td>
                      </tr>
                    ))}
                  </tbody>
                </table>
              </TableScroll>
            ) : null}
          </>
        ) : (
          <EmptyState title="Çoklu test özeti yok" />
        )}
      </Card>

      {mt && isNum(mt.n_holdout_tested) && mt.n_holdout_tested > 0 ? (
        <Card
          title="Bağımsız doğrulama (holdout) ve şans beklentisi"
          subtitle="Holdout aşaması da çoklu testtir: taşınan her aday ayrı bir testtir."
        >
          <div className="grid grid-cols-2 gap-2 sm:grid-cols-3 lg:grid-cols-6" data-testid="holdout-chance">
            <Stat label="Holdout'a taşınan" value={int(mt.n_holdout_tested)} />
            <Stat label="Düzeltmesiz p < 0,05" value={int(mt.n_holdout_p05)} />
            <Stat label="Şans beklentisi" value={num(mt.expected_chance_holdout, 1)} hint="taşınan × 0,05" />
            <Stat label="BH sonrası geçen" value={int(mt.n_holdout_bh)} hint={`en küçük q ${num(mt.min_holdout_q, 2)}`} />
            <Stat
              label="Aynı yönde etki"
              value={int(mt.holdout_same_direction)}
              hint={isNum(mt.holdout_same_direction) ? `%${num((100 * mt.holdout_same_direction) / mt.n_holdout_tested, 0)}` : undefined}
            />
            <Stat label="Holdout p medyanı" value={num(mt.holdout_median_p, 2)} />
          </div>
          {mt.holdout_corrected === false ? (
            <p className="mt-3 rounded-lg border border-warn/40 bg-warn/10 px-3 py-2 text-sm text-ink-2">
              Bu dosyadaki &ldquo;Doğrulandı&rdquo; durumları holdout aşamasında çoklu test düzeltmesi yapılmadan verildi
              (her aday için ayrı ayrı p &lt; 0,05). Holdout&apos;ta p &lt; 0,05 veren aday sayısı ({int(mt.n_holdout_p05)}) hiçbir
              gerçek etki olmasa beklenecek sayıya ({num(mt.expected_chance_holdout, 1)}) yakındır ve BH düzeltmesiyle
              holdout&apos;u geçen örüntü sayısı {int(mt.n_holdout_bh)}&apos;dır. Bu nedenle bu örüntüler şans düzeyinden ayırt
              edilemez. Araştırma yeniden çalıştırıldığında holdout aşamasında BH düzeltmesi uygulanır.
            </p>
          ) : null}
        </Card>
      ) : null}

      {data.null_check?.length ? (
        <Card
          title="Sıfır hipotezi denetimi"
          subtitle="Aynı tarama, gerçek bir ilişki içermeyen (ya da yalnızca kalibrasyonu koruyan) yapay sonuçlarla tekrarlandı."
        >
          <TableScroll label="Sıfır hipotezi denetimi">
            <table className="data-table" data-testid="null-check">
              <thead>
                <tr>
                  <th scope="col">Veri</th>
                  <th scope="col" className="num">
                    BH sonrası anlamlı
                  </th>
                  <th scope="col" className="num">
                    Bonferroni
                  </th>
                  <th scope="col" className="num">
                    Doğrulanan
                  </th>
                  <th scope="col" className="num">
                    Olasılık boyutu içermeyen: anlamlı / doğrulanan
                  </th>
                </tr>
              </thead>
              <tbody>
                <tr>
                  <th scope="row" className="!bg-transparent font-medium text-ink">
                    Gerçek sonuçlar
                  </th>
                  <td className="num">{int(mt?.n_significant_discovery)}</td>
                  <td className="num">{int(mt?.n_significant_bonferroni)}</td>
                  <td className="num">{int(mt?.n_validated)}</td>
                  <td className="num">{DASH}</td>
                </tr>
                {data.null_check.map((nc) => (
                  <tr key={nc.kind}>
                    <th scope="row" className="!bg-transparent align-top font-normal text-ink-2">
                      <span className="font-medium text-ink">{nc.kind === "resample" ? "Yeniden örnekleme" : nc.kind === "shuffle" ? "Karıştırma" : nc.kind}</span>{" "}
                      {nc.is_strict_null ? <Badge tone="ok">kesin sıfır</Badge> : <Badge tone="warn">kesin sıfır değil</Badge>}
                      <span className="mt-0.5 block whitespace-normal text-xs text-ink-3">{nc.label}</span>
                    </th>
                    <td className="num align-top">{int(nc.n_significant_discovery)}</td>
                    <td className="num align-top">{int(nc.n_significant_bonferroni)}</td>
                    <td className="num align-top">{int(nc.n_validated)}</td>
                    <td className="num align-top">
                      {int(nc.n_significant_non_probability)} / {int(nc.n_validated_non_probability)}
                    </td>
                  </tr>
                ))}
              </tbody>
            </table>
          </TableScroll>
          <p className="mt-2 text-xs text-ink-3">
            Yeniden örnekleme kesin sıfırdır; keşifte hiçbir aday anlamlı çıkmadığında holdout aşaması bu denetimle hiç
            sınanmamış olur. Karıştırma, olasılığa bağlı gerçek kalibrasyonu (favori–sürpriz yanlılığı) koruduğu için kesin
            sıfır değildir: orada doğrulanan örüntüler, gerçek veride doğrulanan olasılık boyutlu örüntülerin bir kısmının
            bilinen kalibrasyon etkisi olabileceğini gösterir.
          </p>
        </Card>
      ) : null}

      {data.notes?.length ? (
        <Card title="Notlar">
          <ul className="list-disc space-y-1 pl-5 text-sm text-ink-2">
            {data.notes.map((n, i) => (
              <li key={i}>{n}</li>
            ))}
          </ul>
        </Card>
      ) : null}

      <Card
        title="Marj arındırma yöntemleri"
        subtitle="Geçmiş veride log-loss ile karşılaştırılır. Bu tablo tüm dönem için tek bir referans şirketle yapılan karşılaştırmadır; maç analizlerinde şirket ve yöntem her katman için yalnızca o katmandan önceki veriyle ayrıca seçilir (aşağıdaki katman tablosu)."
      >
        {data.margin_methods?.length ? (
          <TableScroll label="Marj yöntemleri">
            <table className="data-table">
              <thead>
                <tr>
                  <th scope="col">Yöntem</th>
                  <th scope="col" className="num">
                    Log Loss
                  </th>
                  <th scope="col" className="num">
                    n
                  </th>
                  <th scope="col">Seçim</th>
                </tr>
              </thead>
              <tbody>
                {data.margin_methods.map((m) => (
                  <tr key={m.method}>
                    <th scope="row" className="!bg-transparent font-medium text-ink">
                      {m.label}
                    </th>
                    <td className="num">{num(m.logloss, 4)}</td>
                    <td className="num">{int(m.n)}</td>
                    <td>{m.chosen ? <Badge tone="ok">✓ Seçilen</Badge> : <span className="text-ink-3">{DASH}</span>}</td>
                  </tr>
                ))}
              </tbody>
            </table>
          </TableScroll>
        ) : (
          <EmptyState title="Yöntem karşılaştırması yok" />
        )}
        {data.market_selection ? (
          <p className="mt-2 text-xs text-ink-3">
            Tüm dönem referansı: {data.market_selection.bookmaker_name ?? data.market_selection.bookmaker} ·{" "}
            {data.market_selection.method_label ?? data.market_selection.method}
            {data.market_selection.criterion ? ` (${data.market_selection.criterion})` : ""}.
          </p>
        ) : null}
        {data.market_by_fold?.length ? (
          <details className="mt-3 rounded-lg border border-line">
            <summary className="cursor-pointer px-3 py-2 text-sm text-ink-2 hover:text-ink">
              Katman (sezon) bazında seçilen şirket ve yöntem ({data.market_by_fold.length})
            </summary>
            <TableScroll label="Katman bazında piyasa seçimi" className="m-2 mt-0">
              <table className="data-table" data-testid="market-by-fold">
                <thead>
                  <tr>
                    <th scope="col">Sezon</th>
                    <th scope="col">Şirket</th>
                    <th scope="col">Yöntem</th>
                    <th scope="col" className="num">
                      Seçimde kullanılan geçmiş maç
                    </th>
                  </tr>
                </thead>
                <tbody>
                  {data.market_by_fold.map((r) => (
                    <tr key={r.fold}>
                      <td>{r.season}</td>
                      <td>
                        {r.bookmaker_name ?? r.bookmaker}
                        {r.default ? <span className="text-ink-3"> (varsayılan)</span> : null}
                      </td>
                      <td>{r.method_label ?? r.method}</td>
                      <td className="num">{int(r.n_history)}</td>
                    </tr>
                  ))}
                </tbody>
              </table>
            </TableScroll>
          </details>
        ) : null}
      </Card>

      <section aria-labelledby="analizler" className="space-y-4">
        <h2 id="analizler" className="pt-2 text-lg font-semibold text-ink">
          Analizler (B1–B9)
        </h2>
        {data.analyses?.length ? (
          data.analyses.map((a) => <AnalysisCard key={a.code} a={a} />)
        ) : (
          <EmptyState title="Analiz sonucu yok" />
        )}
      </section>

      <PatternExplorer patterns={data.patterns ?? []} />
    </div>
  );
}

function seriesColor(name: string, i: number): string {
  const n = name.toLocaleLowerCase("tr-TR");
  if (["ev", "ev sahibi", "1", "home", "h"].includes(n)) return OUTCOME_COLOR.home;
  if (["beraberlik", "x", "draw", "d"].includes(n)) return OUTCOME_COLOR.draw;
  if (["deplasman", "2", "away", "a"].includes(n)) return OUTCOME_COLOR.away;
  return FALLBACK_SERIES[i % FALLBACK_SERIES.length];
}

function ResearchChartView({ chart, title }: { chart: ResearchChart; title: string }) {
  const series = (chart.series ?? []).slice(0, 8);
  if (!series.length) return null;
  const numericX = series.every((s) => (s.points ?? []).every((p) => typeof p.x === "number"));
  const allVals = series.flatMap((s) => (s.points ?? []).flatMap((p) => [p.x, p.y, p.lo, p.hi])).filter(isNum) as number[];
  const unit = allVals.every((v) => v >= 0 && v <= 1);
  if (numericX) {
    return (
      <div>
        <ReliabilityChart
          ariaLabel={`${title} grafiği`}
          diagonal={chart.type === "calibration"}
          unitPct={unit}
          xLabel={chart.x_label ?? (chart.type === "calibration" ? "Marjsız piyasa olasılığı" : "x")}
          yLabel={chart.y_label ?? (chart.type === "calibration" ? "Gözlenen sıklık" : "y")}
          series={series.map((s, i) => ({
            key: s.name || String(i),
            name: s.name,
            color: seriesColor(s.name, i),
            points: (s.points ?? []).map((p) => ({ x: p.x as number, y: p.y, lo: p.lo, hi: p.hi, n: p.n })),
          }))}
        />
        {series.length > 1 ? (
          <ul className="mt-1 flex flex-wrap gap-x-4 gap-y-1 text-xs text-ink-2" aria-label="Gösterge">
            {series.map((s, i) => (
              <li key={s.name} className="inline-flex items-center gap-1.5">
                <Swatch color={seriesColor(s.name, i)} shape="line" />
                {s.name}
              </li>
            ))}
          </ul>
        ) : null}
      </div>
    );
  }
  const cats: string[] = [];
  series.forEach((s) => (s.points ?? []).forEach((p) => !cats.includes(String(p.x)) && cats.push(String(p.x))));
  return (
    <CategoryBarChart
      ariaLabel={`${title} grafiği`}
      categories={cats.slice(0, 30)}
      formatV={(v) => (unit ? `%${num(v * 100, 1)}` : num(v, 3))}
      series={series.map((s, i) => ({
        key: s.name || String(i),
        name: s.name,
        color: seriesColor(s.name, i),
        values: cats.slice(0, 30).map((c) => {
          const p = (s.points ?? []).find((q) => String(q.x) === c);
          return { v: p?.y ?? null, lo: p?.lo, hi: p?.hi };
        }),
      }))}
    />
  );
}

function AnalysisCard({ a }: { a: ResearchAnalysis }) {
  const [showAll, setShowAll] = useState(false);
  const rows = a.table?.rows ?? [];
  const cols = a.table?.columns ?? [];
  const visible = showAll ? rows : rows.slice(0, 25);
  return (
    <Card
      id={`analiz-${a.code}`}
      title={
        <span className="flex flex-wrap items-center gap-2">
          <Badge tone="accent">{a.code}</Badge>
          {a.title}
        </span>
      }
    >
      <div className="space-y-4">
        {a.question || a.method ? (
          <dl className="grid gap-2 text-sm md:grid-cols-2">
            {a.question ? (
              <div>
                <dt className="text-xs text-ink-3">Soru</dt>
                <dd className="text-ink">{a.question}</dd>
              </div>
            ) : null}
            {a.method ? (
              <div>
                <dt className="text-xs text-ink-3">Yöntem</dt>
                <dd className="text-ink-2">{a.method}</dd>
              </div>
            ) : null}
          </dl>
        ) : null}

        {a.finding ? (
          <div className="rounded-lg border border-accent/30 bg-accent/10 px-3 py-2 text-sm text-ink">
            <span className="font-semibold">Bulgu: </span>
            {a.finding}
          </div>
        ) : null}

        <div className="grid gap-4 xl:grid-cols-2">
          {a.chart?.series?.length ? (
            <div className="min-w-0">
              <ResearchChartView chart={a.chart} title={`${a.code} ${a.title}`} />
            </div>
          ) : null}
          {cols.length && rows.length ? (
            <div className="min-w-0">
              <TableScroll label={`${a.code} tablosu`} className="max-h-[26rem] overflow-y-auto">
                <table className="data-table">
                  <thead>
                    <tr>
                      {cols.map((c) => (
                        <th key={c.key} scope="col">
                          {c.label}
                        </th>
                      ))}
                    </tr>
                  </thead>
                  <tbody>
                    {visible.map((r, i) => (
                      <tr key={i}>
                        {cols.map((c) => {
                          const v = r[c.key];
                          return (
                            <td key={c.key} className={typeof v === "number" ? "num" : undefined}>
                              {anyValue(v, 3)}
                            </td>
                          );
                        })}
                      </tr>
                    ))}
                  </tbody>
                </table>
              </TableScroll>
              {rows.length > 25 ? (
                <button
                  type="button"
                  onClick={() => setShowAll((v) => !v)}
                  className="mt-2 rounded-md border border-line-strong px-3 py-1.5 text-xs text-ink hover:bg-surface-3"
                >
                  {showAll ? "Daha az göster" : `Tüm satırlar (${rows.length})`}
                </button>
              ) : null}
            </div>
          ) : (
            <p className="text-sm text-ink-3">Tablo yok.</p>
          )}
        </div>

        {a.tests?.length ? (
          <div>
            <h3 className="mb-2 text-sm font-semibold text-ink">İstatistiksel testler</h3>
            <TableScroll label={`${a.code} testleri`}>
              <table className="data-table">
                <thead>
                  <tr>
                    <th scope="col">Test</th>
                    <th scope="col" className="num">
                      İstatistik
                    </th>
                    <th scope="col" className="num">
                      p
                    </th>
                    <th scope="col" className="num">
                      q
                    </th>
                    <th scope="col">Not</th>
                  </tr>
                </thead>
                <tbody>
                  {a.tests.map((t, i) => (
                    <tr key={i}>
                      <td>{t.name}</td>
                      <td className="num">{num(t.statistic, 3)}</td>
                      <td className="num">{pval(t.p_value)}</td>
                      <td className="num">{pval(t.q_value)}</td>
                      <td className="text-ink-2">{t.note ?? (isNum(t.df) ? `sd = ${t.df}` : DASH)}</td>
                    </tr>
                  ))}
                </tbody>
              </table>
            </TableScroll>
          </div>
        ) : null}
      </div>
    </Card>
  );
}

const STATUS_OPTS = [
  { value: "all", label: "Tümü" },
  { value: "dogrulandi", label: "Doğrulandı" },
  { value: "dogrulanamadi", label: "Doğrulanamadı" },
  { value: "yetersiz_ornek", label: "Yetersiz örnek" },
  { value: "anlamsiz", label: "Anlamsız" },
];

function PatternExplorer({ patterns }: { patterns: Pattern[] }) {
  const [status, setStatus] = useState("all");
  const [outcome, setOutcome] = useState("all");
  const [q, setQ] = useState("");
  const [limit, setLimit] = useState(30);
  const outcomes = useMemo(() => [...new Set(patterns.map((p) => p.outcome).filter(Boolean))], [patterns]);
  const counts = useMemo(() => {
    const c: Record<string, number> = {};
    patterns.forEach((p) => (c[p.status] = (c[p.status] ?? 0) + 1));
    return c;
  }, [patterns]);
  const filtered = useMemo(() => {
    const s = q.trim().toLocaleLowerCase("tr-TR");
    return patterns.filter(
      (p) =>
        (status === "all" || p.status === status) &&
        (outcome === "all" || p.outcome === outcome) &&
        (!s || p.description.toLocaleLowerCase("tr-TR").includes(s) || p.key.toLocaleLowerCase("tr-TR").includes(s)),
    );
  }, [patterns, status, outcome, q]);

  return (
    <Card
      title="Örüntü listesi"
      subtitle="Yalnızca çoklu test düzeltmesinden ve bağımsız doğrulamadan geçen (Doğrulandı) örüntüler Model B'ye girer."
    >
      {patterns.length ? (
        <div className="space-y-3">
          <div className="flex flex-wrap items-end gap-3">
            <div>
              <label htmlFor="oruntu-durum" className="mb-1 block text-xs font-medium text-ink-2">
                Durum
              </label>
              <select
                id="oruntu-durum"
                value={status}
                onChange={(e) => {
                  setStatus(e.target.value);
                  setLimit(30);
                }}
                className="rounded-lg border border-line bg-bg px-3 py-2 text-sm text-ink"
              >
                {STATUS_OPTS.map((o) => (
                  <option key={o.value} value={o.value}>
                    {o.label}
                    {o.value === "all" ? ` (${patterns.length})` : ` (${counts[o.value] ?? 0})`}
                  </option>
                ))}
              </select>
            </div>
            <div>
              <label htmlFor="oruntu-sonuc" className="mb-1 block text-xs font-medium text-ink-2">
                Sonuç
              </label>
              <select
                id="oruntu-sonuc"
                value={outcome}
                onChange={(e) => {
                  setOutcome(e.target.value);
                  setLimit(30);
                }}
                className="rounded-lg border border-line bg-bg px-3 py-2 text-sm text-ink"
              >
                <option value="all">Tümü</option>
                {outcomes.map((o) => (
                  <option key={o} value={o}>
                    {resultLabel(o)}
                  </option>
                ))}
              </select>
            </div>
            <div className="min-w-0 flex-1 basis-48">
              <label htmlFor="oruntu-ara" className="mb-1 block text-xs font-medium text-ink-2">
                Ara
              </label>
              <input
                id="oruntu-ara"
                type="search"
                value={q}
                onChange={(e) => setQ(e.target.value)}
                placeholder="Açıklamada ara…"
                className="w-full rounded-lg border border-line bg-bg px-3 py-2 text-sm text-ink placeholder:text-ink-3"
              />
            </div>
          </div>
          <p className="text-xs text-ink-3" aria-live="polite">
            {filtered.length} örüntü gösteriliyor.
          </p>
          {filtered.length ? (
            <ul className="space-y-2">
              {filtered.slice(0, limit).map((p) => (
                <PatternCard key={p.key} p={p} showApplies={false} />
              ))}
            </ul>
          ) : (
            <EmptyState title="Filtreyle eşleşen örüntü yok" />
          )}
          {filtered.length > limit ? (
            <button
              type="button"
              onClick={() => setLimit((l) => l + 30)}
              className="rounded-md border border-line-strong px-3 py-1.5 text-xs text-ink hover:bg-surface-3"
            >
              Daha fazla göster ({filtered.length - limit} kaldı)
            </button>
          ) : null}
        </div>
      ) : (
        <EmptyState title="Örüntü yok">Bu araştırma çalıştırmasında raporlanan örüntü bulunmuyor.</EmptyState>
      )}
    </Card>
  );
}
