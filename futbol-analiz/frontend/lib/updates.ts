// Günlük veri güncellemesi (docs/GUNCELLEME.md): manifest denetimi, paket indirme, boyut + SHA-256
// doğrulaması, gzip açma (DecompressionStream), tar okuma, içerik doğrulaması ve IndexedDB'ye kurulum.
//
// - Aynı anda tek işlem (tek uçuş); destekleyen tarayıcılarda sekmeler arası Web Locks kilidi.
// - Başarısız bir güncelleme mevcut veriyi asla bozmaz: dosyalar yeni bir yuvaya yazılır, etkin kayıt
//   ancak her şey yazıldıktan sonra tek işlemde çevrilir.
// - Arayüz için küçük bir abone ol / yayınla deposu: ilerleme, son denetim, manifest özeti, bildirim.

import { compareIsoTimes, probeEmbeddedSnapshot } from "./api";
import { bytes as fmtBytes, dateShort, dateTime } from "./format";
import {
  APP_VERSION,
  STORAGE_KEYS,
  getJsonSetting,
  getStoredUpdateUrl,
  getUpdateAuto,
  getUpdateUrl,
  setJsonSetting,
  setStoredUpdateUrl,
  setUpdateAuto,
  DEFAULT_UPDATE_URL,
} from "./settings";
import { sha256Hex } from "./sha256";
import * as store from "./snapshotStore";
import { TarError, untar, type TarEntry } from "./tar";

export const MANIFEST_FORMAT = 1;
export const MANIFEST_KIND = "futbol-analiz-veri";
/** Otomatik denetim aralığı: son denetimin (başarılı ya da başarısız) üzerinden 20 saat. */
export const CHECK_INTERVAL_MS = 20 * 60 * 60 * 1000;
const MANIFEST_TIMEOUT_MS = 20_000;
const DOWNLOAD_STALL_MS = 60_000;
const MAX_BUNDLE_BYTES = 256 * 1024 * 1024;
const MAX_UNCOMPRESSED_BYTES = 768 * 1024 * 1024;
const LOCK_NAME = "fa-guncelleme-kurulum";

// ---------------- Manifest ----------------

export interface AppRelease {
  version: string;
  url: string | null;
  page: string | null;
  sha256: string | null;
  published_at: string | null;
}

export interface Manifest {
  format: number;
  kind: string;
  version: string;
  generated_at: string;
  data_cutoff: string | null;
  models_trained_at: string | null;
  snapshot_stats: Record<string, number> | null;
  min_app_version: string;
  bundle: { path: string; size: number; sha256: string; files: number; uncompressed_size: number | null };
  published_at: string | null;
  pipeline: string | null;
  app: AppRelease | null;
}

export class UpdateError extends Error {
  constructor(message: string) {
    super(message);
    this.name = "UpdateError";
  }
}

const SEMVER = /^v?(\d+)\.(\d+)\.(\d+)(?:[-+][0-9A-Za-z.+-]*)?$/;

/** "0.2.0" ile "0.10.1" gibi sürümleri sayısal karşılaştırır (a > b → pozitif). Ön sürüm eki yok sayılır. */
export function compareVersions(a: string, b: string): number {
  const pa = SEMVER.exec(a.trim());
  const pb = SEMVER.exec(b.trim());
  if (!pa || !pb) return a === b ? 0 : a > b ? 1 : -1;
  for (let i = 1; i <= 3; i++) {
    const d = Number(pa[i]) - Number(pb[i]);
    if (d) return d > 0 ? 1 : -1;
  }
  return 0;
}

function isObj(x: unknown): x is Record<string, unknown> {
  return !!x && typeof x === "object" && !Array.isArray(x);
}

function optString(v: unknown, what: string): string | null {
  if (v === undefined || v === null) return null;
  if (typeof v !== "string") throw new UpdateError(`Manifest geçersiz: "${what}" metin olmalı.`);
  return v;
}

/** Yalnızca https adresleri (sözleşme: APK ve sürüm sayfası bağlantıları https; düz http ile APK önerilmez). */
function isHttpsUrl(v: unknown): v is string {
  if (typeof v !== "string") return false;
  try {
    return new URL(v).protocol === "https:";
  } catch {
    return false;
  }
}

