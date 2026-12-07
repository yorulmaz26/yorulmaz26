// Veri katmanı: canlı API (docs/API.md §1–8) ya da statik anlık görüntü (§9).
// Uygulama hiçbir koşulda yerleşik/örnek veri döndürmez: veri yoksa hata fırlatılır
// ve arayüz bunu açık bir boş-durum / hata mesajı olarak gösterir.
//
// Anlık görüntünün iki kökeni olabilir: uygulamayla gelen (gömülü, /snapshot/) ya da günlük güncellemeyle
// indirilip IndexedDB'ye kurulan paket (docs/GUNCELLEME.md). Hangisinin etkin olduğuna resolveSnapshot()
// karar verir (üretim zamanı daha yeni olan); etkin köken DataSource.snap ile taşınır ve TÜM anlık görüntü
// okumaları readSnapshot() üzerinden o kökenden yapılır (iki köken asla karıştırılmaz).

import { SNAPSHOT_BASE } from "./settings";
import { getActive as getActiveBundle, readFile as readBundleFile } from "./snapshotStore";
import type {
  Analysis,
  AnalysisMode,
  BacktestSummary,
  DataQualityReport,
  League,
  Match,
  MatchStatusFilter,
  Meta,
  ResearchSummary,
  Team,
} from "./types";

export type ResolvedMode = "live" | "snapshot";

/** Anlık görüntünün kökeni: uygulamayla gelen (gömülü) ya da indirilen güncelleme. */
export type SnapshotOrigin = "embedded" | "downloaded";

export interface SnapshotRef {
  origin: SnapshotOrigin;
  /** İndirilen paketin IndexedDB yuvası (gömülüde null). */
  slot: string | null;
  generatedAt: string | null;
}

export interface DataSource {
  mode: ResolvedMode;
  /** Canlı mod için sunucu kökü ("" = aynı köken). */
  base: string;
  /** Anlık görüntü modunda etkin köken (yoksa gömülü kabul edilir). */
  snap?: SnapshotRef | null;
}

export type ApiErrorKind = "network" | "timeout" | "http" | "parse" | "notfound";

export class ApiError extends Error {
  kind: ApiErrorKind;
  status?: number;
  detail?: string;
  url: string;

  constructor(kind: ApiErrorKind, message: string, url: string, status?: number, detail?: string) {
    super(message);
    this.name = "ApiError";
    this.kind = kind;
    this.status = status;
    this.detail = detail;
    this.url = url;
  }
}

function extractDetail(body: unknown): string | undefined {
  if (!body || typeof body !== "object") return undefined;
  const d = (body as { detail?: unknown }).detail;
  if (typeof d === "string") return d;
  if (Array.isArray(d)) {
    // FastAPI doğrulama hatası: [{loc, msg, type}]
    const msgs = d
      .map((x) => (x && typeof x === "object" && "msg" in x ? String((x as { msg: unknown }).msg) : null))
      .filter(Boolean);
    if (msgs.length) return msgs.join("; ");
  }
  return undefined;
}

export async function fetchJson<T>(
  url: string,
  opts: { timeoutMs?: number; snapshot?: boolean; signal?: AbortSignal } = {},
): Promise<T> {
  const ctrl = new AbortController();
  const timeoutMs = opts.timeoutMs ?? 30000;
  let timedOut = false;
  const timer = setTimeout(() => {
    timedOut = true;
    ctrl.abort();
  }, timeoutMs);
  const onAbort = () => ctrl.abort();
  opts.signal?.addEventListener("abort", onAbort);
  let res: Response;
  try {
    res = await fetch(url, {
      signal: ctrl.signal,
      headers: { Accept: "application/json" },
      cache: "no-store",
    });
  } catch (e) {
    clearTimeout(timer);
    opts.signal?.removeEventListener("abort", onAbort);
    if (timedOut) {
      throw new ApiError("timeout", `İstek zaman aşımına uğradı (${Math.round(timeoutMs / 1000)} sn).`, url);
    }
    const msg = e instanceof Error && e.message ? e.message : "bağlantı hatası";
    throw new ApiError(
      "network",
      opts.snapshot ? `Anlık görüntü dosyası okunamadı (${msg}).` : `Sunucuya ulaşılamadı (${msg}).`,
      url,
    );
  }
  clearTimeout(timer);
  opts.signal?.removeEventListener("abort", onAbort);

  const text = await res.text().catch(() => "");
  let body: unknown = undefined;
  let parsed = false;
  if (text) {
    try {
      body = JSON.parse(text);
      parsed = true;
    } catch {
      parsed = false;
    }
  }

  if (!res.ok) {
    const detail = extractDetail(body);
    if (res.status === 404) {
      throw new ApiError(
        "notfound",
        detail ?? (opts.snapshot ? "Anlık görüntü paketinde bu veri yok." : "İstenen kayıt bulunamadı (404)."),
        url,
        404,
        detail,
      );
    }
    if (res.status === 503) {
      throw new ApiError("http", detail ?? "Hizmet şu an kullanılamıyor (503).", url, 503, detail);
    }
    throw new ApiError(
      "http",
      detail ?? `Sunucu hatası: HTTP ${res.status}${res.statusText ? ` ${res.statusText}` : ""}.`,
      url,
      res.status,
      detail,
    );
  }
  if (!parsed) {
    // Statik sunucular eksik dosya için index.html döndürebilir → "veri yok" say
    if (opts.snapshot) throw new ApiError("notfound", "Anlık görüntü paketinde bu veri yok.", url, res.status);
    throw new ApiError("parse", "Sunucudan geçersiz yanıt alındı (JSON değil).", url, res.status);
  }
  return body as T;
}

