"use client";

import { DASH, dateLong, dateShort, dateTime, modeLabel, timeTR } from "@/lib/format";
import type { Analysis } from "@/lib/types";
import { Badge } from "../ui";

export function MatchHeader({ analysis }: { analysis: Analysis }) {
  const m = analysis.match;
  const played = m?.status === "played" && !!m.score;
  return (
    <section aria-label="Maç bilgisi" className="rounded-xl border border-line bg-surface p-4 sm:p-5">
      <div className="flex flex-wrap items-center gap-x-3 gap-y-1 text-xs text-ink-3">
        <span>
          {m?.league_name ?? DASH} · {m?.country ?? DASH}
        </span>
        <span>Sezon {m?.season ?? DASH}</span>
        <span>
          {dateLong(m?.date)}
          {m?.kickoff_utc ? ` · ${timeTR(m.kickoff_utc)} (TSİ)` : ""}
        </span>
      </div>
      <h1 className="mt-2 grid grid-cols-[minmax(0,1fr)_auto_minmax(0,1fr)] items-center gap-2 text-center sm:gap-4">
        <span className="min-w-0 break-words text-right text-lg font-semibold leading-tight text-ink sm:text-2xl">
          {m?.home?.name ?? DASH}
          <span className="block text-[0.7rem] font-normal text-[#9cc6f7]">Ev sahibi</span>
        </span>
        <span className="tabular rounded-lg bg-surface-3 px-3 py-1.5 text-base font-bold text-ink sm:text-xl" aria-label={played ? "Gerçek skor" : "karşı"}>
          {played ? `${m.score!.home ?? DASH} – ${m.score!.away ?? DASH}` : "vs"}
        </span>
        <span className="min-w-0 break-words text-left text-lg font-semibold leading-tight text-ink sm:text-2xl">
          {m?.away?.name ?? DASH}
          <span className="block text-[0.7rem] font-normal text-[#f29bb2]">Deplasman</span>
        </span>
      </h1>
      {played ? (
        <div className="mt-3 rounded-lg border border-accent/30 bg-accent/10 px-3 py-2 text-sm text-ink">
          <strong className="font-semibold">Gerçek skor: {m.score!.home ?? DASH}–{m.score!.away ?? DASH}</strong>
          {m.score!.ht_home != null && m.score!.ht_away != null ? (
            <span className="text-ink-2"> (ilk yarı {m.score!.ht_home}–{m.score!.ht_away})</span>
          ) : null}
          <p className="mt-0.5 text-xs text-ink-2">
            Bu analiz maç öncesi bilgiyle üretildi; gerçek sonuç yalnızca karşılaştırma için gösterilir ve hiçbir hesapta
            kullanılmadı.
          </p>
        </div>
      ) : null}
      <div className="mt-3 flex flex-wrap items-center gap-2">
        <Badge tone="info">{modeLabel(analysis.analysis_mode)}</Badge>
        {analysis.analysis_basis === "walk_forward_oos" ? (
          <Badge title="Oynanmış maç: tahminler, bu maçtan önce eğitilmiş modellerin örneklem dışı çıktılarıdır">
            Örneklem dışı (walk-forward)
          </Badge>
        ) : analysis.analysis_basis === "live_model" ? (
          <Badge title="Gelecek maç: tüm geçmiş veriyle eğitilmiş güncel (canlı) modeller">
            Canlı model
          </Badge>
        ) : null}
        {m?.result_pending ? (
          <Badge tone="warn" title="Başlama saati geçti; sonuç henüz veri kaynağına yüklenmedi">
            Sonuç bekleniyor
          </Badge>
        ) : null}
        <Badge>Analiz: {dateTime(analysis.generated_at)}</Badge>
        <Badge>Veri kesimi: {dateShort(analysis.data_cutoff)}</Badge>
        {m?.has_odds === false ? <Badge tone="warn">Oran yok</Badge> : null}
      </div>
      {analysis.mode_note ? <p className="mt-2 text-sm text-ink-2">{analysis.mode_note}</p> : null}
    </section>
  );
}