function parseApp(v: unknown): AppRelease | null {
  // Bozuk bir APK bildirimi veri güncellemesini engellemez: yok sayılır.
  if (!isObj(v) || typeof v.version !== "string" || !SEMVER.test(v.version)) return null;
  const url = isHttpsUrl(v.url) ? v.url : null;
  const page = isHttpsUrl(v.page) ? v.page : null;
  if (!url && !page) return null;
  return {
    version: v.version,
    url,
    page,
    sha256: typeof v.sha256 === "string" && /^[0-9a-fA-F]{64}$/.test(v.sha256) ? v.sha256.toLowerCase() : null,
    published_at: typeof v.published_at === "string" ? v.published_at : null,
  };
}

/** Manifesti sıkı biçimde doğrular; uymayan her şey Türkçe bir UpdateError ile reddedilir. */
export function validateManifest(x: unknown): Manifest {
  if (!isObj(x)) throw new UpdateError("Manifest geçersiz: JSON nesnesi bekleniyordu.");
  if (x.kind !== MANIFEST_KIND) throw new UpdateError("Bu adres bu uygulamanın veri manifesti değil (kind alanı uymuyor).");
  if (x.format !== MANIFEST_FORMAT) {
    throw new UpdateError(
      `Manifest biçimi (format ${String(x.format)}) bu uygulama sürümünce desteklenmiyor; uygulamayı güncelleyin.`,
    );
  }
  if (typeof x.version !== "string" || !/^\d{8}T\d{6}Z$/.test(x.version)) {
    throw new UpdateError("Manifest geçersiz: sürüm alanı YYYYMMDDTHHMMSSZ biçiminde değil.");
  }
  if (typeof x.generated_at !== "string" || !Number.isFinite(Date.parse(x.generated_at))) {
    throw new UpdateError("Manifest geçersiz: generated_at bir tarih değil.");
  }
  if (typeof x.min_app_version !== "string" || !SEMVER.test(x.min_app_version)) {
    throw new UpdateError("Manifest geçersiz: min_app_version X.Y.Z biçiminde değil.");
  }
  const b = x.bundle;
  if (!isObj(b)) throw new UpdateError("Manifest geçersiz: bundle alanı yok.");
  const path = b.path;
  if (
    typeof path !== "string" ||
    !/^[A-Za-z0-9._\-/]+\.tar\.gz$/.test(path) ||
    path.startsWith("/") ||
    path.split("/").some((s) => s === ".." || s === "")
  ) {
    throw new UpdateError("Manifest geçersiz: paket yolu göreli bir .tar.gz yolu değil.");
  }
  const size = b.size;
  if (typeof size !== "number" || !Number.isSafeInteger(size) || size <= 0) {
    throw new UpdateError("Manifest geçersiz: paket boyutu pozitif tamsayı değil.");
  }
  if (size > MAX_BUNDLE_BYTES) throw new UpdateError(`Paket çok büyük (${fmtBytes(size)}); indirilmedi.`);
  if (typeof b.sha256 !== "string" || !/^[0-9a-fA-F]{64}$/.test(b.sha256)) {
    throw new UpdateError("Manifest geçersiz: sha256 64 haneli onaltılık değil.");
  }
  const files = b.files;
  if (typeof files !== "number" || !Number.isSafeInteger(files) || files <= 0) {
    throw new UpdateError("Manifest geçersiz: dosya sayısı pozitif tamsayı değil.");
  }
  const unc = b.uncompressed_size;
  const stats = isObj(x.snapshot_stats)
    ? Object.fromEntries(Object.entries(x.snapshot_stats).filter(([, v]) => typeof v === "number")) as Record<string, number>
    : null;
  return {
    format: x.format,
    kind: x.kind,
    version: x.version,
    generated_at: x.generated_at,
    data_cutoff: optString(x.data_cutoff, "data_cutoff"),
    models_trained_at: optString(x.models_trained_at, "models_trained_at"),
    snapshot_stats: stats,
    min_app_version: x.min_app_version,
    bundle: {
      path,
      size,
      sha256: b.sha256.toLowerCase(),
      files,
      uncompressed_size: typeof unc === "number" && Number.isFinite(unc) && unc >= 0 ? unc : null,
    },
    published_at: optString(x.published_at, "published_at"),
    pipeline: optString(x.pipeline, "pipeline"),
    app: parseApp(x.app),
  };
}

// ---------------- Depo (arayüz durumu) ----------------

export type UpdatePhase = "idle" | "checking" | "downloading" | "verifying" | "extracting" | "saving";
export type CheckResult = "updated" | "current" | "incompatible" | "error";

export interface LastCheck {
  at: string;
  result: CheckResult;
  message: string;
  manual: boolean;
}

