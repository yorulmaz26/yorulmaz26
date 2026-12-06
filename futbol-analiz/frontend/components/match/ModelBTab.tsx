"use client";

import { useMemo, useState } from "react";
import { CHART, OUTCOME_COLOR, SOURCE_COLOR } from "@/lib/colors";
import {
  DASH,
  anyValue,
  dateShort,
  dateTime,
  int,
  isNum,
  num,
  odds,
  pct,
  phaseLabel,
  resultLabel,
  spct,
  timeTR,
} from "@/lib/format";
import type { Analysis, BookmakerQuote, ModelB, Pattern, SimilarMatch } from "@/lib/types";
import { CategoryLineChart, MeterBar, PairedDistBars, ProbBars, ProbStackBar } from "../charts";
import { Badge, Card, EmptyState, KeyValues, Note, PatternStatusBadge, Segmented, Swatch, TableScroll, cx } from "../ui";
import { MarketsCard, ScoresCard } from "./shared";

const OUT = ["home", "draw", "away"] as const;
const SHORT: Record<string, string> = { home: "1", draw: "X", away: "2" };

export function ModelBTab({ analysis }: { analysis: Analysis }) {
  const B = analysis.model_b;
  const m = analysis.match;
  if (!B) {
    return (
      <div className="space-y-4" data-testid="model-b-tab">
        <section role="note" className="rounded-xl border border-warn/40 bg-warn/10 p-4" data-testid="model-b-unavailable">
          <h2 className="text-[0.95rem] font-semibold text-ink">Model B bu maç için hesaplanamadı</h2>
          <p className="mt-1 text-sm text-ink-2">
            {analysis.model_b_unavailable_reason ?? "Neden bildirilmedi."}
          </p>
          <p className="mt-2 text-xs text-ink-3">
            Model B piyasa oranlarına dayanır; oran verisi olmayan maçlarda yalnızca Model A sonuçları gösterilir.
          </p>
        </section>
      </div>
    );
  }
  const homeName = m?.home?.name ?? "Ev sahibi";
  const awayName = m?.away?.name ?? "Deplasman";

  return (
    <div className="space-y-4" data-testid="model-b-tab">
      <p className="text-sm text-ink-2">
        Model B; Model A olasılıklarını, marjdan arındırılmış piyasa olasılıklarını, benzer tarihsel maçların sonuç dağılımını ve
        doğrulanmış oran örüntülerini geçmişteki örneklem dışı tahminlerden öğrenilmiş ağırlıklarla birleştirir.
      </p>

      <div className="grid gap-4 md:grid-cols-2">
        <Card title="1/X/2 olasılıkları" subtitle="Öğrenilmiş birleştirici çıktısı">
          <ProbBars probs={B.probs} />
        </Card>
        <MarketsCard markets={B.markets} expectedGoals={B.expected_goals} note="KG için piyasa oranı yoktur." />
      </div>

      <ScoresCard matrix={B.score_matrix} scores={B.top_scores} homeName={homeName} awayName={awayName} />

      <SourcesCard B={B} />
      <MarketCard B={B} />
      <OddsHistoryCard B={B} />
      <SimilarCard B={B} />
      <ClusterCard B={B} />
      <PatternsCard patterns={B.patterns ?? []} />

      <Card title="Açıklama">
        {B.explanation?.length ? (
          <ul className="list-disc space-y-1.5 pl-5 text-sm text-ink-2">
            {B.explanation.map((e, i) => (
              <li key={i}>{e}</li>
            ))}
          </ul>
        ) : (
          <EmptyState title="Açıklama yok" />
        )}
      </Card>
    </div>
  );
}

// ---------------- Kaynaklar ----------------

