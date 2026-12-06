"use client";

import { createContext, useCallback, useContext, useEffect, useMemo, useRef, useState } from "react";
import { ApiError, errorMessage, probeLive, resolveSnapshot, type DataSource } from "@/lib/api";
import { getApiBase, getDataModeSetting, type DataModeSetting } from "@/lib/settings";
import type { Meta } from "@/lib/types";

export type DataStatus = "resolving" | "ready" | "error";

export interface DataState {
  status: DataStatus;
  setting: DataModeSetting;
  src: DataSource | null;
  meta: Meta | null;
  /** Veri kaynağı çözülemediyse kullanıcıya gösterilecek açıklama. */
  error: string | null;
  /** Otomatik modda canlı sunucu denenip başarısız olduysa nedeni. */
  liveFallbackReason: string | null;
  /** Kaynak her değiştiğinde artar (önbellek anahtarları için). */
  epoch: number;
  refresh: () => void;
}

const DataContext = createContext<DataState | null>(null);

export function useData(): DataState {
  const ctx = useContext(DataContext);
  if (!ctx) throw new Error("useData yalnızca DataProvider içinde kullanılabilir");
  return ctx;
}

async function resolve(setting: DataModeSetting, base: string): Promise<{
  src: DataSource;
  meta: Meta | null;
  error: string | null;
  liveFallbackReason: string | null;
}> {
  if (setting === "live") {
    try {
      const meta = await probeLive(base, 10000);
      return { src: { mode: "live", base }, meta, error: null, liveFallbackReason: null };
    } catch (e) {
      return {
        src: { mode: "live", base },
        meta: null,
        error: `Canlı sunucuya ulaşılamadı (${base || "aynı köken"}): ${errorMessage(e)} Ayarlar'dan sunucu adresini kontrol edin.`,
        liveFallbackReason: null,
      };
    }
  }
  if (setting === "snapshot") {
    try {
      const { meta, ref } = await resolveSnapshot();
      return { src: { mode: "snapshot", base: "", snap: ref }, meta, error: null, liveFallbackReason: null };
    } catch (e) {
      return {
        src: { mode: "snapshot", base: "" },
        meta: null,
        error: `Anlık görüntü paketi bulunamadı: ${errorMessage(e)} Bu derlemede anlık görüntü verisi yoksa Ayarlar'dan canlı sunucu kullanın.`,
        liveFallbackReason: null,
      };
    }
  }
  // Otomatik: önce canlı API, olmazsa anlık görüntü
  let liveErr: string;
  try {
    const meta = await probeLive(base, 5000);
    return { src: { mode: "live", base }, meta, error: null, liveFallbackReason: null };
  } catch (e) {
    liveErr = errorMessage(e);
  }
  try {
    const { meta, ref } = await resolveSnapshot();
    return { src: { mode: "snapshot", base: "", snap: ref }, meta, error: null, liveFallbackReason: liveErr };
  } catch (e) {
    const snapErr = e instanceof ApiError ? e.message : errorMessage(e);
    return {
      src: { mode: "live", base },
      meta: null,
      error: `Veri kaynağı bulunamadı. Canlı sunucu (${base || "aynı köken"}): ${liveErr} Anlık görüntü: ${snapErr} Ayarlar sayfasından canlı sunucu adresini girin.`,
      liveFallbackReason: liveErr,
    };
  }
}

export function DataProvider({ children }: { children: React.ReactNode }) {
  const [state, setState] = useState<Omit<DataState, "refresh">>({
    status: "resolving",
    setting: "auto",
    src: null,
    meta: null,
    error: null,
    liveFallbackReason: null,
    epoch: 0,
  });
  const runId = useRef(0);

  const run = useCallback(() => {
    const id = ++runId.current;
    const setting = getDataModeSetting();
    const base = getApiBase();
    setState((s) => ({ ...s, status: "resolving", setting, error: null }));
    resolve(setting, base).then((r) => {
      if (id !== runId.current) return;
      setState((s) => ({
        status: r.error ? "error" : "ready",
        setting,
        src: r.src,
        meta: r.meta,
        error: r.error,
        liveFallbackReason: r.liveFallbackReason,
        epoch: s.epoch + 1,
      }));
    });
  }, []);

  useEffect(() => {
    run();
  }, [run]);

  const value = useMemo<DataState>(() => ({ ...state, refresh: run }), [state, run]);
  return <DataContext.Provider value={value}>{children}</DataContext.Provider>;
}