/** Son okunan manifestin özeti (Ayarlar'da APK bildirimi, uyumsuzluk ve paket boyutu için saklanır). */
export interface ManifestSummary {
  url: string;
  checked_at: string;
  version: string;
  generated_at: string;
  data_cutoff: string | null;
  min_app_version: string;
  bundle_size: number;
  bundle_files: number;
  uncompressed_size: number | null;
  published_at: string | null;
  pipeline: string | null;
  app: AppRelease | null;
}

export interface CheckOutcome {
  result: CheckResult;
  message: string;
}

export interface UpdateState {
  /** Ayarlar ve IndexedDB durumu okundu mu. */
  loaded: boolean;
  supported: boolean;
  unsupportedReason: string | null;
  auto: boolean;
  url: string;
  urlIsCustom: boolean;
  lastCheck: LastCheck | null;
  manifest: ManifestSummary | null;
  /** IndexedDB'deki indirilen paket (etkin kayıt). */
  installed: store.ActiveBundle | null;
  busy: boolean;
  /** Süren işlem kullanıcı tarafından mı başlatıldı. */
  manual: boolean;
  phase: UpdatePhase;
  /** İndirmede bayt, kayıtta dosya sayısı. */
  received: number;
  total: number | null;
  /** Kapatılabilir "Veriler güncellendi" bildirimi. */
  notice: store.ActiveBundle | null;
  /**
   * Her kurulumda, gömülüye dönüşte ve denetimin indirilen paketi silmesinde artar → veri kaynağı yeniden çözülür.
   * (Açılışta IndexedDB geç yanıt verdiği için kurulu paket seçilemediyse yeniden çözmeyi UpdateManager'ın
   * uzlaştırması ister.)
   */
  installSeq: number;
}

const INITIAL: UpdateState = {
  loaded: false,
  supported: true,
  unsupportedReason: null,
  auto: true,
  url: DEFAULT_UPDATE_URL,
  urlIsCustom: false,
  lastCheck: null,
  manifest: null,
  installed: null,
  busy: false,
  manual: false,
  phase: "idle",
  received: 0,
  total: null,
  notice: null,
  installSeq: 0,
};

let state: UpdateState = INITIAL;
const listeners = new Set<() => void>();

function set(patch: Partial<UpdateState>): void {
  state = { ...state, ...patch };
  for (const l of listeners) l();
}

export function subscribeUpdates(l: () => void): () => void {
  listeners.add(l);
  return () => {
    listeners.delete(l);
  };
}

export function getUpdateState(): UpdateState {
  return state;
}

/** Statik ön işleme (sunucu) anlık değeri: tarayıcıya özgü hiçbir şey okunmaz. */
export function getServerUpdateState(): UpdateState {
  return INITIAL;
}

export const PHASE_LABELS: Record<UpdatePhase, string> = {
  idle: "Hazır",
  checking: "Denetleniyor…",
  downloading: "İndiriliyor…",
  verifying: "Doğrulanıyor…",
  extracting: "Açılıyor…",
  saving: "Kaydediliyor…",
};

/** İndirme / kayıt aşamasında 0–100 arası ilerleme; diğer aşamalarda null. */
export function progressPercent(s: UpdateState): number | null {
  if ((s.phase !== "downloading" && s.phase !== "saving") || !s.total) return null;
  return Math.max(0, Math.min(100, Math.floor((s.received / s.total) * 100)));
}

/** Kullanıcıya gösterilecek ilerleme metni ("İndiriliyor… %42"). */
export function phaseText(s: UpdateState): string {
  const p = progressPercent(s);
  return p == null ? PHASE_LABELS[s.phase] : `${PHASE_LABELS[s.phase]} %${p}`;
}

/** Manifestte bu sürümden yeni bir APK bildirildiyse onu döndürür. */
export function availableAppUpdate(s: UpdateState): AppRelease | null {
  const app = s.manifest && s.manifest.url === s.url ? s.manifest.app : null;
  return app && compareVersions(app.version, APP_VERSION) > 0 ? app : null;
}

/** Sunucudaki paket bu uygulama sürümüyle uyumsuzsa gereken en düşük sürüm. */
export function incompatibleMinVersion(s: UpdateState): string | null {
  const m = s.manifest && s.manifest.url === s.url ? s.manifest : null;
  return m && compareVersions(m.min_app_version, APP_VERSION) > 0 ? m.min_app_version : null;
}

// ---------------- Kalıcı ayar kayıtları ----------------

const RESULTS: CheckResult[] = ["updated", "current", "incompatible", "error"];