function SourcesCard({ B }: { B: ModelB }) {
  const sources = B.sources ?? [];
  const maxW = Math.max(0.0001, ...sources.map((s) => (isNum(s.weight) ? Math.abs(s.weight) : 0)));
  return (
    <Card title="Kaynaklar ve öğrenilmiş ağırlıklar" subtitle="Ağırlıklar elle verilmez; geçmiş verideki örneklem dışı tahminlerden öğrenilir ve sıfır çıkabilir">
      {sources.length ? (
        <div className="grid gap-5 lg:grid-cols-[minmax(0,1fr)_minmax(0,1.2fr)]">
          <div>
            <h3 className="mb-2 text-sm font-semibold text-ink">Birleştirici ağırlıkları</h3>
            <ul className="space-y-2.5">
              {sources.map((s) => (
                <li key={s.key}>
                  <div className="mb-1 flex items-center gap-1.5 text-sm text-ink">
                    <Swatch color={SOURCE_COLOR[s.key] ?? "#94a3b8"} />
                    <span className="min-w-0 truncate">{s.label}</span>
                    {isNum(s.n_active) ? <span className="text-xs text-ink-3">· {s.n_active} etkin örüntü</span> : null}
                  </div>
                  <MeterBar
                    value={isNum(s.weight) ? Math.abs(s.weight) : null}
                    max={Math.max(maxW, 1)}
                    color={SOURCE_COLOR[s.key] ?? "#94a3b8"}
                    label={`${s.label} ağırlığı`}
                    valueText={isNum(s.weight) ? pct(s.weight) : DASH}
                  />
                </li>
              ))}
            </ul>
          </div>
          <div className="min-w-0">
            <h3 className="mb-2 text-sm font-semibold text-ink">Kaynakların 1/X/2 olasılıkları</h3>
            <TableScroll label="Model B kaynaklarının olasılıkları">
              <table className="data-table">
                <thead>
                  <tr>
                    <th scope="col">Kaynak</th>
                    {OUT.map((o) => (
                      <th key={o} scope="col" className="num">
                        <span className="inline-flex items-center gap-1">
                          <Swatch color={OUTCOME_COLOR[o]} />
                          {SHORT[o]}
                        </span>
                      </th>
                    ))}
                  </tr>
                </thead>
                <tbody>
                  {sources.map((s) => (
                    <tr key={s.key}>
                      <th scope="row" className="font-medium">
                        {s.label}
                      </th>
                      {OUT.map((o) => (
                        <td key={o} className="num">
                          {s.probs ? pct(s.probs[o]) : DASH}
                        </td>
                      ))}
                    </tr>
                  ))}
                  <tr>
                    <th scope="row" className="font-semibold">
                      Model B (birleşik)
                    </th>
                    {OUT.map((o) => (
                      <td key={o} className="num font-semibold">
                        {pct(B.probs?.[o])}
                      </td>
                    ))}
                  </tr>
                </tbody>
              </table>
            </TableScroll>
            <p className="mt-1.5 text-xs text-ink-3">&ldquo;—&rdquo;: kaynak doğrudan olasılık vermez (örüntüler sapma terimi olarak girer).</p>
          </div>
        </div>
      ) : (
        <EmptyState title="Kaynak bilgisi yok" />
      )}
      <div className="mt-4">
        <KeyValues
          items={[
            { k: "Birleştirici", v: B.combiner?.method ?? DASH },
            { k: "Eğitim dönemi", v: B.combiner?.trained_on ?? DASH },
            { k: "Eğitim örneği", v: int(B.combiner?.n_train) },
          ]}
        />
        {B.combiner?.note ? <p className="mt-2 text-xs text-ink-3">{B.combiner.note}</p> : null}
      </div>
    </Card>
  );
}

// ---------------- Piyasa ----------------

