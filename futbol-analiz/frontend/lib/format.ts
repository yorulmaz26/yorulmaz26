// tr-TR biçimlendirme yardımcıları. Boş değerler için "—" döner.

export const DASH = "—";
const TZ = "Europe/Istanbul";
const MINUS = "−";

function isNum(x: unknown): x is number {
  return typeof x === "number" && Number.isFinite(x);
}

const nfCache = new Map<string, Intl.NumberFormat>();
function nf(opts: Intl.NumberFormatOptions): Intl.NumberFormat {
  const k = JSON.stringify(opts);
  let f = nfCache.get(k);
  if (!f) {
    f = new Intl.NumberFormat("tr-TR", opts);
    nfCache.set(k, f);
  }
  return f;
}

/** 0.473 → "%47,3" */
export function pct(x: number | null | undefined, digits = 1): string {
  if (!isNum(x)) return DASH;
  return nf({ style: "percent", minimumFractionDigits: digits, maximumFractionDigits: digits }).format(x);
}

/** İşaretli yüzde: 0.025 → "+%2,5", −0.004 → "−%0,4" */
export function spct(x: number | null | undefined, digits = 1): string {
  if (!isNum(x)) return DASH;
  const s = pct(Math.abs(x), digits);
  if (Math.abs(x) * 100 < Math.pow(10, -digits) / 2) return s;
  return `${x > 0 ? "+" : MINUS}${s}`;
}

/** Ondalık sayı: 1.553 → "1,55" */
export function num(x: number | null | undefined, digits = 2, minDigits?: number): string {
  if (!isNum(x)) return DASH;
  return nf({ minimumFractionDigits: minDigits ?? digits, maximumFractionDigits: digits })
    .format(x)
    .replace("-", MINUS);
}

/** Tamsayı: 150000 → "150.000" */
export function int(x: number | null | undefined): string {
  if (!isNum(x)) return DASH;
  return nf({ maximumFractionDigits: 0 }).format(x).replace("-", MINUS);
}

/** İşaretli ondalık: −0.012 → "−0,012" */
export function signed(x: number | null | undefined, digits = 3): string {
  if (!isNum(x)) return DASH;
  const s = nf({ minimumFractionDigits: digits, maximumFractionDigits: digits }).format(Math.abs(x));
  if (Math.abs(x) < Math.pow(10, -digits) / 2) return s;
  return `${x > 0 ? "+" : MINUS}${s}`;
}

/** Olasılık farkı (puan): 0.021 → "+2,1" */
export function pp(x: number | null | undefined, digits = 1): string {
  if (!isNum(x)) return DASH;
  return signed(x * 100, digits);
}

/** Oran: 2.05 → "2,05" */
export function odds(x: number | null | undefined): string {
  return num(x, 2);
}

/** p-değeri: küçük değerleri "< 0,0001" gösterir. */
export function pval(x: number | null | undefined): string {
  if (!isNum(x)) return DASH;
  if (x < 0.0001) return "< 0,0001";
  if (x < 0.001) return num(x, 4);
  return num(x, 3);
}

/** Bayt: 6123456 → "5,8 MB" (1024 tabanlı) */
export function bytes(x: number | null | undefined): string {
  if (!isNum(x) || x < 0) return DASH;
  if (x < 1024) return `${int(x)} B`;
  const units = ["KB", "MB", "GB"];
  let v = x / 1024;
  let i = 0;
  while (v >= 1024 && i < units.length - 1) {
    v /= 1024;
    i++;
  }
  return `${num(v, v < 10 ? 1 : 0)} ${units[i]}`;
}

function parseDateOnly(d: string): Date | null {
  const m = /^(\d{4})-(\d{2})-(\d{2})$/.exec(d);
  if (!m) return null;
  // Öğlen UTC: saat dilimi kaymasıyla gün değişmez
  return new Date(Date.UTC(Number(m[1]), Number(m[2]) - 1, Number(m[3]), 12, 0, 0));
}

function toDate(v: string | null | undefined): Date | null {
  if (!v) return null;
  const only = parseDateOnly(v);
  if (only) return only;
  const d = new Date(v);
  return Number.isNaN(d.getTime()) ? null : d;
}

/** "2026-12-07" → "7 Ara 2026" */
export function dateShort(v: string | null | undefined): string {
  const d = toDate(v);
  if (!d) return v ? String(v) : DASH;
  return new Intl.DateTimeFormat("tr-TR", { day: "numeric", month: "short", year: "numeric", timeZone: TZ }).format(d);
}

/** "2026-12-07" → "7 Aralık 2026 Pazartesi" */
export function dateLong(v: string | null | undefined): string {
  const d = toDate(v);
  if (!d) return v ? String(v) : DASH;
  return new Intl.DateTimeFormat("tr-TR", {
    day: "numeric",
    month: "long",
    year: "numeric",
    weekday: "long",
    timeZone: TZ,
  }).format(d);
}

