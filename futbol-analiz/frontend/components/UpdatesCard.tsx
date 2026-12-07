"use client";

// Ayarlar > "Güncellemeler" kartı: etkin veri (gömülü / indirilen), son denetim, otomatik güncelleme anahtarı,
// "Şimdi güncelle" (ilerlemeli), "Gömülü veriye dön", yeni APK ve uyumsuz paket bildirimleri, manifest adresi.

import { useEffect, useId, useState } from "react";
import { errorMessage } from "@/lib/api";
import { bytes, dateShort, dateTime, int } from "@/lib/format";
import { APP_VERSION, DEFAULT_UPDATE_URL, isValidUpdateUrl } from "@/lib/settings";
import {
  availableAppUpdate,
  checkForUpdate,
  incompatibleMinVersion,
  initUpdates,
  phaseText,
  progressPercent,
  resetToEmbedded,
  setAutoUpdateEnabled,
  setUpdateSource,
  type CheckOutcome,
  type CheckResult,
} from "@/lib/updates";
import { useData } from "./DataProvider";
import { useUpdateState } from "./UpdateManager";
import { Badge, Card, KeyValues, ProgressBar, cx } from "./ui";

const RESULT_LABEL: Record<CheckResult, string> = {
  updated: "güncellendi",
  current: "veriler güncel",
  incompatible: "uyumsuz paket",
  error: "başarısız",
};

const RESULT_TONE: Record<CheckResult, string> = {
  updated: "text-ok",
  current: "text-ink-2",
  incompatible: "text-warn",
  error: "text-bad",
};

const btnSecondary =
  "rounded-lg border border-line-strong bg-surface-2 px-3.5 py-2 text-sm font-medium text-ink hover:bg-surface-3 disabled:opacity-50";

