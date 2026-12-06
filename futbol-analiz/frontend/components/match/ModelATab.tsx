"use client";

import { OUTCOME_COLOR } from "@/lib/colors";
import { DASH, anyValue, dateShort, int, isNum, num, pct, signed, xgKindLabel } from "@/lib/format";
import type { Analysis, StatWindow, TeamStats } from "@/lib/types";
import { FormString, MeterBar, ProbBars } from "../charts";
import { Badge, Card, EmptyState, KeyValues, LevelBadge, Swatch, TableScroll } from "../ui";
import { MarketsCard, ScoresCard } from "./shared";

const OUT = ["home", "draw", "away"] as const;
const SHORT: Record<string, string> = { home: "1", draw: "X", away: "2" };

export function ModelATab({ analysis }: { analysis: Analysis }) {
  const A = analysis.model_a;
  const m = analysis.match;
  if (!A) return <EmptyState title="Model A çıktısı yok" />;
  const homeName = m?.home?.name ?? "Ev sahibi";
  const awayName = m?.away?.name ?? "Deplasman";

  return (
    <div className="space-y-4" data-testid="model-a-tab">
      <p className="text-sm text-ink-2">
        Model A yalnızca futbol verisini kullanır (sonuçlar, şut, xG/sxG, Elo, form, dinlenme, H2H); bahis oranlarını hiçbir
        aşamada görmez.
      </p>

      <div className="grid gap-4 md:grid-cols-2">
        <Card title="1/X/2 olasılıkları" subtitle="Stacking + kalibrasyon sonrası nihai olasılıklar">
          <ProbBars probs={A.probs} intervals={A.uncertainty?.intervals ?? null} note={A.uncertainty?.interval_note} />
        </Card>
        <MarketsCard
          markets={A.markets}
          expectedGoals={A.expected_goals}
          intervals={A.uncertainty?.intervals ?? null}
          intervalNote={A.uncertainty?.interval_note}
        />
      </div>

      <ScoresCard
        matrix={A.score_matrix}
        scores={A.top_scores}
        homeName={homeName}
        awayName={awayName}
        note={A.score_matrix_note}
      />

      <Card title="Bileşenler ve stacking" subtitle="Poisson, Dixon-Coles ve LightGBM tahminleri; ağırlıklar örneklem dışı tahminlerden öğrenildi">
        {A.components?.length ? (
          <TableScroll label="Model A bileşenleri">
            <table className="data-table">
              <thead>
                <tr>
                  <th scope="col">Bileşen</th>
                  {OUT.map((o) => (
                    <th key={o} scope="col" className="num">
                      <span className="inline-flex items-center gap-1">
                        <Swatch color={OUTCOME_COLOR[o]} />
                        {SHORT[o]}
                      </span>
                    </th>
                  ))}
                  <th scope="col">Parametreler</th>
                </tr>
              </thead>
              <tbody>
                {A.components.map((c) => (
                  <tr key={c.key}>
                    <th scope="row" className="!bg-transparent font-medium text-ink">
                      {c.label}
                    </th>
                    {OUT.map((o) => (
                      <td key={o} className="num">
                        {pct(c.probs?.[o])}
                      </td>
                    ))}
                    <td className="min-w-[13rem] text-xs text-ink-2">
                      {c.extra && Object.keys(c.extra).length
                        ? Object.entries(c.extra)
                            .map(([k, v]) => `${paramLabel(k)} = ${PCT_PARAMS.has(k) && isNum(v) ? pct(v) : anyValue(v, 3)}`)
                            .join(" · ")
                        : DASH}
                    </td>
                  </tr>
                ))}
                <tr>
                  <th scope="row" className="!bg-transparent font-semibold text-ink">
                    Nihai (stacking)
                  </th>
                  {OUT.map((o) => (
                    <td key={o} className="num font-semibold">
                      {pct(A.probs?.[o])}
                    </td>
                  ))}
                  <td className="text-xs text-ink-2">Kalibre edilmiş</td>
                </tr>
              </tbody>
            </table>
          </TableScroll>
        ) : (
          <EmptyState title="Bileşen tahminleri yok" />
        )}

        <div className="mt-4 grid gap-4 md:grid-cols-2">
          <div>
            <h3 className="mb-2 text-sm font-semibold text-ink">Öğrenilen stacking ağırlıkları</h3>
            {A.stacking?.weights?.length ? (
              <ul className="space-y-2">
                {A.stacking.weights.map((w) => (
                  <li key={w.component} className="grid grid-cols-[6.5rem_minmax(0,1fr)] items-center gap-2">
                    <span className="truncate text-sm text-ink-2">{w.label}</span>
                    <MeterBar value={w.weight} color="#00a888" label={`${w.label} ağırlığı`} />
                  </li>
                ))}
              </ul>
            ) : (
              <EmptyState title="Ağırlık bilgisi yok" />
            )}
          </div>
          <KeyValues
            items={[
              { k: "Yöntem", v: A.stacking?.method ?? DASH },
              { k: "Model türü", v: A.stacking?.mode ?? DASH },
              { k: "Eğitim verisi", v: A.stacking?.trained_on ?? DASH },
              { k: "Eğitim örneği", v: int(A.stacking?.n_train) },
            ]}
          />
          {A.stacking?.weights_note ? <p className="text-xs text-ink-3 md:col-span-2">{A.stacking.weights_note}</p> : null}
        </div>
      </Card>

      <Card title="Belirsizlik" actions={<LevelBadge kind="uncertainty" level={A.uncertainty?.level ?? null} />}>
        {A.uncertainty ? (
          <div className="grid gap-4 md:grid-cols-2">
            <div className="space-y-3">
              <KeyValues
                items={[
                  { k: "Seviye", v: A.uncertainty.level ?? DASH },
                  { k: "Entropi", v: num(A.uncertainty.entropy, 3) },
                  { k: "Bileşenler arası yayılım", v: num(A.uncertainty.component_spread, 3) },
                ]}
              />
              {A.uncertainty.intervals ? (
                <TableScroll label="Olasılık aralıkları">
                  <table className="data-table">
                    <thead>
                      <tr>
                        <th scope="col">Sonuç</th>
                        <th scope="col" className="num">
                          Tahmin
                        </th>
                        <th scope="col" className="num">
                          %90 aralık
                        </th>
                      </tr>
                    </thead>
                    <tbody>
                      {[
                        ...OUT.map((o) => ({ key: o, label: SHORT[o], p: A.probs?.[o] })),
                        { key: "over_2_5" as const, label: "Üst 2.5", p: A.markets?.over_2_5 },
                        { key: "btts_yes" as const, label: "KG Var", p: A.markets?.btts_yes },
                      ].map((r) => {
                        const iv = A.uncertainty?.intervals?.[r.key];
                        return (
                          <tr key={r.key}>
                            <th scope="row" className="!bg-transparent font-medium text-ink">
                              {r.label}
                            </th>
                            <td className="num">{pct(r.p)}</td>
                            <td className="num">{iv ? `${pct(iv[0])} – ${pct(iv[1])}` : DASH}</td>
                          </tr>
                        );
                      })}
                    </tbody>
                  </table>
                </TableScroll>
              ) : null}
              {A.uncertainty.interval_note ? (
                <p className="text-xs text-ink-3">
                  {A.uncertainty.interval_note} Aralık yalnızca bu kaynağı yansıtır; toplam tahmin belirsizliği daha
                  geniştir.
                </p>
              ) : null}
            </div>
            <div>
              <h3 className="mb-2 text-sm font-semibold text-ink">Notlar</h3>
              {A.uncertainty.notes?.length ? (
                <ul className="list-disc space-y-1 pl-5 text-sm text-ink-2">
                  {A.uncertainty.notes.map((n, i) => (
                    <li key={i}>{n}</li>
                  ))}
                </ul>
              ) : (
                <p className="text-sm text-ink-3">Not yok.</p>
              )}
            </div>
          </div>
        ) : (
          <EmptyState title="Belirsizlik bilgisi yok" />
        )}
      </Card>

      <Card
        title="Takım istatistikleri"
        subtitle="Son 5/10/20 maç ve iç saha/deplasman penceresi. Dinlenme ve yoğunluk yalnızca lig maçlarından hesaplanır."
      >
        {A.team_stats && (A.team_stats.home || A.team_stats.away) ? (
          <div className="grid gap-5 xl:grid-cols-2">
            <TeamStatsBlock side="home" stats={A.team_stats.home ?? null} fallbackName={homeName} />
            <TeamStatsBlock side="away" stats={A.team_stats.away ?? null} fallbackName={awayName} />
          </div>
        ) : (
          <EmptyState title="Takım istatistiği yok">Bu analiz yükünde takım istatistikleri bulunmuyor.</EmptyState>
        )}
      </Card>

      <div className="grid gap-4 md:grid-cols-2">
        <Card title="Kafa kafaya (H2H)" subtitle="Son karşılaşmalar">
          {A.h2h && A.h2h.n > 0 ? (
            <div className="space-y-3">
              <div className="grid grid-cols-4 gap-2 text-center">
                <MiniStat label={`${SHORT.home} galibiyet`} value={int(A.h2h.home_wins)} />
                <MiniStat label="Beraberlik" value={int(A.h2h.draws)} />
                <MiniStat label={`${SHORT.away} galibiyet`} value={int(A.h2h.away_wins)} />
                <MiniStat label="Gol ort." value={num(A.h2h.goals_avg, 2)} />
              </div>
              <p className="text-xs text-ink-3">
                {A.h2h.n} maç; galibiyetler bu maçtaki ev sahibi / deplasman takımına göre sayılır.
              </p>
              {A.h2h.matches?.length ? (
                <TableScroll label="H2H maçları">
                  <table className="data-table">
                    <thead>
                      <tr>
                        <th scope="col">Tarih</th>
                        <th scope="col">Ev</th>
                        <th scope="col" className="num">
                          Skor
                        </th>
                        <th scope="col">Deplasman</th>
                      </tr>
                    </thead>
                    <tbody>
                      {A.h2h.matches.map((x, i) => (
                        <tr key={i}>
                          <td className="whitespace-nowrap">{dateShort(x.date)}</td>
                          <td>{x.home}</td>
                          <td className="num font-semibold">{x.score}</td>
                          <td>{x.away}</td>
                        </tr>
                      ))}
                    </tbody>
                  </table>
                </TableScroll>
              ) : null}
            </div>
          ) : (
            <EmptyState title="Kafa kafaya maç yok">Sistemde iki takımın daha önceki karşılaşması bulunmuyor.</EmptyState>
          )}
        </Card>

        <Card title="İstatistiksel stil eşleşmesi" subtitle="Gerçek taktik veri yok; şut, isabet, korner ve faul profillerinden türetilir">
          {A.style_matchup?.length ? (
            <ul className="space-y-3">
              {A.style_matchup.map((s) => (
                <li key={s.key}>
                  <div className="flex items-baseline justify-between gap-2">
                    <span className="text-sm text-ink">{s.label}</span>
                    <span className="tabular text-sm font-semibold text-ink">{anyValue(s.value, 2)}</span>
                  </div>
                  {s.note ? <p className="text-xs text-ink-3">{s.note}</p> : null}
                </li>
              ))}
            </ul>
          ) : (
            <EmptyState title="Stil eşleşmesi verisi yok" />
          )}
        </Card>
      </div>

      <div className="grid gap-4 md:grid-cols-2">
        <Card title="Kullanılan özellikler" subtitle="Bu maç için modele giren değerler">
          {A.features_used?.length ? (
            <TableScroll label="Kullanılan özellikler" className="max-h-96 overflow-y-auto">
              <table className="data-table">
                <thead>
                  <tr>
                    <th scope="col">Özellik</th>
                    <th scope="col" className="num">
                      Değer
                    </th>
                  </tr>
                </thead>
                <tbody>
                  {A.features_used.map((f) => (
                    <tr key={f.key}>
                      <td>{f.label}</td>
                      <td className="num">{anyValue(f.value, 3)}</td>
                    </tr>
                  ))}
                </tbody>
              </table>
            </TableScroll>
          ) : (
            <EmptyState title="Özellik listesi yok" />
          )}
        </Card>

        <section
          aria-labelledby="kullanilamayan"
          className="rounded-xl border border-bad/30 bg-[#1a1216] p-4"
          data-testid="unavailable-box"
        >
          <h2 id="kullanilamayan" className="text-[0.95rem] font-semibold text-ink">
            <span aria-hidden className="mr-1.5 text-bad">
              ✕
            </span>
            Kullanılamayan değişkenler
          </h2>
          <p className="mt-0.5 text-xs text-ink-3">
            Kaynağı olmayan değişkenler uydurulmaz; model bunları kullanmaz.
          </p>
          {A.unavailable?.length ? (
            <ul className="mt-3 space-y-2.5">
              {A.unavailable.map((u) => (
                <li key={u.key} className="rounded-lg border border-line bg-surface/60 px-3 py-2">
                  <div className="flex items-center justify-between gap-2">
                    <span className="text-sm font-medium text-ink">{u.label}</span>
                    <Badge tone="bad">Veri yok</Badge>
                  </div>
                  <p className="mt-0.5 break-words text-xs text-ink-2">{u.reason}</p>
                </li>
              ))}
            </ul>
          ) : (
            <p className="mt-3 text-sm text-ink-2">Bu analizde kullanılamayan değişken bildirilmedi.</p>
          )}
        </section>
      </div>
    </div>
  );
}