function isLastCheck(x: unknown): x is LastCheck {
  return isObj(x) && typeof x.at === "string" && typeof x.message === "string" && RESULTS.includes(x.result as CheckResult);
}

function isManifestSummary(x: unknown): x is ManifestSummary {
  return (
    isObj(x) &&
    typeof x.url === "string" &&
    typeof x.generated_at === "string" &&
    typeof x.min_app_version === "string" &&
    typeof x.bundle_size === "number"
  );
}

function loadLastCheck(): LastCheck | null {
  return getJsonSetting(STORAGE_KEYS.updateLastCheck, isLastCheck);
}

function loadManifestSummary(): ManifestSummary | null {
  return getJsonSetting(STORAGE_KEYS.updateManifest, isManifestSummary);
}

function unsupportedReason(): string | null {
  if (typeof window === "undefined") return "Tarayıcı ortamı yok.";
  if (!store.storeSupported()) {
    return "Bu tarayıcıda IndexedDB kullanılamıyor; veri güncellemeleri indirilemez ve saklanamaz.";
  }
  if (typeof DecompressionStream === "undefined") {
    return "Bu cihazın tarayıcı bileşeni gzip açmayı (DecompressionStream) desteklemiyor; Android System WebView'i ya da tarayıcıyı güncelleyin.";
  }
  if (typeof fetch === "undefined" || typeof ReadableStream === "undefined") {
    return "Bu tarayıcı akışlı indirmeyi desteklemiyor; veri güncellemeleri kullanılamaz.";
  }
  return null;
}

// ---------------- Sekmeler arası bildirim ----------------
// Bir sekme paket kurduğunda ya da gömülü veriye döndüğünde (eski yuva silinir) açık diğer sekmeler veri kaynağını
// yeniden çözer; aksi halde silinmiş yuvadan okumaya çalışıp "veri yok" gösterirlerdi. (Android uygulamasında tek
// WebView vardır; bu, tarayıcıda birden çok sekme açıkken gereklidir.)

const CHANNEL_NAME = "fa-guncelleme";
let channel: BroadcastChannel | null = null;

function ensureChannel(): BroadcastChannel | null {
  if (channel || typeof BroadcastChannel === "undefined") return channel;
  try {
    channel = new BroadcastChannel(CHANNEL_NAME);
    channel.onmessage = () => {
      void onRemoteChange();
    };
  } catch {
    channel = null;
  }
  return channel;
}

/** Bu sekmede depo değişti → diğer sekmelere duyur (gönderen sekme kendi iletisini almaz). */
function announceChange(): void {
  try {
    ensureChannel()?.postMessage({ type: "changed" });
  } catch {
    /* duyuru yapılamazsa diğer sekmeler bir sonraki açılışta yeni durumu görür */
  }
}

async function onRemoteChange(): Promise<void> {
  let installed: store.ActiveBundle | null = state.installed;
  try {
    installed = await store.getActive();
  } catch {
    /* okunamadıysa önceki değer kalır */
  }
  set({
    installed,
    lastCheck: loadLastCheck() ?? state.lastCheck,
    manifest: loadManifestSummary() ?? state.manifest,
    installSeq: state.installSeq + 1,
  });
}

let initPromise: Promise<void> | null = null;

/** Ayarları ve IndexedDB durumunu okur; yarıda kalmış kurulumların yuvalarını temizler. Bir kez çalışır. */
export function initUpdates(): Promise<void> {
  if (initPromise) return initPromise;
  initPromise = (async () => {
    const reason = unsupportedReason();
    set({
      auto: getUpdateAuto(),
      url: getUpdateUrl(),
      urlIsCustom: getStoredUpdateUrl() !== null,
      lastCheck: loadLastCheck(),
      manifest: loadManifestSummary(),
      supported: !reason,
      unsupportedReason: reason,
    });
    let installed: store.ActiveBundle | null = null;
    if (!reason) {
      ensureChannel();
      try {
        installed = await store.getActive();
        await withLock(() => store.cleanupOrphans(), () => 0);
      } catch (e) {
        if (e instanceof store.StoreUnavailableError) set({ supported: false, unsupportedReason: e.message });
      }
    }
    set({ installed, loaded: true });
  })();
  return initPromise;
}

/** Son denetimin üzerinden 20 saat geçti mi (hiç denetlenmediyse evet). Diğer sekmelerin kaydı da sayılır. */
export function isCheckDue(now = Date.now()): boolean {
  const lc = loadLastCheck() ?? state.lastCheck;
  if (!lc) return true;
  const t = Date.parse(lc.at);
  if (!Number.isFinite(t)) return true;
  // Saat geriye alındıysa (gelecekte görünen kayıt) da denetle
  return now - t >= CHECK_INTERVAL_MS || t - now > 5 * 60 * 1000;
}