export function UpdatesCard() {
  const data = useData();
  const u = useUpdateState();
  const [urlInput, setUrlInput] = useState("");
  const [urlSaved, setUrlSaved] = useState(false);
  const [outcome, setOutcome] = useState<CheckOutcome | null>(null);
  const [resetMsg, setResetMsg] = useState<{ ok: boolean; text: string } | null>(null);
  const autoHelpId = useId();

  useEffect(() => {
    void initUpdates();
  }, []);

  useEffect(() => {
    if (u.loaded) setUrlInput(u.urlIsCustom ? u.url : "");
    // Yalnızca ilk yüklemede doldur; kullanıcının yazdığını ezme
  }, [u.loaded]);

  const snap = data.src?.mode === "snapshot" ? (data.src.snap ?? null) : null;
  const inSnapshot = data.status === "ready" && data.src?.mode === "snapshot";
  const downloadedActive = inSnapshot && snap?.origin === "downloaded";
  const installedUnused = !!u.installed && inSnapshot && !downloadedActive;
  const pct = progressPercent(u);
  const app = availableAppUpdate(u);
  const minVer = incompatibleMinVersion(u);
  const manifest = u.manifest && u.manifest.url === u.url ? u.manifest : null;
  const urlValid = isValidUpdateUrl(urlInput);

  const runNow = async () => {
    setOutcome(null);
    setResetMsg(null);
    const r = await checkForUpdate({ manual: true });
    setOutcome(r);
  };

  const reset = async () => {
    setOutcome(null);
    setResetMsg(null);
    try {
      await resetToEmbedded();
      setResetMsg({ ok: true, text: "İndirilen veri silindi; uygulamayla gelen (gömülü) veriye dönüldü." });
    } catch (e) {
      setResetMsg({ ok: false, text: errorMessage(e) });
    }
  };

  const saveUrl = () => {
    if (!urlValid) return;
    setUpdateSource(urlInput.trim() || null);
    setUrlSaved(true);
    setTimeout(() => setUrlSaved(false), 2500);
  };

  const resetUrl = () => {
    setUrlInput("");
    setUpdateSource(null);
    setUrlSaved(true);
    setTimeout(() => setUrlSaved(false), 2500);
  };

  let activeBadge;
  if (data.status === "resolving") activeBadge = <Badge tone="info">Denetleniyor…</Badge>;
  else if (data.status === "error") activeBadge = <Badge tone="bad">Veri yok</Badge>;
  else if (data.src?.mode === "live") activeBadge = <Badge tone="ok">Canlı sunucu</Badge>;
  else if (downloadedActive) activeBadge = <Badge tone="ok">İndirilen güncelleme</Badge>;
  else
    activeBadge = (
      <>
        <Badge tone="neutral">Gömülü veri</Badge>
        <span className="ml-1.5 text-xs text-ink-3">uygulamayla gelen</span>
      </>
    );

  return (
    <Card
      id="guncellemeler"
      testId="updates-card"
      title="Güncellemeler"
      subtitle="Günlük veri paketi: indirilir, boyutu ve SHA-256 özeti doğrulanır, cihazda saklanır"
    >
      <div className="space-y-4">
        <KeyValues
          items={[
            { k: "Kullanılan veri", v: <span data-testid="update-active-origin">{activeBadge}</span> },
            { k: "Veri üretim zamanı", v: inSnapshot ? dateTime(data.meta?.generated_at) : "—" },
            { k: "Son oynanmış maç", v: inSnapshot ? dateShort(data.meta?.data_cutoff) : "—" },
            {
              k: "İndirilen paket",
              v: u.installed ? (
                <span>
                  {dateTime(u.installed.generated_at)} · {int(u.installed.files)} dosya · {bytes(u.installed.bytes)}
                  <span className="block text-xs text-ink-3">
                    Kuruldu: {dateTime(u.installed.installed_at)}
                    {installedUnused ? " · kullanılmıyor (gömülü veri daha yeni ya da eşit)" : ""}
                  </span>
                </span>
              ) : (
                "Yok"
              ),
            },
            {
              k: "Sunucudaki son paket",
              v: manifest ? (
                <span data-testid="update-server-bundle">
                  {dateTime(manifest.generated_at)} · {bytes(manifest.bundle_size)} indirme
                  {manifest.data_cutoff ? (
                    <span className="block text-xs text-ink-3">Son maç: {dateShort(manifest.data_cutoff)}</span>
                  ) : null}
                </span>
              ) : (
                "Henüz okunmadı"
              ),
            },
            {
              k: "Son denetim",
              v: u.lastCheck ? (
                <span>
                  {dateTime(u.lastCheck.at)} ·{" "}
                  <span className={RESULT_TONE[u.lastCheck.result]}>{RESULT_LABEL[u.lastCheck.result]}</span>
                  <span className="text-ink-3"> ({u.lastCheck.manual ? "elle" : "otomatik"})</span>
                </span>
              ) : (
                "Hiç denetlenmedi"
              ),
            },
          ]}
        />
        {u.lastCheck && !(outcome && !u.busy) ? (
          <p data-testid="update-last-message" className={cx("break-words text-xs", RESULT_TONE[u.lastCheck.result])}>
            {u.lastCheck.message}
          </p>
        ) : null}

        {!u.supported ? (
          <div className="rounded-lg border border-warn/40 bg-warn/10 px-3 py-2 text-sm text-ink" data-testid="update-unsupported">
            <strong className="font-semibold text-warn">Güncelleme bu cihazda kullanılamıyor.</strong>{" "}
            {u.unsupportedReason}
          </div>
        ) : null}

        {minVer ? (
          <div
            data-testid="update-incompatible"
            className="rounded-lg border border-warn/40 bg-warn/10 px-3 py-2 text-sm text-ink"
          >
            <strong className="font-semibold text-warn">Yeni veri paketi bu uygulama sürümüyle uyumsuz.</strong> Paket en az{" "}
            {minVer} sürümünü gerektiriyor; yüklü sürüm {APP_VERSION}. Paket kurulmadı, mevcut veriler kullanılmaya devam
            ediyor. Verileri yeniden güncelleyebilmek için uygulamayı güncelleyin.
          </div>
        ) : null}

        {app ? (
          <div data-testid="app-update" className="rounded-lg border border-accent/40 bg-accent/10 px-3 py-2 text-sm text-ink">
            <p>
              <strong className="font-semibold text-accent">Yeni uygulama sürümü yayımlandı: {app.version}</strong> (yüklü:{" "}
              {APP_VERSION}
              {app.published_at ? `; yayımlanma: ${dateShort(app.published_at)}` : ""}).
            </p>
            <div className="mt-2 flex flex-wrap gap-2">
              {app.url ? (
                <a
                  href={app.url}
                  target="_blank"
                  rel="noopener noreferrer"
                  className="rounded-lg bg-accent px-3 py-1.5 text-sm font-semibold text-bg hover:brightness-110"
                >
                  APK&apos;yı indir
                </a>
              ) : null}
              {app.page ? (
                <a
                  href={app.page}
                  target="_blank"
                  rel="noopener noreferrer"
                  className="rounded-lg border border-line-strong px-3 py-1.5 text-sm text-ink hover:bg-surface-3"
                >
                  Sürüm sayfası
                </a>
              ) : null}
            </div>
            {app.sha256 ? <p className="mt-1.5 break-all text-xs text-ink-3">APK SHA-256: {app.sha256}</p> : null}
          </div>
        ) : null}

        <label className="flex cursor-pointer items-start gap-3">
          <input
            type="checkbox"
            checked={u.auto}
            onChange={(e) => setAutoUpdateEnabled(e.target.checked)}
            aria-describedby={autoHelpId}
            className="mt-0.5 h-4 w-4 shrink-0 accent-[#6cb6ff]"
          />
          <span>
            <span className="block text-sm font-medium text-ink">Verileri otomatik güncelle</span>
            <span id={autoHelpId} className="mt-0.5 block text-xs text-ink-3">
              Uygulama açıldığında ve yeniden öne geldiğinde, son denetimin üzerinden 20 saat geçtiyse sessizce denetlenir;
              daha yeni veri varsa indirilir, doğrulanır ve kurulur. Canlı sunucu kullanılırken denetlenmez.
            </span>
          </span>
        </label>

        <div className="flex flex-wrap gap-2">
          <button
            type="button"
            onClick={runNow}
            disabled={u.busy || !u.supported || !u.loaded}
            className="rounded-lg bg-accent px-3.5 py-2 text-sm font-semibold text-bg hover:brightness-110 disabled:opacity-50"
          >
            {u.busy ? "Güncelleniyor…" : "Şimdi güncelle"}
          </button>
          <button type="button" onClick={reset} disabled={!u.installed || u.busy} className={btnSecondary}>
            Gömülü veriye dön
          </button>
        </div>
        {u.installed ? (
          <p className="text-xs text-ink-3">
            “Gömülü veriye dön” indirilen paketi siler. Otomatik güncelleme açıksa bir sonraki denetimde daha yeni veri
            yeniden indirilir. Bu derlemede gömülü veri yoksa, dönüşten sonra veri yeniden indirilene kadar gösterilemez
            (otomatik güncelleme açıksa hemen yeniden indirilir).
          </p>
        ) : null}

        <div aria-live="polite" className="space-y-2">
          {u.busy ? (
            <div data-testid="update-progress" className="space-y-1.5">
              <p className="text-sm text-ink">{phaseText(u)}</p>
              <ProgressBar value={pct} label="Güncelleme ilerlemesi" />
            </div>
          ) : null}
          {!u.busy && outcome ? (
            outcome.result === "error" ? (
              <div role="alert" data-testid="update-error" className="rounded-lg border border-bad/40 bg-bad/10 px-3 py-2 text-sm text-ink">
                <strong className="font-semibold text-bad">✕ Güncelleme başarısız.</strong> {outcome.message}
              </div>
            ) : (
              <p
                data-testid="update-result"
                className={cx("rounded-lg border px-3 py-2 text-sm", outcome.result === "updated" ? "border-ok/40 bg-ok/10 text-ink" : "border-line bg-surface-2 text-ink-2")}
              >
                {outcome.result === "updated" ? "✓ " : ""}
                {outcome.message}
              </p>
            )
          ) : null}
          {resetMsg ? (
            <p
              data-testid="update-reset-result"
              role={resetMsg.ok ? undefined : "alert"}
              className={cx("text-sm", resetMsg.ok ? "text-ok" : "text-bad")}
            >
              {resetMsg.ok ? "✓ " : "✕ "}
              {resetMsg.text}
            </p>
          ) : null}
        </div>

        <details className="rounded-lg border border-line px-3 py-2">
          <summary className="cursor-pointer text-sm font-medium text-ink-2">Gelişmiş: güncelleme adresi</summary>
          <div className="mt-3 space-y-2">
            <label htmlFor="update-url" className="block text-xs font-medium text-ink-2">
              Manifest adresi
            </label>
            <input
              id="update-url"
              type="url"
              inputMode="url"
              autoComplete="off"
              spellCheck={false}
              value={urlInput}
              onChange={(e) => setUrlInput(e.target.value)}
              placeholder={DEFAULT_UPDATE_URL}
              aria-invalid={!urlValid}
              aria-describedby="update-url-help"
              className={cx(
                "w-full rounded-lg border bg-bg px-3 py-2 text-sm text-ink placeholder:text-ink-3",
                urlValid ? "border-line" : "border-bad",
              )}
            />
            <p id="update-url-help" className="break-all text-xs text-ink-3">
              Boş bırakılırsa varsayılan kullanılır: {DEFAULT_UPDATE_URL}. Şu an kullanılan: {u.url}
              {!urlValid ? <span className="ml-1 text-bad">Geçersiz adres (http/https olmalı).</span> : null}
            </p>
            <div className="flex flex-wrap gap-2">
              <button type="button" onClick={saveUrl} disabled={!urlValid || u.busy} className={btnSecondary}>
                Adresi kaydet
              </button>
              <button
                type="button"
                onClick={resetUrl}
                disabled={u.busy}
                className="rounded-lg px-3.5 py-2 text-sm text-ink-2 hover:bg-surface-2 hover:text-ink disabled:opacity-50"
              >
                Varsayılana dön
              </button>
            </div>
            <div aria-live="polite">{urlSaved ? <p className="text-sm text-ok">✓ Güncelleme adresi kaydedildi.</p> : null}</div>
          </div>
        </details>
      </div>
    </Card>
  );
}