const PCT_PARAMS = new Set(["over_2_5", "btts_yes"]);

function paramLabel(k: string): string {
  const map: Record<string, string> = {
    rho: "ρ",
    lambda_home: "λ ev",
    lambda_away: "λ dep",
    xi: "ξ",
    home_adv: "ev avantajı",
    home_advantage_log: "ev avantajı (log)",
    over_2_5: "Üst 2.5",
    btts_yes: "KG Var",
  };
  return map[k] ?? k;
}

function MiniStat({ label, value }: { label: string; value: string }) {
  return (
    <div className="rounded-lg border border-line bg-surface-2 px-1 py-2">
      <div className="text-lg font-semibold text-ink">{value}</div>
      <div className="text-[0.68rem] leading-tight text-ink-3">{label}</div>
    </div>
  );
}

function xgBadge(kind: string | null | undefined) {
  if (!kind) return <span className="text-ink-3">{DASH}</span>;
  const tone = kind === "gercek" ? "ok" : kind === "sut_tabanli" ? "warn" : "neutral";
  const short = kind === "gercek" ? "gerçek" : kind === "sut_tabanli" ? "sxG" : kind === "yok" ? "yok" : kind;
  return (
    <Badge tone={tone} title={xgKindLabel(kind)}>
      {short}
      <span className="sr-only"> ({xgKindLabel(kind)})</span>
    </Badge>
  );
}

