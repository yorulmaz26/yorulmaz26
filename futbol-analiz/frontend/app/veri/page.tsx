"use client";

import { useData } from "@/components/DataProvider";
import {
  AvailabilityBadge,
  Badge,
  Card,
  EmptyState,
  ErrorState,
  LoadingCards,
  PageHeader,
  TableScroll,
  cx,
} from "@/components/ui";
import { getDataQuality } from "@/lib/api";
import { DASH, anyValue, dateShort, dateTime, int, isNum, num, pct } from "@/lib/format";
import type { DataQualityReport, IngestRun } from "@/lib/types";
import { useResource } from "@/lib/useResource";
import { SourcesList } from "@/components/SourcesList";

export default function DataPage() {
  const res = useResource("data-quality", getDataQuality);
  const { meta } = useData();
  return (
    <div>
      <PageHeader
        title="Veri kaynakları ve kapsam"
        subtitle={
          <>
            Kaynağı olmayan değişken uydurulmaz; eksikler açıkça işaretlenir.
            {meta?.data_cutoff ? ` Son oynanmış maç: ${dateShort(meta.data_cutoff)}.` : ""}
          </>
        }
      />
      {res.error ? <ErrorState error={res.error} title="Veri kalitesi raporu alınamadı" onRetry={res.reload} /> : null}
      {res.loading ? <LoadingCards count={3} height="h-40" /> : null}
      {res.data ? <DataView data={res.data} /> : null}
    </div>
  );
}

function PctCell({ v }: { v: number | null | undefined }) {
  if (!isNum(v)) return <td className="num text-ink-3">{DASH}</td>;
  const tone = v >= 0.9 ? "bg-ok" : v >= 0.3 ? "bg-warn" : v > 0 ? "bg-bad" : "bg-surface-3";
  return (
    <td className="num">
      <span className="inline-flex items-center justify-end gap-2">
        <span aria-hidden className="relative hidden h-1.5 w-12 overflow-hidden rounded bg-surface-3 sm:inline-block">
          <span className={cx("absolute inset-y-0 left-0", tone)} style={{ width: `${Math.max(0, Math.min(1, v)) * 100}%` }} />
        </span>
        {pct(v, 0)}
      </span>
    </td>
  );
}

function statsSummary(stats: Record<string, unknown> | null | undefined): string {
  if (!stats || typeof stats !== "object") return DASH;
  const entries = Object.entries(stats).slice(0, 6);
  if (!entries.length) return DASH;
  return entries
    .map(([k, v]) => `${k}: ${typeof v === "object" && v !== null ? JSON.stringify(v).slice(0, 60) : anyValue(v)}`)
    .join(" · ");
}

function RunStatus({ run }: { run: IngestRun }) {
  const s = (run.status || "").toLowerCase();
  if (["ok", "success", "done", "completed"].includes(s)) return <Badge tone="ok">✓ {run.status}</Badge>;
  if (["running", "started"].includes(s)) return <Badge tone="info">◷ {run.status}</Badge>;
  if (["partial", "warning"].includes(s)) return <Badge tone="warn">◐ {run.status}</Badge>;
  return <Badge tone="bad">✕ {run.status}</Badge>;
}

