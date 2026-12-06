// Grafik renkleri — globals.css @theme belirteçleriyle aynı değerler.
// Tümü koyu yüzeyde (#121821) renk körlüğü doğrulayıcısından geçti.

export const OUTCOME_COLOR: Record<string, string> = {
  home: "#4a95ef",
  draw: "#c9930f",
  away: "#e4587c",
};

export const MODEL_COLOR: Record<string, string> = {
  A: "#00a888",
  B: "#9887ef",
  MARKET: "#e76624",
  DC: "#338ced",
  TABAN: "#8593a3",
};

export const SOURCE_COLOR: Record<string, string> = {
  model_a: "#00a888",
  market: "#e76624",
  knn: "#338ced",
  patterns: "#d28e05",
};

export const FALLBACK_SERIES = ["#338ced", "#e76624", "#00a888", "#d28e05", "#e24d8b", "#0aac23", "#9887ef", "#eb6263"];

export const CHART = {
  surface: "#121821",
  grid: "#263241",
  axis: "#475569",
  ink: "#e6edf3",
  ink2: "#a9b6c3",
  ink3: "#8593a3",
  observed: "#9887ef",
  implied: "#e76624",
};

function hexToRgb(h: string): [number, number, number] {
  const v = h.replace("#", "");
  return [parseInt(v.slice(0, 2), 16), parseInt(v.slice(2, 4), 16), parseInt(v.slice(4, 6), 16)];
}

const SEQ = ["#14233a", "#173a63", "#1b5291", "#2370cd", "#519ced", "#9dc8f7"].map(hexToRgb);

/** Sıralı tek renk tonu (koyu yüzeyde: düşük = yüzeye yakın, yüksek = parlak mavi). t ∈ [0,1] */
export function seqColor(t: number): string {
  const x = Math.max(0, Math.min(1, t)) * (SEQ.length - 1);
  const i = Math.min(Math.floor(x), SEQ.length - 2);
  const f = x - i;
  const a = SEQ[i];
  const b = SEQ[i + 1];
  const c = a.map((v, k) => Math.round(v + (b[k] - v) * f));
  return `rgb(${c[0]},${c[1]},${c[2]})`;
}

/** Sıralı rengin üzerine yazılacak metin rengi */
export function seqInk(t: number): string {
  return t > 0.62 ? "#0b0f14" : "#e6edf3";
}