export function setAutoUpdateEnabled(on: boolean): void {
  setUpdateAuto(on);
  set({ auto: on });
}

/** Manifest adresini değiştirir (null/boş = varsayılan). Adres değişirse eski manifest özeti unutulur. */
export function setUpdateSource(url: string | null): void {
  setStoredUpdateUrl(url);
  const next = getUpdateUrl();
  const changed = next !== state.url;
  if (changed) setJsonSetting(STORAGE_KEYS.updateManifest, null);
  set({ url: next, urlIsCustom: getStoredUpdateUrl() !== null, manifest: changed ? null : state.manifest });
}

export function dismissNotice(): void {
  if (state.notice) set({ notice: null });
}

// ---------------- Kilit ve tek uçuş ----------------

/** Sekmeler arası kilit (Web Locks varsa). Kilit başka sekmedeyse `busy()` döner. */
async function withLock<T>(fn: () => Promise<T>, busy: () => T): Promise<T> {
  const locks = typeof navigator !== "undefined" ? navigator.locks : undefined;
  if (!locks || typeof locks.request !== "function") return fn();
  let ran = false;
  let out: T | undefined;
  await locks.request(LOCK_NAME, { ifAvailable: true }, async (lock) => {
    if (!lock) return;
    ran = true;
    out = await fn();
  });
  return ran ? (out as T) : busy();
}

let inflight: Promise<CheckOutcome> | null = null;

/**
 * Manifesti denetler; daha yeni ve uyumlu veri varsa indirip kurar. Aynı anda yalnızca bir işlem çalışır:
 * süren bir işlem varsa onun sonucu döndürülür.
 */
export function checkForUpdate(opts: { manual?: boolean } = {}): Promise<CheckOutcome> {
  if (inflight) return inflight;
  const p = (async () => {
    await initUpdates();
    return withLock(
      () => runCheck(!!opts.manual),
      () => ({ result: "error" as const, message: "Başka bir sekmede güncelleme sürüyor; biraz sonra yeniden deneyin." }),
    );
  })();
  inflight = p.finally(() => {
    inflight = null;
  });
  return inflight;
}

/** İndirilen paketi siler; uygulama gömülü veriye döner. */
export async function resetToEmbedded(): Promise<void> {
  await initUpdates();
  if (inflight || state.busy) throw new UpdateError("Güncelleme sürerken gömülü veriye dönülemez; işlemin bitmesini bekleyin.");
  const ok = await withLock(
    async () => {
      await store.clearAll();
      return true;
    },
    () => false,
  );
  if (!ok) throw new UpdateError("Başka bir sekmede güncelleme sürüyor; biraz sonra yeniden deneyin.");
  set({ installed: null, notice: null, installSeq: state.installSeq + 1 });
  announceChange();
}

// ---------------- Denetim ve kurulum ----------------

function errorText(e: unknown): string {
  if (e instanceof UpdateError || e instanceof TarError || e instanceof store.StoreUnavailableError) return e.message;
  if (e && typeof e === "object" && "name" in e && (e as { name: unknown }).name === "QuotaExceededError") {
    return "Cihazda yeterli depolama alanı yok; veri paketi kaydedilemedi. Mevcut veriler kullanılmaya devam ediyor.";
  }
  if (e instanceof Error && e.message) return `Beklenmeyen hata: ${e.message}`;
  return "Beklenmeyen hata.";
}

function networkError(e: unknown, what: string, timedOut: boolean, timeoutMs: number): UpdateError {
  if (timedOut) return new UpdateError(`${what}: istek zaman aşımına uğradı (${Math.round(timeoutMs / 1000)} sn).`);
  const msg = e instanceof Error && e.message ? e.message : "bağlantı hatası";
  return new UpdateError(`${what}: sunucuya ulaşılamadı (${msg}). İnternet bağlantısını denetleyin.`);
}