function DataView({ data }: { data: DataQualityReport }) {
  const leagues = data.leagues ?? [];
  const vars = data.variables ?? [];
  const runs = data.ingest_runs ?? [];
  return (
    <div className="space-y-4">
      <Card title="Veri kaynakları" subtitle="Durum, atıf ve kullanım koşulları">
        <SourcesList sources={data.sources ?? []} />
      </Card>

      <Card title="Değişken erişilebilirliği" subtitle="Hangi değişken hangi kaynaktan geliyor; olmayanlar modelde kullanılmaz">
        {vars.length ? (
          <TableScroll label="Değişken erişilebilirliği">
            <table className="data-table">
              <thead>
                <tr>
                  <th scope="col">Değişken</th>
                  <th scope="col">Durum</th>
                  <th scope="col">Kaynak</th>
                  <th scope="col">Ayrıntı</th>
                </tr>
              </thead>
              <tbody>
                {vars.map((v) => (
                  <tr key={v.key}>
                    <th scope="row" className="!bg-transparent font-medium text-ink">
                      {v.label}
                    </th>
                    <td>
                      <AvailabilityBadge status={v.status} />
                    </td>
                    <td className="whitespace-nowrap text-ink-2">{v.source ?? DASH}</td>
                    <td className="min-w-[14rem] text-ink-2">{v.detail ?? DASH}</td>
                  </tr>
                ))}
              </tbody>
            </table>
          </TableScroll>
        ) : (
          <EmptyState title="Değişken listesi yok" />
        )}
      </Card>

      <Card title="Lig kapsamı" subtitle="Oynanmış maçlar içinde ilgili verinin bulunduğu maç oranı">
        {leagues.length ? (
          <TableScroll label="Lig kapsam tablosu" className="max-h-[32rem] overflow-y-auto">
            <table className="data-table">
              <thead>
                <tr>
                  <th scope="col">Lig</th>
                  <th scope="col" className="num">
                    Sezon
                  </th>
                  <th scope="col" className="num">
                    Maç
                  </th>
                  <th scope="col" className="num">
                    İstatistik
                  </th>
                  <th scope="col" className="num">
                    xG
                  </th>
                  <th scope="col" className="num">
                    Erken oran
                  </th>
                  <th scope="col" className="num">
                    Kapanış oranı
                  </th>
                  <th scope="col" className="num">
                    Ort. şirket
                  </th>
                </tr>
              </thead>
              <tbody>
                {leagues.map((l) => (
                  <tr key={l.code}>
                    <th scope="row" className="!bg-transparent whitespace-nowrap font-medium text-ink">
                      {l.name} <span className="text-xs font-normal text-ink-3">{l.code}</span>
                    </th>
                    <td className="num">{int(l.seasons)}</td>
                    <td className="num">{int(l.matches)}</td>
                    <PctCell v={l.with_stats} />
                    <PctCell v={l.with_xg} />
                    <PctCell v={l.with_early_odds} />
                    <PctCell v={l.with_closing_odds} />
                    <td className="num" title={l.bookmakers_avg_phase === "closing" ? "Erken oran yok; kapanış oranlarındaki ortalama" : undefined}>
                      {num(l.bookmakers_avg, 1)}
                      {l.bookmakers_avg_phase === "closing" ? <span className="text-ink-3"> (kapanış)</span> : null}
                    </td>
                  </tr>
                ))}
              </tbody>
            </table>
          </TableScroll>
        ) : (
          <EmptyState title="Lig kapsam verisi yok" />
        )}
      </Card>

      <Card title="Son yükleme kayıtları" subtitle="Veri toplama (ingest) çalıştırmaları">
        {runs.length ? (
          <TableScroll label="Son yükleme kayıtları">
            <table className="data-table">
              <thead>
                <tr>
                  <th scope="col">Kaynak</th>
                  <th scope="col">Başlangıç</th>
                  <th scope="col">Bitiş</th>
                  <th scope="col">Durum</th>
                  <th scope="col">Özet</th>
                </tr>
              </thead>
              <tbody>
                {runs.map((r, i) => (
                  <tr key={i}>
                    <td className="whitespace-nowrap font-medium text-ink">{r.source}</td>
                    <td className="whitespace-nowrap">{dateTime(r.started_at)}</td>
                    <td className="whitespace-nowrap">{dateTime(r.finished_at)}</td>
                    <td>
                      <RunStatus run={r} />
                    </td>
                    <td className="min-w-[16rem] text-xs text-ink-2">{statsSummary(r.stats)}</td>
                  </tr>
                ))}
              </tbody>
            </table>
          </TableScroll>
        ) : (
          <EmptyState title="Yükleme kaydı yok" />
        )}
      </Card>
    </div>
  );
}
