"use client";

import Link from "next/link";
import { useRouter, useSearchParams } from "next/navigation";
import { Suspense, useEffect, useMemo, useState } from "react";
import { useData } from "@/components/DataProvider";
import {
  Badge,
  Card,
  EmptyState,
  ErrorState,
  LoadingBlock,
  LoadingCards,
  PageHeader,
  Segmented,
  Skeleton,
  cx,
} from "@/components/ui";
import { getLeagues, getMatches, getTeams } from "@/lib/api";
import { DASH, dateLong, dateShort, dateTime, int, localDateKey, timeTR } from "@/lib/format";
import { getLastLeague, setLastLeague } from "@/lib/settings";
import type { League, Match, MatchStatusFilter } from "@/lib/types";
import { useResource } from "@/lib/useResource";

export default function HomePage() {
  return (
    <Suspense fallback={<LoadingCards count={3} />}>
      <Home />
    </Suspense>
  );
}

function groupByCountry(leagues: League[]): { country: string; leagues: League[] }[] {
  const map = new Map<string, League[]>();
  for (const l of leagues) {
    const c = l.country || "Diğer";
    if (!map.has(c)) map.set(c, []);
    map.get(c)!.push(l);
  }
  const groups = [...map.entries()].map(([country, ls]) => ({ country, leagues: ls }));
  // Türkiye ligleri en üstte; diğerleri API sırasında
  groups.sort((a, b) => (a.country === "Türkiye" ? -1 : b.country === "Türkiye" ? 1 : 0));
  return groups;
}

function pickDefaultLeague(leagues: League[]): string | null {
  if (!leagues.length) return null;
  const last = getLastLeague();
  if (last && leagues.some((l) => l.code === last)) return last;
  const tr = leagues.find((l) => l.country === "Türkiye" && l.n_upcoming > 0);
  if (tr) return tr.code;
  const up = leagues.find((l) => l.n_upcoming > 0);
  return (up ?? leagues[0]).code;
}

function Home() {
  const router = useRouter();
  const params = useSearchParams();
  const { meta } = useData();
  const leaguesRes = useResource("leagues", getLeagues);
  const leagues = useMemo(() => leaguesRes.data ?? [], [leaguesRes.data]);

  const paramLeague = params.get("lig");
  const teamParam = params.get("takim");
  const status: MatchStatusFilter = params.get("durum") === "oynanmis" ? "played" : "upcoming";

  const [fallbackLeague, setFallbackLeague] = useState<string | null>(null);
  useEffect(() => {
    if (leagues.length && !paramLeague) setFallbackLeague(pickDefaultLeague(leagues));
  }, [leagues, paramLeague]);

  const leagueCode = paramLeague && leagues.some((l) => l.code === paramLeague) ? paramLeague : leagues.length ? fallbackLeague : null;
  const league = leagues.find((l) => l.code === leagueCode) ?? null;
  const teamId = teamParam && /^\d+$/.test(teamParam) ? Number(teamParam) : null;

  const update = (next: { lig?: string; takim?: number | null; durum?: MatchStatusFilter }) => {
    const q = new URLSearchParams();
    const lig = next.lig ?? leagueCode;
    if (lig) q.set("lig", lig);
    const t = next.takim === undefined ? teamId : next.takim;
    if (t != null && (next.lig === undefined || next.lig === leagueCode)) q.set("takim", String(t));
    const d = next.durum ?? status;
    if (d === "played") q.set("durum", "oynanmis");
    if (next.lig) setLastLeague(next.lig);
    router.replace(`/?${q.toString()}`, { scroll: false });
  };

  const teamsRes = useResource(leagueCode ? `teams:${leagueCode}` : null, (src) => getTeams(src, leagueCode!));
  const matchesRes = useResource(leagueCode ? `matches:${leagueCode}:${teamId ?? ""}:${status}` : null, (src) =>
    getMatches(src, { league: leagueCode!, teamId, status }),
  );

  return (
    <div>
      <PageHeader
        title="Maçlar"
        subtitle={
          meta ? (
            <span className="flex flex-wrap gap-x-4 gap-y-1">
              <span>Son oynanmış maç: {dateShort(meta.data_cutoff)}</span>
              <span>Modeller eğitildi: {dateTime(meta.models_trained_at)}</span>
            </span>
          ) : (
            "Lig, takım ve maç seçin."
          )
        }
      />

      {leaguesRes.error ? (
        <ErrorState error={leaguesRes.error} title="Lig listesi yüklenemedi" onRetry={leaguesRes.reload} />
      ) : null}

      <div className="grid gap-5 lg:grid-cols-[19rem_minmax(0,1fr)]">
        <aside className="min-w-0">
          <LeaguePicker
            leagues={leagues}
            loading={leaguesRes.loading}
            value={leagueCode}
            onChange={(c) => update({ lig: c, takim: null })}
          />
        </aside>

        <div className="min-w-0 space-y-4">
          {league ? <LeagueCard league={league} /> : leaguesRes.loading ? <Skeleton className="h-24 w-full rounded-xl" /> : null}

          {leagueCode ? (
            <div className="flex flex-wrap items-end gap-3">
              <div className="min-w-0 flex-1 basis-56">
                <label htmlFor="takim" className="mb-1 block text-xs font-medium text-ink-2">
                  Takım (isteğe bağlı filtre)
                </label>
                <select
                  id="takim"
                  value={teamId ?? ""}
                  onChange={(e) => update({ takim: e.target.value ? Number(e.target.value) : null })}
                  disabled={teamsRes.loading || !!teamsRes.error}
                  className="w-full rounded-lg border border-line bg-surface px-3 py-2 text-sm text-ink disabled:opacity-60"
                >
                  <option value="">Tüm takımlar</option>
                  {(teamsRes.data ?? []).map((t) => (
                    <option key={t.id} value={t.id}>
                      {t.name}
                      {t.n_upcoming ? ` (${t.n_upcoming} yaklaşan)` : ""}
                    </option>
                  ))}
                </select>
                {teamsRes.error ? (
                  <p className="mt-1 text-xs text-bad">Takım listesi alınamadı: {String((teamsRes.error as Error).message)}</p>
                ) : null}
              </div>
              <Segmented<MatchStatusFilter>
                label="Maç durumu"
                value={status}
                onChange={(v) => update({ durum: v })}
                options={[
                  { value: "upcoming", label: "Yaklaşan maçlar" },
                  { value: "played", label: "Oynanmış maçlar" },
                ]}
              />
            </div>
          ) : null}

          {leagueCode ? (
            <MatchList
              status={status}
              loading={matchesRes.loading}
              error={matchesRes.error}
              matches={matchesRes.data}
              onRetry={matchesRes.reload}
              filtered={teamId != null}
            />
          ) : !leaguesRes.loading && !leaguesRes.error && leagues.length === 0 ? (
            <EmptyState title="Lig verisi yok">Veri kaynağında henüz lig bulunmuyor.</EmptyState>
          ) : null}
        </div>
      </div>
    </div>
  );
}