function MarketCard({ B }: { B: ModelB }) {
  const mk = B.market;
  const [phaseFilter, setPhaseFilter] = useState<string>("all");
  const books: BookmakerQuote[] = mk?.bookmakers ?? [];
  const phases = useMemo(() => [...new Set(books.map((b) => b.phase).filter(Boolean))], [books]);
  const shown = phaseFilter === "all" ? books : books.filter((b) => b.phase === phaseFilter);
  if (!mk) {
    return (
      <Card title="Piyasa">
        <EmptyState title="Piyasa verisi yok" />
      </Card>
    );
  }
  const c = mk.consensus;
  return (
    <Card
      title="Piyasa"
      subtitle={`Oran aşaması: ${phaseLabel(mk.phase)}. Marj = Σ(1/oran) − 1; marjsız olasılıklar seçilen yöntemle arındırılır.`}
    >
      <div className="grid gap-4 md:grid-cols-[minmax(0,1fr)_minmax(0,1fr)]">
        <div className="space-y-2">
          <h3 className="text-sm font-semibold text-ink">Konsensüs (marjsız)</h3>
          {c ? (
            <>
              <ProbStackBar probs={c.probs} label="Marjsız piyasa olasılıkları" />
              <div className="grid grid-cols-3 gap-2 text-center text-sm">
                {OUT.map((o) => (
                  <div key={o} className="rounded-lg border border-line bg-surface-2 py-1.5">
                    <div className="text-xs text-ink-3">{SHORT[o]}</div>
                    <div className="font-semibold text-ink">{pct(c.probs?.[o])}</div>
                  </div>
                ))}
              </div>
              <KeyValues
                items={[
                  { k: "Kaynak", v: c.bookmaker ?? DASH },
                  { k: "Yöntem", v: c.method_label ?? c.method ?? DASH },
                  { k: "Marj", v: pct(c.overround, 2) },
                ]}
              />
            </>
          ) : (
            <EmptyState title="Konsensüs yok" />
          )}
        </div>
        <div className="space-y-3">
          <div>
            <h3 className="mb-1.5 text-sm font-semibold text-ink">Alt/Üst 2.5 piyasası</h3>
            {mk.ou25 && (mk.ou25.odds || mk.ou25.probs) ? (
              <div className="grid grid-cols-2 gap-2 text-sm">
                <div className="rounded-lg border border-line bg-surface-2 p-2">
                  <div className="text-xs text-ink-3">Üst 2.5</div>
                  <div className="font-semibold text-ink">{odds(mk.ou25.odds?.over)}</div>
                  <div className="text-xs text-ink-2">marjsız {pct(mk.ou25.probs?.over)}</div>
                </div>
                <div className="rounded-lg border border-line bg-surface-2 p-2">
                  <div className="text-xs text-ink-3">Alt 2.5</div>
                  <div className="font-semibold text-ink">{odds(mk.ou25.odds?.under)}</div>
                  <div className="text-xs text-ink-2">marjsız {pct(mk.ou25.probs?.under)}</div>
                </div>
                {mk.ou25.bookmaker ? <p className="col-span-2 text-xs text-ink-3">Kaynak: {mk.ou25.bookmaker}</p> : null}
              </div>
            ) : (
              <p className="text-sm text-ink-3">Alt/Üst 2.5 oranı yok.</p>
            )}
          </div>
          <div>
            <h3 className="mb-1.5 text-sm font-semibold text-ink">Oran profili</h3>
            {mk.profile?.length ? (
              <dl className="grid grid-cols-[minmax(0,1fr)_auto] gap-x-3 gap-y-1 text-sm">
                {mk.profile.map((p) => (
                  <div key={p.key} className="contents">
                    <dt className="text-ink-2">{p.label}</dt>
                    <dd className="tabular text-right text-ink">{anyValue(p.value, 3)}</dd>
                  </div>
                ))}
              </dl>
            ) : (
              <p className="text-sm text-ink-3">Profil bilgisi yok.</p>
            )}
          </div>
        </div>
      </div>

      <div className="mt-5">
        <div className="mb-2 flex flex-wrap items-center justify-between gap-2">
          <h3 className="text-sm font-semibold text-ink">Şirket bazında oranlar</h3>
          {phases.length > 1 ? (
            <Segmented
              size="sm"
              label="Oran aşaması filtresi"
              value={phaseFilter}
              onChange={setPhaseFilter}
              options={[{ value: "all", label: "Tümü" }, ...phases.map((p) => ({ value: p, label: phaseLabel(p) }))]}
            />
          ) : null}
        </div>
        {shown.length ? (
          <TableScroll label="Şirket bazında oranlar">
            <table className="data-table">
              <thead>
                <tr>
                  <th scope="col">Şirket</th>
                  <th scope="col">Aşama</th>
                  <th scope="col">Zaman</th>
                  <th scope="col" className="num">
                    1
                  </th>
                  <th scope="col" className="num">
                    X
                  </th>
                  <th scope="col" className="num">
                    2
                  </th>
                  <th scope="col" className="num">
                    Marj
                  </th>
                  <th scope="col" className="num">
                    Marjsız 1
                  </th>
                  <th scope="col" className="num">
                    Marjsız X
                  </th>
                  <th scope="col" className="num">
                    Marjsız 2
                  </th>
                </tr>
              </thead>
              <tbody>
                {shown.map((b, i) => (
                  <tr key={`${b.code}-${b.phase}-${b.captured_at ?? i}`}>
                    <th scope="row" className="!bg-transparent whitespace-nowrap font-medium text-ink">
                      {b.name || b.code}
                    </th>
                    <td>
                      <Badge tone={b.phase === "closing" ? "accent" : b.phase === "collected" ? "info" : "neutral"}>
                        {phaseLabel(b.phase)}
                      </Badge>
                    </td>
                    <td className="whitespace-nowrap text-ink-2">{b.captured_at ? dateTime(b.captured_at) : DASH}</td>
                    <td className="num">{odds(b.odds?.home)}</td>
                    <td className="num">{odds(b.odds?.draw)}</td>
                    <td className="num">{odds(b.odds?.away)}</td>
                    <td className="num">{pct(b.overround, 1)}</td>
                    <td className="num">{pct(b.fair?.home)}</td>
                    <td className="num">{pct(b.fair?.draw)}</td>
                    <td className="num">{pct(b.fair?.away)}</td>
                  </tr>
                ))}
              </tbody>
            </table>
          </TableScroll>
        ) : (
          <EmptyState title="Şirket oranı yok" />
        )}
        <div className="mt-2">
          <Note>
            &ldquo;Erken&rdquo; oran piyasanın ilk açılışı değildir; maçtan 1–4 gün önce toplanmış bir anlık görüntüdür.
            Zaman sütunu boşsa kaynak zaman damgası vermemiştir.
          </Note>
        </div>
      </div>

      <div className="mt-5">
        <h3 className="mb-2 text-sm font-semibold text-ink">Marj arındırma yöntemleri karşılaştırması</h3>
        {mk.methods?.length ? (
          <TableScroll label="Marj arındırma yöntemleri">
            <table className="data-table">
              <thead>
                <tr>
                  <th scope="col">Yöntem</th>
                  <th scope="col" className="num">
                    1
                  </th>
                  <th scope="col" className="num">
                    X
                  </th>
                  <th scope="col" className="num">
                    2
                  </th>
                </tr>
              </thead>
              <tbody>
                {mk.methods.map((x) => {
                  const chosen = c?.method === x.method;
                  return (
                    <tr key={x.method}>
                      <th scope="row" className="!bg-transparent font-medium text-ink">
                        {x.label}
                        {chosen ? (
                          <Badge tone="ok" className="ml-2">
                            ✓ seçilen
                          </Badge>
                        ) : null}
                      </th>
                      <td className="num">{pct(x.probs?.home)}</td>
                      <td className="num">{pct(x.probs?.draw)}</td>
                      <td className="num">{pct(x.probs?.away)}</td>
                    </tr>
                  );
                })}
              </tbody>
            </table>
          </TableScroll>
        ) : (
          <p className="text-sm text-ink-3">Yöntem karşılaştırması yok.</p>
        )}
      </div>
    </Card>
  );
}