function shortWindowLabel(w: StatWindow): string {
  const m = /^last(\d+)$/.exec(w.window);
  if (m) return `Son ${m[1]}`;
  if (w.window.startsWith("venue")) {
    const n = /\d+/.exec(w.window)?.[0] ?? "";
    return /deplasman/i.test(w.label) ? `Dış ${n}` : `İç ${n}`;
  }
  return w.label;
}

const WINDOW_ROWS: { label: string; render: (w: StatWindow) => React.ReactNode }[] = [
  { label: "Maç", render: (w) => int(w.n) },
  { label: "G-B-M", render: (w) => `${int(w.w)}-${int(w.d)}-${int(w.l)}` },
  { label: "Puan", render: (w) => num(w.points_avg, 2) },
  { label: "Atılan gol", render: (w) => num(w.gf_avg, 2) },
  { label: "Yenen gol", render: (w) => num(w.ga_avg, 2) },
  { label: "xG lehine", render: (w) => num(w.xg_for_avg, 2) },
  { label: "xG aleyhine", render: (w) => num(w.xg_against_avg, 2) },
  { label: "xG türü", render: (w) => xgBadge(w.xg_kind) },
  { label: "Şut", render: (w) => num(w.shots_avg, 1) },
  { label: "İsabetli şut", render: (w) => num(w.sot_avg, 1) },
];