/** UTC zaman damgası → İstanbul saati "19:00" */
export function timeTR(v: string | null | undefined): string {
  if (!v || parseDateOnly(v)) return DASH;
  const d = toDate(v);
  if (!d) return DASH;
  return new Intl.DateTimeFormat("tr-TR", { hour: "2-digit", minute: "2-digit", timeZone: TZ }).format(d);
}

/** UTC zaman damgası → "6 Ara 2026 15:00" (İstanbul) */
export function dateTime(v: string | null | undefined): string {
  if (!v) return DASH;
  if (parseDateOnly(v)) return dateShort(v);
  const d = toDate(v);
  if (!d) return String(v);
  return new Intl.DateTimeFormat("tr-TR", {
    day: "numeric",
    month: "short",
    year: "numeric",
    hour: "2-digit",
    minute: "2-digit",
    timeZone: TZ,
  }).format(d);
}

/** Maçın İstanbul saatine göre yerel tarihi (gruplama için) "YYYY-MM-DD" */
export function localDateKey(date: string, kickoff: string | null | undefined): string {
  if (kickoff) {
    const d = toDate(kickoff);
    if (d) {
      const parts = new Intl.DateTimeFormat("en-CA", {
        year: "numeric",
        month: "2-digit",
        day: "2-digit",
        timeZone: TZ,
      }).format(d);
      return parts;
    }
  }
  return date;
}

export const OUTCOME_LABEL: Record<string, string> = {
  home: "Ev sahibi (1)",
  draw: "Beraberlik (X)",
  away: "Deplasman (2)",
};

export const OUTCOME_SHORT: Record<string, string> = { home: "1", draw: "X", away: "2" };

export const RESULT_CODE_LABEL: Record<string, string> = {
  H: "1",
  D: "X",
  A: "2",
  O25: "Üst 2.5",
  OVER25: "Üst 2.5",
  over: "Üst 2.5",
  U25: "Alt 2.5",
  BTTS: "KG Var",
};

export function resultLabel(code: string | null | undefined): string {
  if (!code) return DASH;
  return RESULT_CODE_LABEL[code] ?? RESULT_CODE_LABEL[code.toUpperCase()] ?? code;
}

export const PHASE_LABEL: Record<string, string> = {
  early: "Erken",
  closing: "Kapanış",
  collected: "Toplanan",
  opening: "Açılış",
};

export function phaseLabel(p: string | null | undefined): string {
  if (!p) return DASH;
  return PHASE_LABEL[p] ?? p;
}

export const XG_KIND_LABEL: Record<string, string> = {
  gercek: "gerçek xG",
  sut_tabanli: "şut tabanlı tahmin (sxG)",
  yok: "xG yok",
};

export function xgKindLabel(k: string | null | undefined): string {
  if (!k) return DASH;
  return XG_KIND_LABEL[k] ?? k;
}

export const MARKET_LABEL: Record<string, string> = {
  "1X2": "1X2",
  OU25: "Üst 2.5",
  BTTS: "KG",
};

export function marketLabel(m: string): string {
  return MARKET_LABEL[m] ?? MARKET_LABEL[m.toUpperCase()] ?? m;
}

export const MODE_LABEL: Record<string, string> = {
  early: "Erken analiz",
  closing: "Kapanış analizi",
};

export function modeLabel(m: string | null | undefined): string {
  if (!m) return DASH;
  return MODE_LABEL[m] ?? m;
}

export const METRIC_LABEL: Record<string, string> = {
  brier: "Brier",
  logloss: "Log Loss",
  rps: "RPS",
  accuracy: "İsabet",
  ece: "ECE",
};

export function metricLabel(m: string): string {
  return METRIC_LABEL[m] ?? m;
}

export const SOURCE_KEY_LABEL: Record<string, string> = {
  model_a: "Model A",
  market: "Piyasa",
  knn: "Benzer maçlar",
  patterns: "Örüntüler",
};

export function sourceKeyLabel(k: string): string {
  return SOURCE_KEY_LABEL[k] ?? k;
}

/** Değeri olasılık mı yoksa düz sayı mı göstereceğine karar veren genel biçimlendirici. */
export function anyValue(v: unknown, digits = 2): string {
  if (v === null || v === undefined || v === "") return DASH;
  if (typeof v === "boolean") return v ? "Evet" : "Hayır";
  if (typeof v === "number") {
    if (!Number.isFinite(v)) return DASH;
    if (Number.isInteger(v)) return int(v);
    return num(v, Math.abs(v) < 0.01 ? 4 : digits, 0);
  }
  if (Array.isArray(v)) return v.map((x) => anyValue(x, digits)).join(" … ");
  if (typeof v === "object") return JSON.stringify(v);
  return String(v);
}

export function clamp01(x: number): number {
  return Math.max(0, Math.min(1, x));
}

export { isNum };