// ---------------- Oran değişim grafiği ----------------

function OddsHistoryCard({ B }: { B: ModelB }) {
  const series = (B.odds_history?.series ?? []).filter((s) => s.points?.length);
  const [sel, setSel] = useState<string | null>(null);
  const active = series.find((s) => s.bookmaker === sel) ?? series[0] ?? null;
  return (
    <Card title="Oran değişim grafiği" subtitle="Erken → Kapanış → toplayıcının zaman damgalı kayıtları (1/X/2 ondalık oranlar)">
      {active ? (
        <div className="space-y-3">
          {series.length > 1 ? (
            <div className="max-w-xs">
              <label htmlFor="oran-sirket" className="mb-1 block text-xs font-medium text-ink-2">
                Şirket
              </label>
              <select
                id="oran-sirket"
                value={active.bookmaker}
                onChange={(e) => setSel(e.target.value)}
                className="w-full rounded-lg border border-line bg-bg px-3 py-2 text-sm text-ink"
              >
                {series.map((s) => (
                  <option key={s.bookmaker} value={s.bookmaker}>
                    {s.name || s.bookmaker}
                  </option>
                ))}
              </select>
            </div>
          ) : (
            <p className="text-sm text-ink-2">{active.name || active.bookmaker}</p>
          )}
          <CategoryLineChart
            ariaLabel={`${active.name} oran değişimi: ${active.points.map((p) => `${p.label} 1=${odds(p.home)} X=${odds(p.draw)} 2=${odds(p.away)}`).join("; ")}`}
            yLabel="Oran"
            formatY={(v) => num(v, 2)}
            points={active.points.map((p) => ({
              label: p.label || phaseLabel(p.phase),
              sublabel: p.captured_at ? `${dateShort(p.captured_at).replace(/ \d{4}$/, "")} ${timeTR(p.captured_at)}` : undefined,
            }))}
            series={OUT.map((o) => ({
              key: o,
              name: SHORT[o],
              color: OUTCOME_COLOR[o],
              values: active.points.map((p) => p[o]),
            }))}
          />
          <div className="flex flex-wrap items-center justify-between gap-2">
            <ul className="flex flex-wrap gap-x-4 gap-y-1 text-xs text-ink-2" aria-label="Gösterge">
              {OUT.map((o) => (
                <li key={o} className="inline-flex items-center gap-1.5">
                  <Swatch color={OUTCOME_COLOR[o]} shape="line" />
                  {o === "home" ? "1 · Ev sahibi" : o === "draw" ? "X · Beraberlik" : "2 · Deplasman"}
                </li>
              ))}
            </ul>
          </div>
          <details className="rounded-lg border border-line">
            <summary className="cursor-pointer px-3 py-2 text-sm text-ink-2 hover:text-ink">Tablo olarak göster</summary>
            <TableScroll label="Oran noktaları" className="m-2 mt-0">
              <table className="data-table">
                <thead>
                  <tr>
                    <th scope="col">Nokta</th>
                    <th scope="col">Zaman</th>
                    <th scope="col" className="num">
                      1
                    </th>
                    <th scope="col" className="num">
                      X
                    </th>
                    <th scope="col" className="num">
                      2
                    </th>
                  </tr>
                </thead>
                <tbody>
                  {active.points.map((p, i) => (
                    <tr key={i}>
                      <td>{p.label || phaseLabel(p.phase)}</td>
                      <td className="whitespace-nowrap text-ink-2">{p.captured_at ? dateTime(p.captured_at) : DASH}</td>
                      <td className="num">{odds(p.home)}</td>
                      <td className="num">{odds(p.draw)}</td>
                      <td className="num">{odds(p.away)}</td>
                    </tr>
                  ))}
                </tbody>
              </table>
            </TableScroll>
          </details>
        </div>
      ) : (
        <EmptyState title="Oran geçmişi yok" />
      )}
      {B.odds_history?.note ? <p className="mt-3 text-xs text-ink-3">{B.odds_history.note}</p> : null}
    </Card>
  );
}