function CoverageBadges({ league, compact }: { league: League; compact?: boolean }) {
  const items = [
    { ok: league.has_stats, label: "İstatistik" },
    { ok: league.has_xg, label: "xG" },
    { ok: league.has_closing_odds, label: "Kapanış oranı" },
  ];
  return (
    <span className="flex flex-wrap gap-1">
      {items.map((it) => (
        <Badge
          key={it.label}
          tone={it.ok ? "ok" : "neutral"}
          className={compact ? "px-1.5 text-[0.65rem]" : undefined}
          title={`${it.label}: ${it.ok ? "var" : "yok"}`}
        >
          <span aria-hidden>{it.ok ? "✓" : "✕"}</span>
          <span className={it.ok ? "" : "line-through decoration-1"}>{it.label}</span>
          <span className="sr-only">{it.ok ? " var" : " yok"}</span>
        </Badge>
      ))}
    </span>
  );
}

function LeagueCard({ league }: { league: League }) {
  return (
    <div className="rounded-xl border border-line bg-surface p-4">
      <div className="flex flex-wrap items-start justify-between gap-2">
        <div className="min-w-0">
          <div className="text-xs text-ink-3">
            {league.country} · {league.tier ? `${league.tier}. seviye` : DASH}
            {league.kind === "extra" ? " · ek lig" : ""}
          </div>
          <h2 className="truncate text-lg font-semibold text-ink">{league.name}</h2>
        </div>
        <CoverageBadges league={league} />
      </div>
      <dl className="mt-3 grid grid-cols-3 gap-2 text-sm">
        <div>
          <dt className="text-xs text-ink-3">Yaklaşan</dt>
          <dd className="font-semibold text-ink">{int(league.n_upcoming)}</dd>
        </div>
        <div>
          <dt className="text-xs text-ink-3">Oynanmış maç</dt>
          <dd className="font-semibold text-ink">{int(league.n_matches)}</dd>
        </div>
        <div>
          <dt className="text-xs text-ink-3">Sezonlar</dt>
          <dd className="font-semibold text-ink">
            {league.first_season ?? DASH} – {league.last_season ?? DASH}
          </dd>
        </div>
      </dl>
    </div>
  );
}