const enc = encodeURIComponent;

function liveUrl(src: DataSource, path: string): string {
  return `${src.base}${path}`;
}

/** Gömülü anlık görüntü adresi; yol parçaları yalnızca istek için kodlanır. */
function snapUrl(path: string): string {
  return `${SNAPSHOT_BASE}/${path.split("/").map(enc).join("/")}`;
}

/** İki ISO zaman damgasını karşılaştırır (a > b → pozitif). Ayrıştırılamazsa metin olarak. */
export function compareIsoTimes(a: string | null | undefined, b: string | null | undefined): number {
  if (!a && !b) return 0;
  if (!a) return -1;
  if (!b) return 1;
  const ta = Date.parse(a);
  const tb = Date.parse(b);
  if (Number.isFinite(ta) && Number.isFinite(tb)) return ta === tb ? 0 : ta > tb ? 1 : -1;
  return a === b ? 0 : a > b ? 1 : -1;
}

async function readDownloaded<T>(slot: string, path: string): Promise<T> {
  const label = `indirilen paket: ${path}`;
  let text: string | null;
  try {
    text = await readBundleFile(slot, path);
  } catch (e) {
    const msg = e instanceof Error && e.message ? e.message : "bilinmeyen hata";
    throw new ApiError("network", `İndirilen veri okunamadı (${msg}).`, label);
  }
  if (text == null) throw new ApiError("notfound", "Anlık görüntü paketinde bu veri yok.", label, 404);
  try {
    return JSON.parse(text) as T;
  } catch {
    throw new ApiError("parse", "İndirilen veri dosyası bozuk (JSON değil). Ayarlar'dan gömülü veriye dönebilirsiniz.", label);
  }
}

/**
 * Boş, "." ya da ".." yol parçası içeren yollar okunmaz (ör. "?lig=../meta" → "teams/../meta.json"):
 * tarayıcı bu parçaları adreste çözerek başka bir anlık görüntü dosyasını getirirdi.
 */
function isUnsafeSnapshotPath(path: string): boolean {
  return path.split("/").some((s) => s === "" || s === "." || s === "..");
}

/** Etkin anlık görüntü kökeninden bir dosya okur (göreli ham yol, ör. "teams/E0.json"). */
async function readSnapshot<T>(src: DataSource, path: string): Promise<T> {
  if (isUnsafeSnapshotPath(path)) {
    throw new ApiError("notfound", "Anlık görüntü paketinde bu veri yok.", snapLabel(src, path), 404);
  }
  const ref = src.snap;
  if (ref?.origin === "downloaded" && ref.slot) return readDownloaded<T>(ref.slot, path);
  return fetchJson<T>(snapUrl(path), { snapshot: true });
}

function snapLabel(src: DataSource, path: string): string {
  return src.snap?.origin === "downloaded" ? `indirilen paket: ${path}` : snapUrl(path);
}

function isMeta(x: unknown): x is Meta {
  return !!x && typeof x === "object" && ("version" in x || "app" in x) && !Array.isArray(x);
}

function ensureArray<T>(x: unknown, what: string, url: string): T[] {
  if (!Array.isArray(x)) throw new ApiError("parse", `${what} yanıtı beklenen biçimde değil (dizi bekleniyordu).`, url);
  return x as T[];
}

// ---------------- Meta ve veri kaynağı çözümleme ----------------

export async function probeLive(base: string, timeoutMs = 5000): Promise<Meta> {
  const url = `${base}/api/meta`;
  const m = await fetchJson<unknown>(url, { timeoutMs });
  if (!isMeta(m)) throw new ApiError("parse", "Sunucu yanıtı bu uygulamanın API'sine benzemiyor (/api/meta).", url);
  return m;
}