// ---------------- Benzer maçlar ----------------

function ResultBadge({ r }: { r: string | null | undefined }) {
  if (!r) return <span className="text-ink-3">{DASH}</span>;
  const key = r === "H" ? "home" : r === "D" ? "draw" : r === "A" ? "away" : null;
  if (!key) return <Badge>{r}</Badge>;
  return (
    <Badge tone={key} title={key === "home" ? "Ev sahibi kazandı" : key === "draw" ? "Beraberlik" : "Deplasman kazandı"}>
      {resultLabel(r)}
    </Badge>
  );
}

function OddsTriple({ o }: { o: { home: number | null; draw: number | null; away: number | null } | null | undefined }) {
  if (!o) return <span className="text-ink-3">{DASH}</span>;
  return (
    <span className="tabular whitespace-nowrap">
      {odds(o.home)} · {odds(o.draw)} · {odds(o.away)}
    </span>
  );
}

function SimilarCard({ B }: { B: ModelB }) {
  const s = B.similar;
  const [showAll, setShowAll] = useState(false);
  if (!s) {
    return (
      <Card title="Tarihsel benzer maçlar">
        <EmptyState title="Benzer maç verisi yok">Bu analizde benzer maç araması sonucu bulunmuyor.</EmptyState>
      </Card>
    );
  }
  const list: SimilarMatch[] = s.matches ?? [];
  const visible = showAll ? list : list.slice(0, 10);
  const dt = s.deviation_test;
  return (
    <Card
      title="Tarihsel benzer maçlar"
      subtitle="Oran profili ve futbol özellikleri benzer geçmiş maçlar (kNN). Hedef maçın kendisi ve sonrası komşu olamaz."
    >
      <div className="grid grid-cols-2 gap-2 sm:grid-cols-5">
        <MiniStat label="Aday maç" value={int(s.n_candidates)} />
        <MiniStat label="Komşu sayısı (k)" value={int(s.k)} />
        <MiniStat label="Etkin örnek" value={num(s.effective_n, 1)} />
        <MiniStat label="Mesafe" value={s.metric_label ?? s.metric ?? DASH} />
        <MiniStat label="Ort. mesafe" value={num(s.mean_distance, 3)} />
      </div>

      <div className="mt-5 grid gap-5 md:grid-cols-2">
        <div>
          <h3 className="mb-2 text-sm font-semibold text-ink">Sonuç dağılımı: gerçekleşen vs oranların ima ettiği</h3>
          <PairedDistBars
            a={s.outcome_dist}
            aCi={s.outcome_ci}
            b={s.implied_dist}
            aLabel="Benzer maçların gerçek sonuçları"
            bLabel="Kendi oranlarının ima ettiği"
          />
          {s.smoothed ? (
            <p className="mt-2 text-xs text-ink-3">
              Düzgünleştirilmiş dağılım (Dirichlet önseli): 1 {pct(s.smoothed.home)} · X {pct(s.smoothed.draw)} · 2{" "}
              {pct(s.smoothed.away)}
            </p>
          ) : null}
        </div>
        <div className="space-y-4">
          <div
            className={cx(
              "rounded-lg border px-3 py-2 text-sm",
              dt?.significant ? "border-warn/40 bg-warn/10" : "border-line bg-surface-2",
            )}
          >
            <div className="mb-1 flex flex-wrap items-center gap-2">
              <span className="font-semibold text-ink">Sapma testi</span>
              {dt ? (
                <Badge tone={dt.significant ? "warn" : "neutral"}>{dt.significant ? "Anlamlı sapma" : "Anlamlı sapma yok"}</Badge>
              ) : null}
            </div>
            <p className="text-ink-2">{dt?.text ?? "Sapma testi sonucu yok."}</p>
            {dt ? (
              <p className="mt-1 text-xs text-ink-3">
                χ² = {num(dt.chi2, 2)} · p = {num(dt.p_value, 3)}
              </p>
            ) : null}
          </div>
          <div className="grid grid-cols-2 gap-2">
            <MiniStat label="Üst 2.5 sıklığı" value={pct(s.over25_rate)} />
            <MiniStat label="KG Var sıklığı" value={pct(s.btts_rate)} />
          </div>
          <div>
            <h3 className="mb-1.5 text-sm font-semibold text-ink">Benzer maçların skor dağılımı</h3>
            {s.score_dist?.length ? (
              <ul className="space-y-1">
                {s.score_dist.slice(0, 8).map((x) => (
                  <li key={x.score} className="grid grid-cols-[2.75rem_minmax(0,1fr)] items-center gap-2">
                    <span className="tabular text-sm font-semibold text-ink">{x.score}</span>
                    <MeterBar value={x.p} max={Math.max(...s.score_dist!.map((y) => y.p ?? 0), 1e-9)} color={CHART.observed} label={`Skor ${x.score}`} valueText={pct(x.p)} />
                  </li>
                ))}
              </ul>
            ) : (
              <p className="text-sm text-ink-3">Skor dağılımı yok.</p>
            )}
          </div>
        </div>
      </div>

      <div className="mt-5">
        <h3 className="mb-2 text-sm font-semibold text-ink">En yakın {list.length ? list.length : ""} maç</h3>
        {list.length ? (
          <>
            <ul className="space-y-1.5 sm:hidden" aria-label="En yakın benzer maçlar">
              {visible.map((x) => (
                <li key={x.id} className="rounded-lg border border-line bg-surface-2 px-3 py-2 text-sm">
                  <div className="flex items-center justify-between gap-2 text-xs text-ink-3">
                    <span>
                      {dateShort(x.date)} · {x.league_code}
                      {x.season ? ` ${x.season}` : ""}
                    </span>
                    <span className="tabular">mesafe {num(x.distance, 3)}</span>
                  </div>
                  <div className="mt-1 flex items-center justify-between gap-2">
                    <span className="min-w-0 truncate text-ink">
                      {x.home} – {x.away}
                    </span>
                    <span className="flex shrink-0 items-center gap-1.5">
                      <span className="tabular font-semibold text-ink">{x.score ?? DASH}</span>
                      <ResultBadge r={x.result} />
                    </span>
                  </div>
                  <div className="mt-0.5 text-xs text-ink-2">
                    Oranlar <OddsTriple o={x.odds} />
                    {x.closing_odds ? (
                      <>
                        {" "}
                        · kapanış <OddsTriple o={x.closing_odds} />
                      </>
                    ) : null}
                  </div>
                </li>
              ))}
            </ul>
            <div className="hidden sm:block">
            <TableScroll label="En yakın benzer maçlar">
                <table className="data-table">
                  <thead>
                    <tr>
                      <th scope="col">Tarih</th>
                      <th scope="col">Lig</th>
                      <th scope="col">Ev sahibi</th>
                      <th scope="col">Deplasman</th>
                      <th scope="col" className="num">
                        Oranlar (1·X·2)
                      </th>
                      <th scope="col" className="num">
                        Kapanış
                      </th>
                      <th scope="col" className="num">
                        Skor
                      </th>
                      <th scope="col">Sonuç</th>
                      <th scope="col" className="num">
                        Mesafe
                      </th>
                    </tr>
                  </thead>
                  <tbody>
                    {visible.map((x) => (
                      <tr key={x.id}>
                        <td className="whitespace-nowrap">{dateShort(x.date)}</td>
                        <td className="whitespace-nowrap">
                          {x.league_code}
                          {x.season ? <span className="text-ink-3"> {x.season}</span> : null}
                        </td>
                        <td className="whitespace-nowrap">{x.home}</td>
                        <td className="whitespace-nowrap">{x.away}</td>
                        <td className="num">
                          <OddsTriple o={x.odds} />
                        </td>
                        <td className="num">
                          <OddsTriple o={x.closing_odds} />
                        </td>
                        <td className="num font-semibold">{x.score ?? DASH}</td>
                        <td>
                          <ResultBadge r={x.result} />
                        </td>
                        <td className="num">{num(x.distance, 3)}</td>
                      </tr>
                    ))}
                  </tbody>
                </table>
              </TableScroll>
            </div>
            {list.length > 10 ? (
              <button
                type="button"
                onClick={() => setShowAll((v) => !v)}
                className="mt-2 rounded-md border border-line-strong px-3 py-1.5 text-xs text-ink hover:bg-surface-3"
              >
                {showAll ? "Daha az göster" : `Tümünü göster (${list.length})`}
              </button>
            ) : null}
          </>
        ) : (
          <EmptyState title="Listelenecek benzer maç yok" />
        )}
      </div>
    </Card>
  );
}

