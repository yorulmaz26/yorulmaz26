"use client";

import { useCallback, useEffect, useRef, useState, useSyncExternalStore } from "react";
import { useData } from "@/components/DataProvider";
import { ApiError, type DataSource } from "./api";
import { getUpdateState, subscribeUpdates } from "./updates";

const updateBusy = () => getUpdateState().busy;
const notBusy = () => false;

// Basit bellek içi önbellek: aynı veri kaynağı + anahtar için tekrar istek atmaz.
const cache = new Map<string, unknown>();

export interface Resource<T> {
  data: T | null;
  error: unknown;
  loading: boolean;
  /** Veri kaynağı henüz çözülmedi ya da çözülemedi. */
  sourceReady: boolean;
  reload: () => void;
}

export function useResource<T>(key: string | null, loader: (src: DataSource) => Promise<T>): Resource<T> {
  const { src, status, epoch, refresh } = useData();
  // Hiç veri yokken ilk veri paketi indiriliyorsa hata yerine yükleniyor gösterilir (ilerleme üst şeritte).
  const downloading = useSyncExternalStore(subscribeUpdates, updateBusy, notBusy);
  const ready = status === "ready" && !!src;
  const fullKey = ready && key ? `${epoch}|${src!.mode}|${src!.base}|${key}` : null;
  const [state, setState] = useState<{ key: string | null; data: T | null; error: unknown; loading: boolean }>(() => ({
    key: null,
    data: null,
    error: null,
    loading: true,
  }));
  const [nonce, setNonce] = useState(0);
  const loaderRef = useRef(loader);
  loaderRef.current = loader;

  useEffect(() => {
    if (!fullKey || !src) return;
    if (cache.has(fullKey)) {
      setState({ key: fullKey, data: cache.get(fullKey) as T, error: null, loading: false });
      return;
    }
    let cancelled = false;
    setState((s) => ({ key: fullKey, data: s.key === fullKey ? s.data : null, error: null, loading: true }));
    loaderRef
      .current(src)
      .then((d) => {
        if (cancelled) return;
        cache.set(fullKey, d);
        setState({ key: fullKey, data: d, error: null, loading: false });
      })
      .catch((e) => {
        if (cancelled) return;
        setState({ key: fullKey, data: null, error: e, loading: false });
      });
    return () => {
      cancelled = true;
    };
  }, [fullKey, src, nonce]);

  const reload = useCallback(() => {
    if (status === "error") {
      refresh();
      return;
    }
    if (fullKey) cache.delete(fullKey);
    setNonce((n) => n + 1);
  }, [fullKey, status, refresh]);

  const current = state.key === fullKey;
  if (status === "error" && key && downloading) {
    return { data: null, error: null, loading: true, sourceReady: false, reload };
  }
  if (status === "error" && key) {
    return {
      data: null,
      error: new ApiError(
        "network",
        "Veri kaynağına bağlanılamadı; ayrıntı sayfanın üstündeki uyarıda. Ayarlar'dan sunucu adresini veya veri modunu kontrol edin.",
        "",
      ),
      loading: false,
      sourceReady: false,
      reload,
    };
  }
  return {
    data: current ? state.data : null,
    error: current ? state.error : null,
    loading: !ready ? status === "resolving" : !key ? false : !current || state.loading,
    sourceReady: ready,
    reload,
  };
}