async function fetchManifest(url: string): Promise<Manifest> {
  let u: URL;
  try {
    u = new URL(url);
  } catch {
    throw new UpdateError("Güncelleme adresi geçersiz.");
  }
  // Ara önbellekleri (ör. raw.githubusercontent.com: max-age=300) atlamak için sorgu parametresi
  u.searchParams.set("t", String(Date.now()));
  const ctrl = new AbortController();
  let timedOut = false;
  const timer = setTimeout(() => {
    timedOut = true;
    ctrl.abort();
  }, MANIFEST_TIMEOUT_MS);
  let text: string;
  let status: number;
  try {
    const res = await fetch(u.toString(), { cache: "no-store", signal: ctrl.signal });
    status = res.status;
    text = await res.text();
  } catch (e) {
    throw networkError(e, "Manifest alınamadı", timedOut, MANIFEST_TIMEOUT_MS);
  } finally {
    clearTimeout(timer);
  }
  if (status === 404) {
    throw new UpdateError("Güncelleme sunucusunda manifest bulunamadı (HTTP 404). Veri henüz yayımlanmamış olabilir.");
  }
  if (status < 200 || status >= 300) throw new UpdateError(`Güncelleme sunucusu hata döndürdü (HTTP ${status}).`);
  let body: unknown;
  try {
    body = JSON.parse(text);
  } catch {
    throw new UpdateError("Manifest okunamadı (JSON değil).");
  }
  return validateManifest(body);
}

async function download(url: string, size: number): Promise<Uint8Array<ArrayBuffer>> {
  const ctrl = new AbortController();
  let stalled = false;
  let timer = setTimeout(() => {
    stalled = true;
    ctrl.abort();
  }, DOWNLOAD_STALL_MS);
  const bump = () => {
    clearTimeout(timer);
    timer = setTimeout(() => {
      stalled = true;
      ctrl.abort();
    }, DOWNLOAD_STALL_MS);
  };
  const out = new Uint8Array(size);
  let received = 0;
  let lastPct = -1;
  const report = () => {
    const pct = Math.floor((received * 100) / size);
    if (pct !== lastPct) {
      lastPct = pct;
      set({ received, total: size });
    }
  };
  try {
    let res: Response;
    try {
      res = await fetch(url, { cache: "no-store", signal: ctrl.signal });
    } catch (e) {
      throw networkError(e, "Veri paketi indirilemedi", stalled, DOWNLOAD_STALL_MS);
    }
    if (!res.ok) throw new UpdateError(`Veri paketi indirilemedi (HTTP ${res.status}).`);
    if (!res.body) {
      const buf = new Uint8Array(await res.arrayBuffer());
      if (buf.length !== size) {
        throw new UpdateError(`Paket boyutu manifestle eşleşmiyor (beklenen ${size}, gelen ${buf.length} bayt).`);
      }
      out.set(buf);
      received = buf.length;
      report();
      return out;
    }
    const reader = res.body.getReader();
    for (;;) {
      let chunk: ReadableStreamReadResult<Uint8Array>;
      try {
        chunk = await reader.read();
      } catch (e) {
        throw networkError(e, "Veri paketi indirilemedi", stalled, DOWNLOAD_STALL_MS);
      }
      if (chunk.done) break;
      bump();
      const v = chunk.value;
      if (received + v.length > size) {
        reader.cancel().catch(() => undefined);
        throw new UpdateError(`Paket, manifestte bildirilen boyuttan (${fmtBytes(size)}) büyük; indirme durduruldu.`);
      }
      out.set(v, received);
      received += v.length;
      report();
    }
    if (received !== size) {
      throw new UpdateError(`Paket eksik indirildi (${received} / ${size} bayt); boyut manifestle eşleşmiyor.`);
    }
    return out;
  } finally {
    clearTimeout(timer);
  }
}

async function gunzip(data: Uint8Array<ArrayBuffer>): Promise<Uint8Array> {
  if (typeof DecompressionStream === "undefined") {
    throw new UpdateError(
      "Bu cihazın tarayıcı bileşeni gzip açmayı (DecompressionStream) desteklemiyor; Android System WebView'i güncelleyin.",
    );
  }
  const reader = new Blob([data]).stream().pipeThrough(new DecompressionStream("gzip")).getReader();
  const chunks: Uint8Array[] = [];
  let total = 0;
  try {
    for (;;) {
      const { done, value } = await reader.read();
      if (done) break;
      total += value.length;
      if (total > MAX_UNCOMPRESSED_BYTES) {
        reader.cancel().catch(() => undefined);
        throw new UpdateError("Paket açıldığında beklenmeyecek kadar büyük; kurulmadı.");
      }
      chunks.push(value);
    }
  } catch (e) {
    if (e instanceof UpdateError) throw e;
    throw new UpdateError("Paket açılamadı: gzip verisi bozuk.");
  }
  const out = new Uint8Array(total);
  let off = 0;
  for (const c of chunks) {
    out.set(c, off);
    off += c.length;
  }
  return out;
}