function MiniStat({ label, value }: { label: string; value: string }) {
  return (
    <div className="min-w-0 rounded-lg border border-line bg-surface-2 px-2.5 py-2">
      <div className="truncate text-[0.7rem] text-ink-3">{label}</div>
      <div className="truncate text-base font-semibold text-ink">{value}</div>
    </div>
  );
}

// ---------------- Küme ----------------

function ClusterCard({ B }: { B: ModelB }) {
  const c = B.cluster;
  return (
    <Card title="Oran profili kümesi" subtitle="Açıklayıcı bilgi: maçın oran profilinin düştüğü küme ve kümedeki sonuç sapması">
      {c ? (
        <div className="grid gap-4 md:grid-cols-[minmax(0,1fr)_minmax(0,1.4fr)]">
          <KeyValues
            items={[
              { k: "Küme", v: `${c.label} (#${c.id})` },
              { k: "Kümedeki maç", v: int(c.n) },
            ]}
          />
          <PairedDistBars
            a={c.outcome_dist}
            b={c.implied_dist}
            aLabel="Kümede gerçekleşen"
            bLabel="Oranların ima ettiği"
          />
        </div>
      ) : (
        <EmptyState title="Küme bilgisi yok" />
      )}
    </Card>
  );
}

// ---------------- Örüntüler ----------------

