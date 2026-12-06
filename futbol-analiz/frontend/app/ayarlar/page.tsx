"use client";

import { useEffect, useState } from "react";
import { useData } from "@/components/DataProvider";
import { SourcesList } from "@/components/SourcesList";
import { UpdatesCard } from "@/components/UpdatesCard";
import { Badge, Card, Disclaimer, EmptyState, KeyValues, PageHeader, cx } from "@/components/ui";
import { errorMessage, probeLive } from "@/lib/api";
import { dateShort, dateTime } from "@/lib/format";
import {
  APP_VERSION,
  DATA_MODE_LABELS,
  DEFAULT_API_BASE,
  getDataModeSetting,
  getStoredApiBase,
  isValidApiBase,
  normalizeApiBase,
  setDataModeSetting,
  setStoredApiBase,
  type DataModeSetting,
} from "@/lib/settings";
import type { Meta } from "@/lib/types";

const MODE_HELP: Record<DataModeSetting, string> = {
  auto: "Canlı sunucuya ulaşılabiliyorsa canlı veri, ulaşılamıyorsa anlık görüntü (uygulamayla gelen ya da günlük güncellemeyle indirilen, hangisi yeniyse) kullanılır.",
  live: "Her zaman aşağıdaki sunucunun API'si kullanılır. Sunucu yoksa sayfalar hata gösterir; veri güncellemesi denetlenmez.",
  snapshot: "Gerçek veriyle üretilmiş, tarihi gösterilen anlık görüntü paketi kullanılır (sunucusuz inceleme): uygulamayla gelen ya da indirilen günlük güncelleme, hangisi yeniyse.",
};

type TestState = { kind: "idle" } | { kind: "running" } | { kind: "ok"; meta: Meta; url: string } | { kind: "error"; message: string; url: string };