const strictUtf8 = () => new TextDecoder("utf-8", { fatal: true });

function parseJsonEntry(e: TarEntry | undefined, name: string): unknown {
  if (!e) throw new UpdateError(`Pakette ${name} yok; kurulmadı.`);
  try {
    return JSON.parse(strictUtf8().decode(e.bytes));
  } catch {
    throw new UpdateError(`Paketteki ${name} okunamadı (geçerli UTF-8 JSON değil); kurulmadı.`);
  }
}

/** Açılmış paketin içeriğini manifestle karşılaştırır; meta.json'u döndürür. */
function validateEntries(entries: TarEntry[], m: Manifest): Record<string, unknown> {
  if (entries.length !== m.bundle.files) {
    throw new UpdateError(`Paketteki dosya sayısı (${entries.length}) manifestle (${m.bundle.files}) eşleşmiyor; kurulmadı.`);
  }
  for (const e of entries) {
    if (!/^[\x20-\x7e]+$/.test(e.path)) throw new UpdateError(`Pakette geçersiz dosya adı: "${e.path}".`);
  }
  const byPath = new Map(entries.map((e) => [e.path, e]));
  const meta = parseJsonEntry(byPath.get("meta.json"), "meta.json");
  if (!isObj(meta)) throw new UpdateError("Paketteki meta.json bir JSON nesnesi değil; kurulmadı.");
  if (meta.data_mode !== "snapshot") throw new UpdateError('Paketteki meta.json veri modu "snapshot" değil; kurulmadı.');
  if (meta.generated_at !== m.generated_at) {
    throw new UpdateError(
      `Paketin üretim zamanı (${String(meta.generated_at)}) manifestle (${m.generated_at}) eşleşmiyor; kurulmadı.`,
    );
  }
  const leagues = parseJsonEntry(byPath.get("leagues.json"), "leagues.json");
  if (!Array.isArray(leagues) || leagues.length === 0) {
    throw new UpdateError("Paketteki leagues.json boş ya da dizi değil; kurulmadı.");
  }
  return meta;
}

async function downloadAndInstall(m: Manifest, manifestUrl: string): Promise<store.ActiveBundle> {
  const bundleUrl = new URL(m.bundle.path, manifestUrl).toString();
  set({ phase: "downloading", received: 0, total: m.bundle.size });
  const gz = await download(bundleUrl, m.bundle.size);

  set({ phase: "verifying", received: 0, total: null });
  if (gz.length !== m.bundle.size) throw new UpdateError("Paket boyutu manifestle eşleşmiyor; kurulmadı.");
  const digest = await sha256Hex(gz);
  if (digest !== m.bundle.sha256) {
    throw new UpdateError(
      `Paket doğrulanamadı: SHA-256 özeti manifestle eşleşmiyor (beklenen ${m.bundle.sha256.slice(0, 12)}…, bulunan ${digest.slice(0, 12)}…). Paket kurulmadı; mevcut veriler kullanılmaya devam ediyor.`,
    );
  }

  set({ phase: "extracting" });
  const tarBytes = await gunzip(gz);
  let entries: TarEntry[];
  try {
    entries = untar(tarBytes);
  } catch (e) {
    throw new UpdateError(`Paket açılamadı: ${e instanceof Error ? e.message : "tar okunamadı"}`);
  }
  const meta = validateEntries(entries, m);

  set({ phase: "saving", received: 0, total: entries.length });
  const slot = store.newSlotId();
  const decoder = strictUtf8();
  let total = 0;
  try {
    await store.writeFiles(
      slot,
      entries,
      (e) => {
        total += e.bytes.length;
        try {
          return decoder.decode(e.bytes);
        } catch {
          throw new UpdateError(`Paketteki "${e.path}" dosyası geçerli UTF-8 değil; kurulmadı.`);
        }
      },
      (written, n) => set({ received: written, total: n }),
    );
    const rec: store.ActiveBundle = {
      slot,
      version: m.version,
      generated_at: m.generated_at,
      data_cutoff: typeof meta.data_cutoff === "string" ? meta.data_cutoff : m.data_cutoff,
      models_trained_at: typeof meta.models_trained_at === "string" ? meta.models_trained_at : m.models_trained_at,
      installed_at: new Date().toISOString(),
      files: entries.length,
      bytes: total,
      source: manifestUrl,
    };
    const prev = await store.activate(rec);
    set({ installed: rec, notice: rec, installSeq: state.installSeq + 1 });
    announceChange();
    if (prev && prev !== slot) await store.deleteSlot(prev).catch(() => undefined);
    return rec;
  } catch (e) {
    await store.deleteSlot(slot).catch(() => undefined);
    throw e;
  }
}