export function PatternCard({ p, showApplies = true }: { p: Pattern; showApplies?: boolean }) {
  return (
    <li className="rounded-lg border border-line bg-surface-2 p-3">
      <p className="text-sm font-medium text-ink">{p.description}</p>
      <div className="mt-1.5 flex flex-wrap items-center gap-1.5">
        <Badge tone="info">Sonuç: {resultLabel(p.outcome)}</Badge>
        <PatternStatusBadge status={p.status} label={p.status_label} />
        {showApplies && p.applies != null ? (
          <Badge tone={p.applies ? "accent" : "neutral"}>
            <span aria-hidden>{p.applies ? "●" : "○"}</span> {p.applies ? "Bu maça uyuyor" : "Bu maça uymuyor"}
          </Badge>
        ) : null}
      </div>
      <dl className="mt-2 grid grid-cols-3 gap-x-3 gap-y-1.5 text-xs sm:grid-cols-6">
        <PStat k="Keşif n" v={int(p.n_discovery)} />
        <PStat k="Gözlenen" v={pct(p.observed_rate)} />
        <PStat k="Beklenen" v={pct(p.expected_rate)} />
        <PStat k="Etki" v={spct(p.effect)} />
        <PStat k="q (BH)" v={num(p.q_value, 3)} />
        <PStat
          k="Holdout"
          v={p.holdout ? `n ${int(p.holdout.n)} · etki ${spct(p.holdout.effect)} · p ${num(p.holdout.p_value, 3)}` : DASH}
          wide
        />
      </dl>
    </li>
  );
}

