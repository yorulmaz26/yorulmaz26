"use client";

// Otomatik veri güncellemesi (docs/GUNCELLEME.md):
// - açılışta, uygulama yeniden öne geldiğinde ve uzun açık kalan oturumlarda periyodik olarak 20 saat kuralını
//   denetler; otomatik güncelleme açıksa sessizce denetler, daha yeni veri varsa indirip kurar;
// - canlı sunucu kullanılıyorsa (ya da veri modu "Canlı" seçiliyse) denetlemez; hiç veri yoksa beklemeden denetler;
// - kurulum ya da gömülü veriye dönüş sonrası veri kaynağını yeniden çözer ve kapatılabilir bir bildirim gösterir.
// Otomatik denetim hataları engelleyici uyarı (role="alert") olarak gösterilmez; Ayarlar'daki
// "Güncellemeler" kartında son denetim sonucu olarak görünür.

import { useCallback, useEffect, useRef, useSyncExternalStore } from "react";
import { dateShort, dateTime } from "@/lib/format";
import {
  checkForUpdate,
  dismissNotice,
  getServerUpdateState,
  getUpdateState,
  initUpdates,
  isCheckDue,
  subscribeUpdates,
  type UpdateState,
} from "@/lib/updates";
import { useData } from "./DataProvider";

export function useUpdateState(): UpdateState {
  return useSyncExternalStore(subscribeUpdates, getUpdateState, getServerUpdateState);
}

/** Hiç veri yokken art arda denemeler arasındaki en kısa süre. */
const NO_DATA_RETRY_MS = 30_000;
/** Açık kalan oturumlarda 20 saat kuralının yoklanma aralığı. */
const POLL_MS = 15 * 60 * 1000;

export function UpdateManager() {
  const data = useData();
  const u = useUpdateState();
  const dataRef = useRef(data);
  dataRef.current = data;
  const lastNoDataAttempt = useRef(0);
  const seenSeq = useRef(u.installSeq);

  useEffect(() => {
    void initUpdates();
  }, []);

  // Yeni paket kuruldu ya da gömülü veriye dönüldü → veri kaynağını yeniden çöz
  useEffect(() => {
    if (u.installSeq === seenSeq.current) return;
    seenSeq.current = u.installSeq;
    dataRef.current.refresh();
  }, [u.installSeq]);

  const evaluate = useCallback(() => {
    const s = getUpdateState();
    const d = dataRef.current;
    if (!s.loaded || !s.supported || !s.auto || s.busy) return;
    if (typeof document !== "undefined" && document.visibilityState === "hidden") return;
    if (d.status === "resolving") return;
    if (d.setting === "live") return; // kullanıcı canlı sunucuyu seçti: anlık görüntü kullanılmaz
    const noData = d.status === "error";
    if (!noData && d.src?.mode === "live") return; // canlı sunucu çalışıyor
    if (noData) {
      const now = Date.now();
      if (now - lastNoDataAttempt.current < NO_DATA_RETRY_MS) return;
      lastNoDataAttempt.current = now;
    } else if (!isCheckDue()) {
      return;
    }
    void checkForUpdate({ manual: false });
  }, []);

  useEffect(() => {
    evaluate();
  }, [evaluate, u.loaded, u.auto, data.status, data.setting, data.src?.mode]);

  useEffect(() => {
    const onVisible = () => {
      if (document.visibilityState === "visible") evaluate();
    };
    document.addEventListener("visibilitychange", onVisible);
    const id = window.setInterval(evaluate, POLL_MS);
    return () => {
      document.removeEventListener("visibilitychange", onVisible);
      window.clearInterval(id);
    };
  }, [evaluate]);

  const n = u.notice;
  return (
    <div
      role="status"
      aria-live="polite"
      className="pointer-events-none fixed inset-x-0 bottom-20 z-40 flex justify-center px-4 md:bottom-6"
    >
      {n ? (
        <div
          data-testid="update-notice"
          className="pointer-events-auto flex w-full max-w-md items-start gap-3 rounded-xl border border-ok/40 bg-surface-2 px-4 py-3 text-sm text-ink shadow-lg shadow-black/40"
        >
          <span aria-hidden className="mt-0.5 text-ok">
            ✓
          </span>
          <div className="min-w-0 flex-1">
            <p className="font-semibold">
              Veriler güncellendi — son maç: {n.data_cutoff ? dateShort(n.data_cutoff) : "bilinmiyor"}
            </p>
            <p className="mt-0.5 text-xs text-ink-3">Veri üretim zamanı: {dateTime(n.generated_at)}</p>
          </div>
          <button
            type="button"
            onClick={dismissNotice}
            aria-label="Bildirimi kapat"
            className="-mr-1 shrink-0 rounded-md px-2 py-0.5 text-ink-2 hover:bg-surface-3 hover:text-ink"
          >
            <span aria-hidden>✕</span>
          </button>
        </div>
      ) : null}
    </div>
  );
}