function TeamStatsBlock({ side, stats, fallbackName }: { side: "home" | "away"; stats: TeamStats | null; fallbackName: string }) {
  const color = OUTCOME_COLOR[side];
  if (!stats) {
    return (
      <div>
        <h3 className="mb-2 flex items-center gap-2 text-sm font-semibold text-ink">
          <Swatch color={color} />
          {fallbackName}
        </h3>
        <EmptyState title="İstatistik yok" />
      </div>
    );
  }
  const windows: StatWindow[] = stats.windows ?? [];
  const kinds = new Set(windows.map((w) => w.xg_kind).filter(Boolean));
  return (
    <div className="min-w-0">
      <h3 className="mb-2 flex flex-wrap items-center gap-2 text-sm font-semibold text-ink">
        <Swatch color={color} />
        {stats.name || fallbackName}
        <span className="text-xs font-normal text-ink-3">{side === "home" ? "Ev sahibi" : "Deplasman"}</span>
      </h3>
      <div className="mb-3 grid grid-cols-2 gap-2 sm:grid-cols-4">
        <MiniStat label="Elo" value={num(stats.elo, 0)} />
        <MiniStat label="Lig içi Elo sırası" value={isNum(stats.elo_rank_in_league) ? `${stats.elo_rank_in_league}.` : DASH} />
        <MiniStat label="Dinlenme (gün)" value={int(stats.rest_days)} />
        <MiniStat label="Son 14 / 30 gün maç" value={`${int(stats.matches_last_14d)} / ${int(stats.matches_last_30d)}`} />
      </div>
      <div className="mb-3 flex flex-wrap items-center gap-x-4 gap-y-2">
        <div>
          <div className="mb-1 text-xs text-ink-3">Form (en yeni sağda)</div>
          <FormString form={stats.form_string} />
        </div>
        {stats.trend ? (
          <div>
            <div className="mb-1 text-xs text-ink-3">Trend (son 5 − son 20 puan ort.)</div>
            <span className="text-sm text-ink">
              <strong className="tabular">{signed(stats.trend.points_5_vs_20, 2)}</strong>
              {stats.trend.label ? <span className="ml-1.5 text-ink-2">{stats.trend.label}</span> : null}
            </span>
          </div>
        ) : null}
      </div>
      {windows.length ? (
        <>
          <TableScroll label={`${stats.name} form pencereleri`}>
            <table className="data-table compact">
              <thead>
                <tr>
                  <th scope="col">Ölçü</th>
                  {windows.map((w) => (
                    <th key={w.window} scope="col" className="num !whitespace-normal align-bottom leading-tight" title={w.label}>
                      <span className="sm:hidden" aria-hidden>
                        {shortWindowLabel(w)}
                      </span>
                      <span className="max-sm:sr-only">{w.label}</span>
                    </th>
                  ))}
                </tr>
              </thead>
              <tbody>
                {WINDOW_ROWS.map((row) => (
                  <tr key={row.label}>
                    <th scope="row" className="whitespace-nowrap font-medium">
                      {row.label}
                    </th>
                    {windows.map((w) => (
                      <td key={w.window} className="num">
                        {row.render(w)}
                      </td>
                    ))}
                  </tr>
                ))}
              </tbody>
            </table>
          </TableScroll>
          <p className="mt-2 text-xs text-ink-3">
            Puan, gol, xG ve şut değerleri maç başı ortalamadır. xG türü: <strong className="font-medium text-ink-2">gerçek</strong> = gerçek xG;{" "}
            <strong className="font-medium text-ink-2">sxG</strong> = şut tabanlı tahmin (sxG)
            {kinds.has("sut_tabanli")
              ? " — gerçek xG değildir: yalnızca geçmiş maçlardan öğrenilen gol ~ şut + isabetli şut regresyonudur."
              : "."}
          </p>
        </>
      ) : (
        <EmptyState title="Form penceresi yok" />
      )}
    </div>
  );
}