function PStat({ k, v, wide }: { k: string; v: string; wide?: boolean }) {
  return (
    <div className={cx("min-w-0", wide && "col-span-3 sm:col-span-6")}>
      <dt className="text-ink-3">{k}</dt>
      <dd className="tabular break-words text-ink">{v}</dd>
    </div>
  );
}

function PatternsCard({ patterns }: { patterns: Pattern[] }) {
  const [onlyApplies, setOnlyApplies] = useState(false);
  const list = onlyApplies ? patterns.filter((p) => p.applies) : patterns;
  const nApplies = patterns.filter((p) => p.applies).length;
  return (
    <Card
      title="Bulunan ilişkiler (oran örüntüleri)"
      subtitle="Çoklu test düzeltmesi (Benjamini–Hochberg) ve sonraki dönemde bağımsız doğrulama. Yalnızca &ldquo;Doğrulandı&rdquo; olanlar Model B'ye girer."
      actions={
        patterns.length ? (
          <label className="inline-flex cursor-pointer items-center gap-2 text-xs text-ink-2">
            <input
              type="checkbox"
              checked={onlyApplies}
              onChange={(e) => setOnlyApplies(e.target.checked)}
              className="h-4 w-4 accent-[#9887ef]"
            />
            Yalnızca bu maça uyanlar ({nApplies})
          </label>
        ) : null
      }
    >
      {list.length ? (
        <ul className="space-y-2">
          {list.map((p) => (
            <PatternCard key={p.key} p={p} />
          ))}
        </ul>
      ) : (
        <EmptyState title={patterns.length ? "Bu maça uyan örüntü yok" : "Örüntü yok"}>
          {patterns.length
            ? "Filtreyi kaldırarak tüm örüntüleri görebilirsiniz."
            : "Bu maç için raporlanan oran örüntüsü bulunmuyor."}
        </EmptyState>
      )}
      <p className="mt-3 text-xs text-ink-3">
        Örüntüler kesin sonuç vermez; geçmişte gözlenen istatistiksel ilişkilerdir ve gelecekte tekrar etmeyebilir. n &lt; 150
        olan hücreler en fazla &ldquo;Yetersiz örnek&rdquo; olabilir.
      </p>
    </Card>
  );
}