/** Yalnızca uygulamayla gelen (gömülü) anlık görüntünün meta.json'u. */
export async function probeEmbeddedSnapshot(timeoutMs = 8000): Promise<Meta> {
  const url = snapUrl("meta.json");
  const m = await fetchJson<unknown>(url, { timeoutMs, snapshot: true });
  if (!isMeta(m)) throw new ApiError("notfound", "Anlık görüntü paketi bulunamadı (meta.json yok).", url);
  return m;
}

let activeSnapshot: SnapshotRef | null = null;

/**
 * IndexedDB yanıt vermezse (askıda kalan açılış) gömülü verinin kullanımı engellenmesin diye üst sınır
 * (gömülü veri yoksa bir kez yinelenir; bkz. resolveSnapshot).
 */
const STORE_TIMEOUT_MS = 5000;

function withTimeout<T>(p: Promise<T>, ms: number): Promise<T> {
  return new Promise<T>((resolve, reject) => {
    const t = setTimeout(() => reject(new Error(`IndexedDB ${Math.round(ms / 1000)} sn içinde yanıt vermedi`)), ms);
    p.then(
      (v) => {
        clearTimeout(t);
        resolve(v);
      },
      (e) => {
        clearTimeout(t);
        reject(e);
      },
    );
  });
}

/** Son çözümlemede seçilen anlık görüntü kökeni (henüz çözülmediyse null). */
export function getActiveSnapshotRef(): SnapshotRef | null {
  return activeSnapshot;
}

/**
 * Etkin anlık görüntüyü seçer: indirilen paket varsa ve gömülüden daha yeniyse (ya da gömülü yoksa) o,
 * aksi halde gömülü. İkisi de yoksa gömülü yolun hatası aynen fırlatılır.
 */
export async function resolveSnapshot(timeoutMs = 8000): Promise<{ meta: Meta; ref: SnapshotRef }> {
  let embedded: Meta | null = null;
  let embeddedErr: unknown = null;
  try {
    embedded = await probeEmbeddedSnapshot(timeoutMs);
  } catch (e) {
    embeddedErr = e;
  }
  let active = null;
  try {
    active = await withTimeout(getActiveBundle(), STORE_TIMEOUT_MS);
  } catch {
    // IndexedDB yok, açılamadı ya da yanıt vermedi → yalnızca gömülü. Gömülü veri de yoksa (anlık görüntüsüz CI
    // APK'sı) düşülecek başka kaynak olmadığından yavaş açılan IndexedDB'ye (ör. soğuk açılışta Android WebView)
    // bir kez daha süre tanınır; gömülü veri varsa beklenmez. Her iki durumda da IndexedDB sonradan yanıt verirse
    // UpdateManager'ın uzlaştırması veri kaynağını yeniden çözer (indirilen pakete geçilir).
    active = null;
    if (!embedded) {
      try {
        active = await withTimeout(getActiveBundle(), STORE_TIMEOUT_MS);
      } catch {
        active = null;
      }
    }
  }
  if (active && (!embedded || compareIsoTimes(active.generated_at, embedded.generated_at) > 0)) {
    try {
      const m = await withTimeout(readDownloaded<unknown>(active.slot, "meta.json"), STORE_TIMEOUT_MS);
      if (isMeta(m)) {
        activeSnapshot = { origin: "downloaded", slot: active.slot, generatedAt: m.generated_at ?? active.generated_at };
        return { meta: m, ref: activeSnapshot };
      }
    } catch {
      /* indirilen paket okunamadı → gömülüye düş */
    }
  }
  if (embedded) {
    activeSnapshot = { origin: "embedded", slot: null, generatedAt: embedded.generated_at ?? null };
    return { meta: embedded, ref: activeSnapshot };
  }
  activeSnapshot = null;
  throw embeddedErr;
}

/** Etkin anlık görüntünün meta.json'u (gömülü ya da indirilen; bkz. resolveSnapshot). */
export async function probeSnapshot(timeoutMs = 8000): Promise<Meta> {
  return (await resolveSnapshot(timeoutMs)).meta;
}

export async function getMeta(src: DataSource): Promise<Meta> {
  if (src.mode === "live") return probeLive(src.base, 15000);
  if (src.snap?.origin === "downloaded") {
    const m = await readSnapshot<unknown>(src, "meta.json");
    if (!isMeta(m)) throw new ApiError("parse", "İndirilen paketin meta.json dosyası beklenen biçimde değil.", snapLabel(src, "meta.json"));
    return m;
  }
  return probeEmbeddedSnapshot();
}

// ---------------- Katalog ----------------

