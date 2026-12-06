"use client";

import Link from "next/link";
import { useRouter, useSearchParams } from "next/navigation";
import { Suspense } from "react";
import { ComparisonPanel } from "@/components/match/ComparisonPanel";
import { MatchHeader } from "@/components/match/MatchHeader";
import { ModelATab } from "@/components/match/ModelATab";
import { ModelBTab } from "@/components/match/ModelBTab";
import { Disclaimer, EmptyState, ErrorState, LoadingCards, Segmented, Skeleton, TabPanel, Tabs } from "@/components/ui";
import { getAnalysis } from "@/lib/api";
import type { AnalysisMode } from "@/lib/types";
import { useResource } from "@/lib/useResource";

export default function MatchPage() {
  return (
    <Suspense fallback={<LoadingCards count={3} />}>
      <MatchView />
    </Suspense>
  );
}

function MatchView() {
  const params = useSearchParams();
  const router = useRouter();
  const idRaw = params.get("id");
  const id = idRaw && /^\d+$/.test(idRaw) ? Number(idRaw) : null;
  const mode: AnalysisMode = params.get("mod") === "kapanis" ? "closing" : "early";
  const tab = params.get("sekme") === "b" ? "b" : "a";

  const res = useResource(id != null ? `analysis:${id}:${mode}` : null, (src) => getAnalysis(src, id!, mode));

  const setParam = (k: string, v: string | null) => {
    const q = new URLSearchParams(params.toString());
    if (v === null) q.delete(k);
    else q.set(k, v);
    router.replace(`/mac/?${q.toString()}`, { scroll: false });
  };

  if (id == null) {
    return (
      <EmptyState title="Maç seçilmedi">
        Adres geçerli bir maç kimliği içermiyor.{" "}
        <Link href="/" className="text-accent underline underline-offset-2">
          Maç listesine dön
        </Link>
      </EmptyState>
    );
  }

  const a = res.data;

  return (
    <div className="space-y-4">
      <nav aria-label="Konum" className="text-sm">
        <Link href={a ? `/?lig=${encodeURIComponent(a.match.league_code)}` : "/"} className="text-ink-2 hover:text-ink">
          ← Maçlar
        </Link>
      </nav>

      <div className="flex flex-wrap items-center justify-between gap-3">
        <Segmented<AnalysisMode>
          label="Analiz modu"
          value={mode}
          onChange={(v) => setParam("mod", v === "closing" ? "kapanis" : null)}
          options={[
            { value: "early", label: "Erken analiz", title: "Yalnızca erken (maçtan 1–4 gün önce toplanan) oranlar" },
            { value: "closing", label: "Kapanış analizi", title: "Erken + kapanış oranları ve oran hareketi" },
          ]}
        />
        {res.loading && a ? <span className="text-xs text-ink-3">Güncelleniyor…</span> : null}
      </div>

      <Disclaimer text={a?.disclaimer ?? null} />

      {res.error ? (
        <ErrorState
          error={res.error}
          title={mode === "closing" ? "Kapanış analizi alınamadı" : "Analiz alınamadı"}
          onRetry={res.reload}
        />
      ) : null}

      {res.loading && !a ? (
        <div className="space-y-4" role="status" aria-busy="true">
          <span className="sr-only">Analiz yükleniyor…</span>
          <Skeleton className="h-32 w-full rounded-xl" />
          <Skeleton className="h-72 w-full rounded-xl" />
          <Skeleton className="h-12 w-full rounded-xl" />
        </div>
      ) : null}

      {a ? (
        <>
          <MatchHeader analysis={a} />
          <ComparisonPanel analysis={a} />
          <div className="space-y-4 pt-2">
            <Tabs
              label="Model ayrıntıları"
              idPrefix="model"
              active={tab}
              onChange={(t) => setParam("sekme", t === "b" ? "b" : null)}
              tabs={[
                { id: "a", label: "MODEL A: İstatistiksel Analiz" },
                { id: "b", label: "MODEL B: İstatistik + Oran Örüntüsü" },
              ]}
            />
            {tab === "a" ? (
              <TabPanel idPrefix="model" id="a">
                <ModelATab analysis={a} />
              </TabPanel>
            ) : (
              <TabPanel idPrefix="model" id="b">
                <ModelBTab analysis={a} />
              </TabPanel>
            )}
          </div>
          <Disclaimer text="Oran örüntüleri geçmişte gözlenen istatistiksel ilişkilerdir; gelecekte tekrar etmeyebilir." />
        </>
      ) : null}
    </div>
  );
}
