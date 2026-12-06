// Veri katmanı: canlı API (docs/API.md §1–8) ya da statik anlık görüntü (§9).
// Uygulama hiçbir koşulda yerleşik/örnek veri döndürmez: veri yoksa hata fırlatılır
// ve arayüz bunu açık bir boş-durum / hata mesajı olarak gösterir.

import { SNAPSHOT_BASE } from "./settings";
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

export interface DataSource {
  mode: ResolvedMode;
  /** Canlı mod için sunucu kökü ("" = aynı köken). */
  base: string;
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

function snapUrl(path: string): string {
  return `${SNAPSHOT_BASE}/${path}`;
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

export async function probeSnapshot(timeoutMs = 8000): Promise<Meta> {
  const url = snapUrl("meta.json");
  const m = await fetchJson<unknown>(url, { timeoutMs, snapshot: true });
  if (!isMeta(m)) throw new ApiError("notfound", "Anlık görüntü paketi bulunamadı (meta.json yok).", url);
  return m;
}

export async function getMeta(src: DataSource): Promise<Meta> {
  return src.mode === "live" ? probeLive(src.base, 15000) : probeSnapshot();
}

// ---------------- Katalog ----------------

export async function getLeagues(src: DataSource): Promise<League[]> {
  const url = src.mode === "live" ? liveUrl(src, "/api/leagues") : snapUrl("leagues.json");
  return ensureArray<League>(await fetchJson(url, { snapshot: src.mode === "snapshot" }), "Lig listesi", url);
}

export async function getTeams(src: DataSource, league: string): Promise<Team[]> {
  const url =
    src.mode === "live" ? liveUrl(src, `/api/leagues/${enc(league)}/teams`) : snapUrl(`teams/${enc(league)}.json`);
  return ensureArray<Team>(await fetchJson(url, { snapshot: src.mode === "snapshot" }), "Takım listesi", url);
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
  const url = snapUrl(`matches/${enc(q.league)}.json`);
  const all = ensureArray<Match>(await fetchJson(url, { snapshot: true }), "Maç listesi", url);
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
  const url = snapUrl(`analysis/${enc(name)}`);
  try {
    return await fetchJson<Analysis>(url, { snapshot: true });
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
  const url = src.mode === "live" ? liveUrl(src, "/api/backtest/summary") : snapUrl("backtest.json");
  return fetchJson<BacktestSummary>(url, { snapshot: src.mode === "snapshot" });
}

export async function getResearch(src: DataSource, mode: AnalysisMode): Promise<ResearchSummary> {
  const url =
    src.mode === "live"
      ? liveUrl(src, `/api/research/summary?mode=${mode}`)
      : snapUrl(mode === "closing" ? "research-closing.json" : "research.json");
  return fetchJson<ResearchSummary>(url, { snapshot: src.mode === "snapshot" });
}

export async function getDataQuality(src: DataSource): Promise<DataQualityReport> {
  const url = src.mode === "live" ? liveUrl(src, "/api/data-quality") : snapUrl("data-quality.json");
  return fetchJson<DataQualityReport>(url, { snapshot: src.mode === "snapshot" });
}

export function errorMessage(e: unknown): string {
  if (e instanceof ApiError) return e.message;
  if (e instanceof Error) return e.message || "Bilinmeyen hata";
  return "Bilinmeyen hata";
}