export async function getLeagues(src: DataSource): Promise<League[]> {
  if (src.mode === "live") {
    const url = liveUrl(src, "/api/leagues");
    return ensureArray<League>(await fetchJson(url), "Lig listesi", url);
  }
  return ensureArray<League>(await readSnapshot(src, "leagues.json"), "Lig listesi", snapLabel(src, "leagues.json"));
}

export async function getTeams(src: DataSource, league: string): Promise<Team[]> {
  if (src.mode === "live") {
    const url = liveUrl(src, `/api/leagues/${enc(league)}/teams`);
    return ensureArray<Team>(await fetchJson(url), "Takım listesi", url);
  }
  const path = `teams/${league}.json`;
  return ensureArray<Team>(await readSnapshot(src, path), "Takım listesi", snapLabel(src, path));
}

function sortMatches(list: Match[], status: MatchStatusFilter): Match[] {
  const key = (m: Match) => `${m.date ?? ""}|${m.kickoff_utc ?? "~"}|${String(m.id).padStart(12, "0")}`;
  const sorted = [...list].sort((a, b) => (key(a) < key(b) ? -1 : key(a) > key(b) ? 1 : 0));
  return status === "played" ? sorted.reverse() : sorted;
}

export async function getMatches(
  src: DataSource,
  q: { league: string; teamId?: number | null; status: MatchStatusFilter; limit?: number },
): Promise<Match[]> {
  const limit = q.limit ?? (q.status === "played" ? 50 : 200);
  if (src.mode === "live") {
    const params = new URLSearchParams({ league: q.league, status: q.status, limit: String(limit) });
    if (q.teamId != null) params.set("team_id", String(q.teamId));
    const url = liveUrl(src, `/api/matches?${params.toString()}`);
    return ensureArray<Match>(await fetchJson(url), "Maç listesi", url);
  }
  // Anlık görüntü: gelecek + son oynanmış maçlar tek dosyada; süzme istemcide yapılır.
  const path = `matches/${q.league}.json`;
  const all = ensureArray<Match>(await readSnapshot(src, path), "Maç listesi", snapLabel(src, path));
  const filtered = all.filter((m) => {
    const played = m.status === "played";
    if (q.status === "played" ? !played : played) return false;
    if (q.teamId != null && m.home?.id !== q.teamId && m.away?.id !== q.teamId) return false;
    return true;
  });
  return sortMatches(filtered, q.status).slice(0, limit);
}

// ---------------- Analiz ----------------

export async function getAnalysis(src: DataSource, id: number, mode: AnalysisMode): Promise<Analysis> {
  if (src.mode === "live") {
    const url = liveUrl(src, `/api/matches/${enc(String(id))}/analysis?mode=${mode}`);
    return fetchJson<Analysis>(url, { timeoutMs: 90000 });
  }
  const name = mode === "closing" ? `${id}-closing.json` : `${id}.json`;
  const path = `analysis/${name}`;
  const url = snapLabel(src, path);
  try {
    return await readSnapshot<Analysis>(src, path);
  } catch (e) {
    if (e instanceof ApiError && e.kind === "notfound") {
      throw new ApiError(
        "notfound",
        mode === "closing"
          ? "Anlık görüntü paketinde bu maçın kapanış analizi yok. Paket, dışa aktarım anındaki gelecek maçları ve her ligin son oynanmış maçlarının bir kısmını içerir."
          : "Anlık görüntü paketinde bu maçın analizi yok. Anlık görüntü, dışa aktarım anındaki gelecek maçları ve her ligin son oynanmış maçlarının bir kısmını içerir; listede “Analiz” işareti olmayan maçlar pakete alınmamıştır.",
        url,
        404,
      );
    }
    throw e;
  }
}

// ---------------- Doğrulama, araştırma, veri kalitesi ----------------

export async function getBacktest(src: DataSource): Promise<BacktestSummary> {
  if (src.mode === "live") return fetchJson<BacktestSummary>(liveUrl(src, "/api/backtest/summary"));
  return readSnapshot<BacktestSummary>(src, "backtest.json");
}

export async function getResearch(src: DataSource, mode: AnalysisMode): Promise<ResearchSummary> {
  if (src.mode === "live") return fetchJson<ResearchSummary>(liveUrl(src, `/api/research/summary?mode=${mode}`));
  return readSnapshot<ResearchSummary>(src, mode === "closing" ? "research-closing.json" : "research.json");
}

export async function getDataQuality(src: DataSource): Promise<DataQualityReport> {
  if (src.mode === "live") return fetchJson<DataQualityReport>(liveUrl(src, "/api/data-quality"));
  return readSnapshot<DataQualityReport>(src, "data-quality.json");
}

export function errorMessage(e: unknown): string {
  if (e instanceof ApiError) return e.message;
  if (e instanceof Error) return e.message || "Bilinmeyen hata";
  return "Bilinmeyen hata";
}