/**
 * Denetim sırasında indirilen paketi siler (gömülü veri daha yeni ya da paket dosyaları bozuk). Bu sekmenin veri
 * kaynağı da yeniden çözülür (installSeq): açılışta gömülü veri okunamadığı için indirilen paket seçilmiş olabilir;
 * silinen yuvadan okumaya devam edilirse sayfalar "veri yok" gösterirdi. Diğer sekmelere de duyurulur.
 */
async function dropInstalled(rec: store.ActiveBundle): Promise<void> {
  await store.clearAll();
  set({
    installed: null,
    notice: state.notice?.slot === rec.slot ? null : state.notice,
    installSeq: state.installSeq + 1,
  });
  announceChange();
}

async function runCheck(manual: boolean): Promise<CheckOutcome> {
  const url = getUpdateUrl();
  set({ busy: true, manual, phase: "checking", received: 0, total: null, url, urlIsCustom: getStoredUpdateUrl() !== null });
  let outcome: CheckOutcome;
  try {
    if (!state.supported) throw new UpdateError(state.unsupportedReason ?? "Veri güncellemesi bu cihazda desteklenmiyor.");
    const m = await fetchManifest(url);
    const summary: ManifestSummary = {
      url,
      checked_at: new Date().toISOString(),
      version: m.version,
      generated_at: m.generated_at,
      data_cutoff: m.data_cutoff,
      min_app_version: m.min_app_version,
      bundle_size: m.bundle.size,
      bundle_files: m.bundle.files,
      uncompressed_size: m.bundle.uncompressed_size,
      published_at: m.published_at,
      pipeline: m.pipeline,
      app: m.app,
    };
    setJsonSetting(STORAGE_KEYS.updateManifest, summary);
    set({ manifest: summary });

    if (compareVersions(m.min_app_version, APP_VERSION) > 0) {
      outcome = {
        result: "incompatible",
        message: `Sunucudaki veri paketi (${dateTime(m.generated_at)}) en az ${m.min_app_version} sürümlü uygulama gerektiriyor; yüklü sürüm ${APP_VERSION}. Paket kurulmadı, mevcut veriler kullanılmaya devam ediyor. Uygulamayı güncelleyin.`,
      };
    } else {
      // Şu an elde olan en yeni veri: gömülü ve indirilen paketten üretim zamanı büyük olan
      let embedded: string | null = null;
      try {
        embedded = (await probeEmbeddedSnapshot()).generated_at ?? null;
      } catch {
        embedded = null;
      }
      let installed = await store.getActive();
      if (installed && embedded && compareIsoTimes(installed.generated_at, embedded) <= 0) {
        // Gömülü veri (ör. yeni APK) indirilen paketten yeni: eski paket hiç kullanılmaz → yer açmak için sil
        await dropInstalled(installed);
        installed = null;
      } else if (installed && (await store.readFile(installed.slot, "meta.json")) === null) {
        // Etkin kayıt var ama paketin dosyaları yok (bozulmuş depo): kurulu sayılmaz, silinip yeniden indirilir.
        // Aksi halde "Veriler güncel" denip uygulama verisiz kalabilirdi.
        await dropInstalled(installed);
        installed = null;
      }
      set({ installed });
      const newest = installed ? installed.generated_at : embedded;
      if (newest && compareIsoTimes(m.generated_at, newest) <= 0) {
        outcome = {
          result: "current",
          message: `Veriler güncel: sunucudaki en yeni paket ${dateTime(m.generated_at)} tarihli (son maç: ${dateShort(m.data_cutoff)}).`,
        };
      } else {
        const rec = await downloadAndInstall(m, url);
        outcome = {
          result: "updated",
          message: `Veriler güncellendi — son maç: ${dateShort(rec.data_cutoff)} (veri üretimi: ${dateTime(rec.generated_at)}).`,
        };
      }
    }
  } catch (e) {
    outcome = { result: "error", message: errorText(e) };
  }
  // Son denetim kaydı, işlem "bitti" olarak yayımlanmadan önce yazılır (20 saat kuralı hemen görür).
  const lc: LastCheck = { at: new Date().toISOString(), result: outcome.result, message: outcome.message, manual };
  setJsonSetting(STORAGE_KEYS.updateLastCheck, lc);
  set({ lastCheck: lc, busy: false, phase: "idle", received: 0, total: null });
  return outcome;
}