function LeaguePicker({
  leagues,
  loading,
  value,
  onChange,
}: {
  leagues: League[];
  loading: boolean;
  value: string | null;
  onChange: (code: string) => void;
}) {
  const [q, setQ] = useState("");
  const groups = useMemo(() => groupByCountry(leagues), [leagues]);
  const filtered = useMemo(() => {
    const s = q.trim().toLocaleLowerCase("tr-TR");
    if (!s) return groups;
    return groups
      .map((g) => ({
        ...g,
        leagues: g.leagues.filter(
          (l) =>
            l.name.toLocaleLowerCase("tr-TR").includes(s) ||
            l.country.toLocaleLowerCase("tr-TR").includes(s) ||
            l.code.toLocaleLowerCase("tr-TR").includes(s),
        ),
      }))
      .filter((g) => g.leagues.length);
  }, [groups, q]);

  if (loading && !leagues.length) {
    return (
      <div className="space-y-2">
        <Skeleton className="h-10 w-full" />
        <div className="hidden space-y-2 lg:block">
          <LoadingBlock lines={8} label="Ligler yükleniyor…" />
        </div>
      </div>
    );
  }
  if (!leagues.length) return null;

  return (
    <>
      {/* Telefon / tablet: ülke gruplu açılır liste */}
      <div className="lg:hidden">
        <label htmlFor="lig-sec" className="mb-1 block text-xs font-medium text-ink-2">
          Lig
        </label>
        <select
          id="lig-sec"
          value={value ?? ""}
          onChange={(e) => e.target.value && onChange(e.target.value)}
          className="w-full rounded-lg border border-line bg-surface px-3 py-2.5 text-sm text-ink"
        >
          {groups.map((g) => (
            <optgroup key={g.country} label={g.country}>
              {g.leagues.map((l) => (
                <option key={l.code} value={l.code}>
                  {l.name}
                  {l.n_upcoming ? ` — ${l.n_upcoming} yaklaşan` : ""}
                </option>
              ))}
            </optgroup>
          ))}
        </select>
      </div>

      {/* Masaüstü: kapsam rozetli lig kartları */}
      <div className="hidden rounded-xl border border-line bg-surface lg:block">
        <div className="border-b border-line p-3">
          <label htmlFor="lig-ara" className="mb-1 block text-xs font-medium text-ink-2">
            Lig seçimi
          </label>
          <input
            id="lig-ara"
            type="search"
            value={q}
            onChange={(e) => setQ(e.target.value)}
            placeholder="Lig veya ülke ara…"
            className="w-full rounded-lg border border-line bg-bg px-3 py-2 text-sm text-ink placeholder:text-ink-3"
          />
        </div>
        <div className="max-h-[calc(100dvh-14rem)] overflow-y-auto p-2" aria-label="Ligler">
          {filtered.map((g) => (
            <div key={g.country} role="group" aria-label={g.country} className="mb-2">
              <div className="px-2 pb-1 pt-2 text-[0.7rem] font-semibold uppercase tracking-wide text-ink-3">{g.country}</div>
              <div className="space-y-1">
                {g.leagues.map((l) => {
                  const sel = l.code === value;
                  return (
                    <button
                      key={l.code}
                      type="button"
                      aria-pressed={sel}
                      onClick={() => onChange(l.code)}
                      className={cx(
                        "w-full rounded-lg border px-2.5 py-2 text-left transition-colors",
                        sel ? "border-accent/60 bg-surface-3" : "border-transparent hover:border-line hover:bg-surface-2",
                      )}
                    >
                      <div className="flex items-center justify-between gap-2">
                        <span className="truncate text-sm font-medium text-ink">{l.name}</span>
                        <span
                          className={cx(
                            "tabular shrink-0 rounded-full px-1.5 text-[0.7rem]",
                            l.n_upcoming ? "bg-accent/15 text-accent" : "text-ink-3",
                          )}
                          title="Yaklaşan maç sayısı"
                        >
                          {l.n_upcoming}
                        </span>
                      </div>
                      <div className="mt-1">
                        <CoverageBadges league={l} compact />
                      </div>
                    </button>
                  );
                })}
              </div>
            </div>
          ))}
          {!filtered.length ? <p className="p-3 text-sm text-ink-3">Eşleşen lig yok.</p> : null}
        </div>
      </div>
    </>
  );
}