export default function SettingsPage() {
  const data = useData();
  const [mode, setMode] = useState<DataModeSetting>("auto");
  const [url, setUrl] = useState("");
  const [saved, setSaved] = useState(false);
  const [test, setTest] = useState<TestState>({ kind: "idle" });

  useEffect(() => {
    setMode(getDataModeSetting());
    setUrl(getStoredApiBase() ?? DEFAULT_API_BASE);
  }, []);

  const valid = isValidApiBase(url);

  const save = () => {
    if (!valid) return;
    setDataModeSetting(mode);
    setStoredApiBase(url.trim() ? normalizeApiBase(url) : "");
    setSaved(true);
    data.refresh();
    setTimeout(() => setSaved(false), 2500);
  };

  const reset = () => {
    setMode("auto");
    setUrl(DEFAULT_API_BASE);
    setDataModeSetting("auto");
    setStoredApiBase("");
    data.refresh();
  };

  const runTest = async () => {
    const base = normalizeApiBase(url);
    const target = `${base}/api/meta`;
    setTest({ kind: "running" });
    try {
      const meta = await probeLive(base, 8000);
      setTest({ kind: "ok", meta, url: target });
    } catch (e) {
      setTest({ kind: "error", message: errorMessage(e), url: target });
    }
  };

  const active = data.src;
  const meta = data.meta;

  return (
    <div className="space-y-4">
      <PageHeader title="Ayarlar" subtitle="Veri modu, canlı sunucu adresi, veri güncellemeleri ve uygulama bilgileri" />

      <Card title="Veri modu">
        <fieldset>
          <legend className="sr-only">Veri modu seçimi</legend>
          <div className="grid gap-2 md:grid-cols-3">
            {(Object.keys(DATA_MODE_LABELS) as DataModeSetting[]).map((m) => (
              <label
                key={m}
                className={cx(
                  "flex cursor-pointer gap-3 rounded-lg border p-3 transition-colors",
                  mode === m ? "border-accent/60 bg-surface-3" : "border-line hover:bg-surface-2",
                )}
              >
                <input
                  type="radio"
                  name="veri-modu"
                  value={m}
                  checked={mode === m}
                  onChange={() => setMode(m)}
                  className="mt-1 h-4 w-4 accent-[#6cb6ff]"
                />
                <span>
                  <span className="block text-sm font-semibold text-ink">{DATA_MODE_LABELS[m]}</span>
                  <span className="mt-0.5 block text-xs text-ink-2">{MODE_HELP[m]}</span>
                </span>
              </label>
            ))}
          </div>
        </fieldset>
      </Card>

      <Card title="Canlı sunucu" subtitle="FastAPI sunucusunun kök adresi (uç noktalar /api/... altında)">
        <div className="space-y-3">
          <div>
            <label htmlFor="api-base" className="mb-1 block text-xs font-medium text-ink-2">
              Sunucu adresi
            </label>
            <input
              id="api-base"
              type="url"
              inputMode="url"
              autoComplete="off"
              spellCheck={false}
              value={url}
              onChange={(e) => {
                setUrl(e.target.value);
                setTest({ kind: "idle" });
              }}
              placeholder="http://192.168.1.20:8000"
              aria-invalid={!valid}
              aria-describedby="api-base-help"
              className={cx(
                "w-full rounded-lg border bg-bg px-3 py-2 text-sm text-ink placeholder:text-ink-3",
                valid ? "border-line" : "border-bad",
              )}
            />
            <p id="api-base-help" className="mt-1 text-xs text-ink-3">
              Boş bırakılırsa {DEFAULT_API_BASE ? `derleme varsayılanı (${DEFAULT_API_BASE})` : "uygulamanın kendi adresi (aynı köken)"}{" "}
              kullanılır. Telefon ve sunucu aynı ağda olmalıdır.
              {!valid ? <span className="ml-1 text-bad">Geçersiz adres.</span> : null}
            </p>
          </div>
          <div className="flex flex-wrap gap-2">
            <button
              type="button"
              onClick={runTest}
              disabled={test.kind === "running" || !valid}
              className="rounded-lg border border-line-strong bg-surface-2 px-3.5 py-2 text-sm font-medium text-ink hover:bg-surface-3 disabled:opacity-50"
            >
              {test.kind === "running" ? "Test ediliyor…" : "Bağlantıyı test et"}
            </button>
            <button
              type="button"
              onClick={save}
              disabled={!valid}
              className="rounded-lg bg-accent px-3.5 py-2 text-sm font-semibold text-bg hover:brightness-110 disabled:opacity-50"
            >
              Kaydet ve uygula
            </button>
            <button
              type="button"
              onClick={reset}
              className="rounded-lg px-3.5 py-2 text-sm text-ink-2 hover:bg-surface-2 hover:text-ink"
            >
              Varsayılana dön
            </button>
          </div>
          <div aria-live="polite">
            {saved ? <p className="text-sm text-ok">✓ Ayarlar kaydedildi; veri kaynağı yeniden denetleniyor.</p> : null}
            {test.kind === "ok" ? (
              <div className="rounded-lg border border-ok/40 bg-ok/10 px-3 py-2 text-sm text-ink" data-testid="connection-ok">
                <strong className="font-semibold text-ok">✓ Bağlantı başarılı.</strong>{" "}
                {test.meta.app} {test.meta.version} · veri modu: {test.meta.data_mode === "snapshot" ? "anlık görüntü" : "canlı"} ·
                son oynanmış maç: {dateShort(test.meta.data_cutoff)}
                <div className="mt-0.5 break-all text-xs text-ink-3">{test.url}</div>
              </div>
            ) : null}
            {test.kind === "error" ? (
              <div role="alert" className="rounded-lg border border-bad/40 bg-bad/10 px-3 py-2 text-sm text-ink">
                <strong className="font-semibold text-bad">✕ Bağlantı kurulamadı.</strong> {test.message}
                <div className="mt-0.5 break-all text-xs text-ink-3">{test.url}</div>
              </div>
            ) : null}
          </div>
        </div>
      </Card>

      <Card title="Etkin veri kaynağı">
        <KeyValues
          items={[
            {
              k: "Durum",
              v:
                data.status === "resolving" ? (
                  <Badge tone="info">Denetleniyor…</Badge>
                ) : data.status === "error" ? (
                  <Badge tone="bad">Bağlantı yok</Badge>
                ) : active?.mode === "snapshot" ? (
                  <Badge tone="warn">Anlık görüntü</Badge>
                ) : (
                  <Badge tone="ok">Canlı</Badge>
                ),
            },
            { k: "Ayar", v: DATA_MODE_LABELS[data.setting] },
            {
              k: "Anlık görüntü",
              v:
                data.status === "ready" && active?.mode === "snapshot" ? (
                  active.snap?.origin === "downloaded" ? (
                    <span data-testid="active-snapshot-origin">İndirilen güncelleme</span>
                  ) : (
                    <span data-testid="active-snapshot-origin">Gömülü (uygulamayla gelen)</span>
                  )
                ) : (
                  "—"
                ),
            },
            { k: "Sunucu", v: active?.mode === "live" ? active.base || "aynı köken" : "—" },
            { k: "Veri üretim zamanı", v: dateTime(meta?.generated_at) },
            { k: "Son oynanmış maç", v: dateShort(meta?.data_cutoff) },
            { k: "Modeller eğitildi", v: dateTime(meta?.models_trained_at) },
          ]}
        />
        {data.error ? <p className="mt-3 text-sm text-bad">{data.error}</p> : null}
        {data.liveFallbackReason && active?.mode === "snapshot" ? (
          <p className="mt-3 text-xs text-ink-3">Canlı sunucu denemesi: {data.liveFallbackReason}</p>
        ) : null}
      </Card>

      <UpdatesCard />

      <Card title="Uygulama">
        <KeyValues
          items={[
            { k: "Arayüz sürümü", v: APP_VERSION },
            { k: "Sunucu / paket sürümü", v: meta?.version ?? "—" },
            { k: "Uygulama", v: meta?.app ?? "Çift Modelli Futbol Analiz" },
          ]}
        />
      </Card>

      <Card title="Veri kaynakları ve atıf">
        {meta?.sources?.length ? (
          <SourcesList sources={meta.sources} />
        ) : (
          <EmptyState title="Kaynak bilgisi yok">Veri kaynağına bağlanıldığında atıf bilgileri burada görünür.</EmptyState>
        )}
      </Card>

      <Disclaimer text={meta?.disclaimer ?? null} />
    </div>
  );
}