function MatchList({
  status,
  loading,
  error,
  matches,
  onRetry,
  filtered,
}: {
  status: MatchStatusFilter;
  loading: boolean;
  error: unknown;
  matches: Match[] | null;
  onRetry: () => void;
  filtered: boolean;
}) {
  const groups = useMemo(() => {
    const map = new Map<string, Match[]>();
    for (const m of matches ?? []) {
      const k = localDateKey(m.date, m.kickoff_utc);
      if (!map.has(k)) map.set(k, []);
      map.get(k)!.push(m);
    }
    return [...map.entries()];
  }, [matches]);

  if (error) return <ErrorState error={error} title="Maçlar yüklenemedi" onRetry={onRetry} />;
  if (loading) return <LoadingCards count={4} height="h-16" />;
  if (!matches || !matches.length) {
    return (
      <EmptyState title={status === "upcoming" ? "Yaklaşan maç yok" : "Oynanmış maç yok"}>
        {status === "upcoming"
          ? `Bu ${filtered ? "takım" : "lig"} için kaynakta yayımlanmış gelecek maç bulunmuyor.`
          : `Bu ${filtered ? "takım" : "lig"} için listelenecek oynanmış maç yok.`}
      </EmptyState>
    );
  }
  return (
    <Card
      title={status === "upcoming" ? "Yaklaşan maçlar" : "Oynanmış maçlar"}
      subtitle={
        status === "upcoming"
          ? "Saatler Türkiye saatiyle (Europe/Istanbul)."
          : "Oynanmış maçların analizi maç öncesi bilgiyle yeniden üretilir; skor yalnızca karşılaştırma içindir."
      }
      bodyClassName="p-2 sm:p-3"
    >
      <div className="space-y-4">
        {groups.map(([day, ms]) => (
          <section key={day} aria-label={dateLong(day)}>
            <h3 className="px-2 pb-1.5 text-xs font-semibold text-ink-2">{dateLong(day)}</h3>
            <ul className="space-y-1.5">
              {ms.map((m) => (
                <li key={m.id}>
                  <MatchRow m={m} />
                </li>
              ))}
            </ul>
          </section>
        ))}
      </div>
    </Card>
  );
}

function MatchRow({ m }: { m: Match }) {
  const played = m.status === "played";
  const body = (
    <div className="grid grid-cols-[3.25rem_minmax(0,1fr)_auto] items-center gap-2 sm:gap-3">
      <div className="tabular text-sm font-semibold text-ink-2">{m.kickoff_utc ? timeTR(m.kickoff_utc) : "—"}</div>
      <div className="min-w-0">
        <div className="flex min-w-0 items-center gap-2">
          <span className="truncate text-sm font-medium text-ink">{m.home?.name ?? DASH}</span>
          {played && m.score ? (
            <span className="tabular ml-auto shrink-0 font-semibold text-ink">{m.score.home ?? DASH}</span>
          ) : null}
        </div>
        <div className="flex min-w-0 items-center gap-2">
          <span className="truncate text-sm font-medium text-ink">{m.away?.name ?? DASH}</span>
          {played && m.score ? (
            <span className="tabular ml-auto shrink-0 font-semibold text-ink">{m.score.away ?? DASH}</span>
          ) : null}
        </div>
      </div>
      <div className="flex flex-col items-end gap-1">
        <Badge tone={m.has_odds ? "info" : "neutral"} title={m.has_odds ? "Oran verisi var" : "Oran verisi yok"}>
          <span aria-hidden>{m.has_odds ? "✓" : "✕"}</span> Oran
        </Badge>
        {m.has_analysis == null ? (
          <Badge tone="neutral" title="Analiz durumu bilinmiyor; açıldığında üretilmeye çalışılır">
            <span aria-hidden>?</span> Analiz
          </Badge>
        ) : (
          <Badge tone={m.has_analysis ? "ok" : "neutral"} title={m.has_analysis ? "Analiz var" : "Analiz yok"}>
            <span aria-hidden>{m.has_analysis ? "✓" : "✕"}</span> Analiz
          </Badge>
        )}
        {m.result_pending ? (
          <Badge tone="warn" title="Başlama saati geçti; sonuç henüz veri kaynağına yüklenmedi">
            Sonuç bekleniyor
          </Badge>
        ) : null}
      </div>
    </div>
  );
  const label = `${m.home?.name ?? ""} – ${m.away?.name ?? ""}, ${dateShort(m.date)}${m.kickoff_utc ? ` ${timeTR(m.kickoff_utc)}` : ""}${
    played && m.score ? `, skor ${m.score.home}-${m.score.away}` : ""
  }`;
  if (m.has_analysis === false) {
    return (
      <div className="rounded-lg border border-line/60 bg-bg/40 px-3 py-2 opacity-80" aria-label={`${label} (analiz yok)`}>
        {body}
      </div>
    );
  }
  return (
    <Link
      href={`/mac/?id=${m.id}`}
      aria-label={`${label} — analizi aç`}
      className="block rounded-lg border border-line bg-surface-2 px-3 py-2 transition-colors hover:border-line-strong hover:bg-surface-3"
      data-testid="match-link"
    >
      {body}
    </Link>
  );
}
