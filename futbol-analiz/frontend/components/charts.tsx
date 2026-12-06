"use client";

import { useEffect, useMemo, useRef, useState, type ReactNode } from "react";
import { CHART, OUTCOME_COLOR, seqColor, seqInk } from "@/lib/colors";
import { DASH, OUTCOME_SHORT, clamp01, isNum, num, pct } from "@/lib/format";
import type { Interval, Probs3 } from "@/lib/types";
import { Legend, cx } from "./ui";

const OUTCOMES = ["home", "draw", "away"] as const;

// ---------------- Yardımcılar ----------------

export function useWidth<T extends HTMLElement>(initial = 600): [React.RefObject<T | null>, number] {
  const ref = useRef<T>(null);
  const [w, setW] = useState(initial);
  useEffect(() => {
    const el = ref.current;
    if (!el) return;
    const update = () => setW(Math.max(200, Math.floor(el.getBoundingClientRect().width)));
    update();
    if (typeof ResizeObserver === "undefined") return;
    const ro = new ResizeObserver(update);
    ro.observe(el);
    return () => ro.disconnect();
  }, []);
  return [ref, w];
}

function niceTicks(min: number, max: number, count = 5): number[] {
  if (!(max > min)) return [min];
  const span = max - min;
  const step0 = span / count;
  const mag = Math.pow(10, Math.floor(Math.log10(step0)));
  const norm = step0 / mag;
  const step = (norm >= 5 ? 10 : norm >= 2 ? 5 : norm >= 1 ? 2 : 1) * mag;
  const start = Math.ceil(min / step) * step;
  const out: number[] = [];
  for (let v = start; v <= max + step * 1e-6; v += step) out.push(Number(v.toFixed(10)));
  return out;
}

function Tooltip({ x, y, width, children }: { x: number; y: number; width: number; children: ReactNode }) {
  const left = Math.min(Math.max(x + 12, 4), Math.max(4, width - 184));
  return (
    <div
      className="pointer-events-none absolute z-10 w-44 rounded-lg border border-line-strong bg-surface-3/95 px-2.5 py-2 text-xs shadow-lg"
      style={{ left, top: Math.max(0, y - 10) }}
      role="presentation"
    >
      {children}
    </div>
  );
}

function TipRow({ color, label, value }: { color: string; label: string; value: string }) {
  return (
    <div className="flex items-center justify-between gap-2">
      <span className="inline-flex min-w-0 items-center gap-1.5 text-ink-2">
        <span aria-hidden className="inline-block h-0.5 w-3 shrink-0 rounded" style={{ background: color }} />
        <span className="truncate">{label}</span>
      </span>
      <strong className="tabular text-ink">{value}</strong>
    </div>
  );
}

// ---------------- 1/X/2 yığılmış çubuk ----------------

export function ProbStackBar({ probs, label, height = 28 }: { probs: Probs3 | null | undefined; label: string; height?: number }) {
  if (!probs || !OUTCOMES.some((o) => isNum(probs[o]))) {
    return <div className="text-sm text-ink-3">Olasılık yok</div>;
  }
  const vals = OUTCOMES.map((o) => (isNum(probs[o]) ? Math.max(0, probs[o] as number) : 0));
  const tot = vals.reduce((a, b) => a + b, 0) || 1;
  const aria = `${label}: ${OUTCOMES.map((o, i) => `${OUTCOME_SHORT[o]} ${pct(vals[i])}`).join(", ")}`;
  return (
    <div role="img" aria-label={aria} className="flex w-full gap-[2px] overflow-hidden rounded-md" style={{ height }}>
      {OUTCOMES.map((o, i) => {
        const share = vals[i] / tot;
        if (share <= 0) return null;
        const showText = share >= 0.14;
        return (
          <div
            key={o}
            title={`${OUTCOME_SHORT[o]}: ${pct(vals[i])}`}
            className="flex items-center justify-center text-[0.72rem] font-semibold"
            style={{ width: `${share * 100}%`, background: OUTCOME_COLOR[o], color: "#0b0f14" }}
          >
            {showText ? `${OUTCOME_SHORT[o]} ${pct(vals[i], 0)}` : null}
          </div>
        );
      })}
    </div>
  );
}

// ---------------- Olasılık çubukları (aralıklı) ----------------

export function ProbBars({
  probs,
  intervals,
  labels,
  note,
}: {
  probs: Probs3 | null | undefined;
  intervals?: Partial<Record<string, Interval>> | null;
  labels?: Record<string, string>;
  /** Aralığın ne olduğunu anlatan not (ör. Model A interval_note); verilirse genel açıklamanın yerine geçer */
  note?: string | null;
}) {
  if (!probs) return <div className="text-sm text-ink-3">Olasılık yok</div>;
  const lab = labels ?? { home: "1 · Ev sahibi", draw: "X · Beraberlik", away: "2 · Deplasman" };
  return (
    <div className="space-y-2.5">
      {OUTCOMES.map((o) => {
        const v = probs[o];
        const iv = intervals?.[o];
        const lo = iv && isNum(iv[0]) ? clamp01(iv[0]) : null;
        const hi = iv && isNum(iv[1]) ? clamp01(iv[1]) : null;
        return (
          <div key={o} className="grid grid-cols-[6.5rem_1fr_3.75rem] items-center gap-2 sm:grid-cols-[8rem_1fr_4rem]">
            <span className="truncate text-sm text-ink-2">{lab[o]}</span>
            <div
              className="relative h-5 rounded bg-surface-3"
              role="img"
              aria-label={`${lab[o]}: ${pct(v)}${lo !== null && hi !== null ? `, aralık ${pct(lo)} – ${pct(hi)}` : ""}`}
            >
              {isNum(v) ? (
                <div
                  className="absolute inset-y-0 left-0 rounded-r"
                  style={{ width: `${clamp01(v) * 100}%`, background: OUTCOME_COLOR[o] }}
                />
              ) : null}
              {lo !== null && hi !== null ? (
                <div
                  className="absolute top-1/2 h-2.5 -translate-y-1/2 border-x-2 border-ink"
                  style={{ left: `${lo * 100}%`, width: `${Math.max(0.5, (hi - lo) * 100)}%` }}
                  title={`Aralık: ${pct(lo)} – ${pct(hi)}`}
                >
                  <div className="absolute inset-x-0 top-1/2 h-0.5 -translate-y-1/2 bg-ink" />
                </div>
              ) : null}
            </div>
            <span className="tabular text-right text-sm font-semibold text-ink">{pct(v)}</span>
          </div>
        );
      })}
      {intervals && OUTCOMES.some((o) => intervals[o]) ? (
        <p className="text-xs text-ink-3">
          {note
            ? `Bıyıklar: ${note} Bu aralık yalnızca bu kaynağı yansıtır; toplam tahmin belirsizliği daha geniştir.`
            : "Bıyıklar belirsizlik aralığını gösterir."}
        </p>
      ) : null}
    </div>
  );
}

// ---------------- Tek değerli yatay çubuk ----------------

export function MeterBar({
  value,
  max = 1,
  color = "#338ced",
  label,
  valueText,
  className,
}: {
  value: number | null | undefined;
  max?: number;
  color?: string;
  label: string;
  valueText?: string;
  className?: string;
}) {
  const w = isNum(value) && max > 0 ? clamp01(value / max) : 0;
  return (
    <div className={cx("flex min-w-0 items-center gap-2", className)}>
      <div
        className="relative h-2.5 min-w-[3rem] flex-1 rounded bg-surface-3"
        role="img"
        aria-label={`${label}: ${valueText ?? pct(value)}`}
      >
        <div className="absolute inset-y-0 left-0 rounded-r" style={{ width: `${w * 100}%`, background: color }} />
      </div>
      <span className="tabular w-14 shrink-0 text-right text-xs font-medium text-ink">{valueText ?? pct(value)}</span>
    </div>
  );
}

// ---------------- Gözlenen vs ima edilen (yan yana) ----------------

export function PairedDistBars({
  a,
  aCi,
  b,
  aLabel,
  bLabel,
  aColor = CHART.observed,
  bColor = CHART.implied,
}: {
  a: Probs3 | null | undefined;
  aCi?: Partial<Record<string, Interval>> | null;
  b: Probs3 | null | undefined;
  aLabel: string;
  bLabel: string;
  aColor?: string;
  bColor?: string;
}) {
  if (!a && !b) return <div className="text-sm text-ink-3">Dağılım yok</div>;
  const maxV = Math.max(
    0.1,
    ...OUTCOMES.flatMap((o) => [a?.[o], b?.[o], aCi?.[o]?.[1]].filter(isNum) as number[]),
  );
  const scale = Math.min(1, Math.ceil(maxV * 10) / 10);
  const Row = ({ v, color, label, ci }: { v: number | null | undefined; color: string; label: string; ci?: Interval }) => {
    const lo = ci && isNum(ci[0]) ? ci[0] : null;
    const hi = ci && isNum(ci[1]) ? ci[1] : null;
    return (
      <div className="grid grid-cols-[1fr_3.75rem] items-center gap-2">
        <div
          className="relative h-3.5 rounded bg-surface-3"
          role="img"
          aria-label={`${label}: ${pct(v)}${lo !== null && hi !== null ? ` (%95 GA ${pct(lo)} – ${pct(hi)})` : ""}`}
        >
          {isNum(v) ? (
            <div
              className="absolute inset-y-0 left-0 rounded-r"
              style={{ width: `${clamp01(v / scale) * 100}%`, background: color }}
            />
          ) : null}
          {lo !== null && hi !== null ? (
            <div
              className="absolute top-1/2 h-2.5 -translate-y-1/2 border-x-2 border-ink"
              style={{ left: `${clamp01(lo / scale) * 100}%`, width: `${Math.max(0.5, clamp01((hi - lo) / scale) * 100)}%` }}
            >
              <div className="absolute inset-x-0 top-1/2 h-0.5 -translate-y-1/2 bg-ink" />
            </div>
          ) : null}
        </div>
        <span className="tabular text-right text-xs font-medium text-ink">{pct(v)}</span>
      </div>
    );
  };
  return (
    <div className="space-y-3">
      <Legend
        items={[
          { label: aLabel, color: aColor },
          { label: bLabel, color: bColor },
        ]}
      />
      {OUTCOMES.map((o) => (
        <div key={o} className="grid grid-cols-[2.25rem_1fr] items-center gap-2">
          <span className="text-sm font-semibold text-ink-2">{OUTCOME_SHORT[o]}</span>
          <div className="space-y-1">
            <Row v={a?.[o]} color={aColor} label={`${OUTCOME_SHORT[o]} ${aLabel}`} ci={aCi?.[o]} />
            <Row v={b?.[o]} color={bColor} label={`${OUTCOME_SHORT[o]} ${bLabel}`} />
          </div>
        </div>
      ))}
      <p className="text-xs text-ink-3">
        Çubuk ölçeği 0 – {pct(scale, 0)}. {aCi ? "Bıyıklar %95 güven aralığıdır." : ""}
      </p>
    </div>
  );
}

// ---------------- Skor matrisi ısı haritası ----------------

export function ScoreHeatmap({
  matrix,
  homeName,
  awayName,
}: {
  matrix: (number | null)[][] | null | undefined;
  homeName: string;
  awayName: string;
}) {
  if (!matrix || !matrix.length) return <div className="text-sm text-ink-3">Skor matrisi yok</div>;
  const rows = matrix.slice(0, 7).map((r) => (r ?? []).slice(0, 7));
  const ncol = Math.max(...rows.map((r) => r.length));
  const flat = rows.flat().filter(isNum) as number[];
  const max = Math.max(1e-9, ...flat);
  return (
    <div className="min-w-0 max-w-[30rem]">
      <div className="mb-1.5 space-y-0.5 text-xs text-ink-3">
        <div>
          <span aria-hidden>↓ </span>Satır: ev sahibi golü <span className="text-ink-2">({homeName})</span>
        </div>
        <div>
          <span aria-hidden>→ </span>Sütun: deplasman golü <span className="text-ink-2">({awayName})</span>
        </div>
      </div>
      <div
        role="table"
        aria-label={`Skor olasılık matrisi: satır ${homeName} golü, sütun ${awayName} golü`}
        className="grid gap-[2px]"
        style={{ gridTemplateColumns: `1.5rem repeat(${ncol}, minmax(0, 1fr))` }}
      >
        <div role="row" className="contents">
          <div role="columnheader" aria-label="Ev golü / deplasman golü" />
          {Array.from({ length: ncol }).map((_, j) => (
            <div key={j} role="columnheader" className="py-0.5 text-center text-xs font-semibold text-ink-2">
              {j}
            </div>
          ))}
        </div>
        {rows.map((r, i) => (
          <div role="row" key={i} className="contents">
            <div role="rowheader" className="flex items-center justify-center text-xs font-semibold text-ink-2">
              {i}
            </div>
            {Array.from({ length: ncol }).map((_, j) => {
              const v = r[j];
              const t = isNum(v) ? Math.sqrt(v / max) : 0;
              return (
                <div
                  role="cell"
                  key={j}
                  title={`${i}-${j}: ${pct(v)}`}
                  aria-label={`Skor ${i}-${j}: ${pct(v)}`}
                  className="flex aspect-[4/3] items-center justify-center rounded-[3px] text-[0.62rem] font-medium tabular sm:text-[0.7rem]"
                  style={{ background: isNum(v) ? seqColor(t) : CHART.surface, color: seqInk(t) }}
                >
                  {isNum(v) ? (v >= 0.005 ? pct(v, v >= 0.1 ? 0 : 1) : "<%1") : DASH}
                </div>
              );
            })}
          </div>
        ))}
      </div>
      <div className="mt-2 flex items-center gap-2 text-xs text-ink-3">
        <span>düşük</span>
        <span
          aria-hidden
          className="h-2 w-24 rounded"
          style={{ background: `linear-gradient(90deg, ${seqColor(0)}, ${seqColor(0.5)}, ${seqColor(1)})` }}
        />
        <span>yüksek (en yüksek hücre {pct(max)})</span>
      </div>
    </div>
  );
}

// ---------------- Çizgi grafik (oran değişimi) ----------------

export interface LinePoint {
  label: string;
  sublabel?: string;
}

export interface LineSeries {
  key: string;
  name: string;
  color: string;
  values: (number | null)[];
}

export function CategoryLineChart({
  points,
  series,
  yLabel,
  formatY = (v) => num(v, 2),
  height = 260,
  ariaLabel,
}: {
  points: LinePoint[];
  series: LineSeries[];
  yLabel?: string;
  formatY?: (v: number) => string;
  height?: number;
  ariaLabel: string;
}) {
  const [ref, width] = useWidth<HTMLDivElement>();
  const [hover, setHover] = useState<number | null>(null);
  const all = series.flatMap((s) => s.values.filter(isNum) as number[]);
  if (!points.length || !all.length) return <div className="text-sm text-ink-3">Grafik için veri yok</div>;
  let lo = Math.min(...all);
  let hi = Math.max(...all);
  if (hi - lo < 0.2) {
    lo -= 0.1;
    hi += 0.1;
  }
  const pad = (hi - lo) * 0.12;
  lo = Math.max(1, lo - pad);
  hi = hi + pad;
  const m = { l: 44, r: 56, t: 14, b: 46 };
  const iw = Math.max(40, width - m.l - m.r);
  const ih = height - m.t - m.b;
  const n = points.length;
  const xs = (i: number) => m.l + (n === 1 ? iw / 2 : (i / (n - 1)) * iw);
  const ys = (v: number) => m.t + ih - ((v - lo) / (hi - lo)) * ih;
  const ticks = niceTicks(lo, hi, 4);
  const maxLabels = Math.max(2, Math.floor(iw / 70));
  const labelEvery = Math.ceil(n / maxLabels);

  const onMove = (e: React.PointerEvent<SVGSVGElement>) => {
    const r = (e.currentTarget as SVGSVGElement).getBoundingClientRect();
    const x = e.clientX - r.left;
    let best = 0;
    let bd = Infinity;
    for (let i = 0; i < n; i++) {
      const d = Math.abs(xs(i) - x);
      if (d < bd) {
        bd = d;
        best = i;
      }
    }
    setHover(best);
  };

  return (
    <div ref={ref} className="relative w-full">
      <svg
        width={width}
        height={height}
        role="img"
        aria-label={ariaLabel}
        onPointerMove={onMove}
        onPointerLeave={() => setHover(null)}
        className="block touch-pan-y"
      >
        {ticks.map((t) => (
          <g key={t}>
            <line x1={m.l} x2={m.l + iw} y1={ys(t)} y2={ys(t)} stroke={CHART.grid} strokeWidth={1} />
            <text x={m.l - 6} y={ys(t)} dy="0.32em" textAnchor="end" fontSize={11} fill={CHART.ink3}>
              {formatY(t)}
            </text>
          </g>
        ))}
        {yLabel ? (
          <text x={m.l} y={m.t - 4} fontSize={11} fill={CHART.ink3}>
            {yLabel}
          </text>
        ) : null}
        {points.map((p, i) =>
          i % labelEvery === 0 || i === n - 1 ? (
            <g key={i}>
              <text x={xs(i)} y={height - m.b + 18} textAnchor="middle" fontSize={11} fill={CHART.ink2}>
                {p.label}
              </text>
              {p.sublabel ? (
                <text x={xs(i)} y={height - m.b + 32} textAnchor="middle" fontSize={10} fill={CHART.ink3}>
                  {p.sublabel}
                </text>
              ) : null}
            </g>
          ) : null,
        )}
        {hover !== null ? (
          <line x1={xs(hover)} x2={xs(hover)} y1={m.t} y2={m.t + ih} stroke={CHART.axis} strokeWidth={1} />
        ) : null}
        {series.map((s) => {
          const segs: string[] = [];
          let cur = "";
          s.values.forEach((v, i) => {
            if (!isNum(v)) {
              if (cur) segs.push(cur);
              cur = "";
              return;
            }
            cur += `${cur ? "L" : "M"}${xs(i)},${ys(v)}`;
          });
          if (cur) segs.push(cur);
          const lastIdx = s.values.reduce<number>((acc, v, i) => (isNum(v) ? i : acc), -1);
          return (
            <g key={s.key}>
              {segs.map((d, k) => (
                <path key={k} d={d} fill="none" stroke={s.color} strokeWidth={2} strokeLinejoin="round" strokeLinecap="round" />
              ))}
              {s.values.map((v, i) =>
                isNum(v) ? (
                  <circle key={i} cx={xs(i)} cy={ys(v)} r={4.5} fill={s.color} stroke={CHART.surface} strokeWidth={2} />
                ) : null,
              )}
              {lastIdx >= 0 ? (
                <text
                  x={xs(lastIdx) + 8}
                  y={ys(s.values[lastIdx] as number)}
                  dy="0.32em"
                  fontSize={11}
                  fontWeight={600}
                  fill={CHART.ink}
                >
                  {s.name} {formatY(s.values[lastIdx] as number)}
                </text>
              ) : null}
            </g>
          );
        })}
      </svg>
      {hover !== null ? (
        <Tooltip x={xs(hover)} y={m.t} width={width}>
          <div className="mb-1 font-semibold text-ink">
            {points[hover].label}
            {points[hover].sublabel ? <span className="ml-1 font-normal text-ink-3">{points[hover].sublabel}</span> : null}
          </div>
          {series.map((s) => (
            <TipRow key={s.key} color={s.color} label={s.name} value={isNum(s.values[hover]) ? formatY(s.values[hover] as number) : DASH} />
          ))}
        </Tooltip>
      ) : null}
    </div>
  );
}

// ---------------- Güvenilirlik (kalibrasyon) grafiği ----------------

export interface XYPoint {
  x: number;
  y: number | null;
  lo?: number | null;
  hi?: number | null;
  n?: number | null;
}

export interface XYSeries {
  key: string;
  name: string;
  color: string;
  points: XYPoint[];
}

export function ReliabilityChart({
  series,
  diagonal = true,
  xLabel = "Tahmin edilen olasılık",
  yLabel = "Gözlenen sıklık",
  height = 300,
  ariaLabel,
  unitPct = true,
}: {
  series: XYSeries[];
  diagonal?: boolean;
  xLabel?: string;
  yLabel?: string;
  height?: number;
  ariaLabel: string;
  unitPct?: boolean;
}) {
  const [ref, width] = useWidth<HTMLDivElement>();
  const [hover, setHover] = useState<{ s: number; i: number } | null>(null);
  const pts = series.flatMap((s) => s.points.filter((p) => isNum(p.x) && isNum(p.y)));
  const extent = useMemo(() => {
    const xsAll = pts.map((p) => p.x);
    const ysAll = pts.flatMap((p) => [p.y, p.lo, p.hi].filter(isNum) as number[]);
    const lo = Math.min(...xsAll, ...ysAll);
    const hi = Math.max(...xsAll, ...ysAll);
    return { lo, hi };
  }, [pts]);
  if (!pts.length) return <div className="text-sm text-ink-3">Grafik için veri yok</div>;
  // Olasılık ölçeği: 0–1 aralığında 0,1'e yuvarlanmış kapsayan pencere
  let dmin = unitPct ? Math.max(0, Math.floor(extent.lo * 10) / 10) : extent.lo;
  let dmax = unitPct ? Math.min(1, Math.ceil(extent.hi * 10) / 10) : extent.hi;
  if (dmax - dmin < 0.1) {
    dmin = Math.max(0, dmin - 0.05);
    dmax = Math.min(1, dmax + 0.05);
  }
  const size = Math.min(width, 560);
  const m = { l: 52, r: 14, t: 12, b: 40 };
  const iw = size - m.l - m.r;
  const ih = Math.min(height, size) - m.t - m.b;
  const h = ih + m.t + m.b;
  const sx = (v: number) => m.l + ((v - dmin) / (dmax - dmin)) * iw;
  const sy = (v: number) => m.t + ih - ((v - dmin) / (dmax - dmin)) * ih;
  const ticks = niceTicks(dmin, dmax, 5);
  const fmt = (v: number) => (unitPct ? pct(v, 0) : num(v, 2));
  const hp = hover ? series[hover.s]?.points[hover.i] : null;

  return (
    <div ref={ref} className="relative w-full">
      <svg width={size} height={h} role="img" aria-label={ariaLabel} className="block" onPointerLeave={() => setHover(null)}>
        {ticks.map((t) => (
          <g key={`g${t}`}>
            <line x1={m.l} x2={m.l + iw} y1={sy(t)} y2={sy(t)} stroke={CHART.grid} strokeWidth={1} />
            <line x1={sx(t)} x2={sx(t)} y1={m.t} y2={m.t + ih} stroke={CHART.grid} strokeWidth={1} />
            <text x={m.l - 6} y={sy(t)} dy="0.32em" textAnchor="end" fontSize={11} fill={CHART.ink3}>
              {fmt(t)}
            </text>
            <text x={sx(t)} y={m.t + ih + 15} textAnchor="middle" fontSize={11} fill={CHART.ink3}>
              {fmt(t)}
            </text>
          </g>
        ))}
        <text x={m.l + iw / 2} y={h - 4} textAnchor="middle" fontSize={11} fill={CHART.ink2}>
          {xLabel}
        </text>
        <text
          transform={`translate(14 ${m.t + ih / 2}) rotate(-90)`}
          textAnchor="middle"
          fontSize={11}
          fill={CHART.ink2}
        >
          {yLabel}
        </text>
        {diagonal ? (
          <line
            x1={sx(dmin)}
            y1={sy(dmin)}
            x2={sx(dmax)}
            y2={sy(dmax)}
            stroke={CHART.ink3}
            strokeWidth={1}
            strokeDasharray="4 4"
          >
            <title>Kusursuz kalibrasyon köşegeni</title>
          </line>
        ) : null}
        {series.map((s) => {
          const ok = s.points.filter((p) => isNum(p.x) && isNum(p.y)).sort((a, b) => a.x - b.x);
          const band = ok.filter((p) => isNum(p.lo) && isNum(p.hi));
          const bandPath =
            band.length >= 2
              ? `M${band.map((p) => `${sx(p.x)},${sy(p.hi as number)}`).join("L")}L${[...band]
                  .reverse()
                  .map((p) => `${sx(p.x)},${sy(p.lo as number)}`)
                  .join("L")}Z`
              : null;
          return (
            <g key={s.key}>
              {bandPath ? <path d={bandPath} fill={s.color} opacity={0.14} /> : null}
              {band.length === 1
                ? band.map((p, i) => (
                    <line key={i} x1={sx(p.x)} x2={sx(p.x)} y1={sy(p.lo as number)} y2={sy(p.hi as number)} stroke={s.color} strokeWidth={2} />
                  ))
                : null}
              <path
                d={ok.map((p, i) => `${i ? "L" : "M"}${sx(p.x)},${sy(p.y as number)}`).join("")}
                fill="none"
                stroke={s.color}
                strokeWidth={2}
                strokeLinejoin="round"
              />
            </g>
          );
        })}
        {series.map((s, si) =>
          s.points.map((p, i) =>
            isNum(p.x) && isNum(p.y) ? (
              <g key={`${s.key}-${i}`}>
                <circle cx={sx(p.x)} cy={sy(p.y)} r={4.5} fill={s.color} stroke={CHART.surface} strokeWidth={2} />
                <circle
                  cx={sx(p.x)}
                  cy={sy(p.y)}
                  r={12}
                  fill="transparent"
                  onPointerEnter={() => setHover({ s: si, i })}
                  onFocus={() => setHover({ s: si, i })}
                  onBlur={() => setHover(null)}
                  tabIndex={0}
                  aria-label={`${s.name}: tahmin ${fmt(p.x)}, gözlenen ${fmt(p.y)}${isNum(p.n) ? `, n=${p.n}` : ""}`}
                />
              </g>
            ) : null,
          ),
        )}
      </svg>
      {hover && hp && isNum(hp.y) ? (
        <Tooltip x={sx(hp.x)} y={sy(hp.y)} width={size}>
          <div className="mb-1 font-semibold text-ink">{series[hover.s].name}</div>
          <TipRow color={series[hover.s].color} label="Gözlenen" value={unitPct ? pct(hp.y) : num(hp.y, 3)} />
          <div className="mt-0.5 space-y-0.5 text-ink-2">
            <div>Tahmin ort.: {unitPct ? pct(hp.x) : num(hp.x, 3)}</div>
            {isNum(hp.lo) && isNum(hp.hi) ? (
              <div>
                %95 GA: {unitPct ? pct(hp.lo) : num(hp.lo, 3)} – {unitPct ? pct(hp.hi) : num(hp.hi, 3)}
              </div>
            ) : null}
            {isNum(hp.n) ? <div>n = {hp.n.toLocaleString("tr-TR")}</div> : null}
          </div>
        </Tooltip>
      ) : null}
    </div>
  );
}

// ---------------- Kategorik çubuk (araştırma grafikleri) ----------------

export function CategoryBarChart({
  categories,
  series,
  ariaLabel,
  formatV = (v) => pct(v),
}: {
  categories: string[];
  series: { key: string; name: string; color: string; values: { v: number | null; lo?: number | null; hi?: number | null }[] }[];
  ariaLabel: string;
  formatV?: (v: number) => string;
}) {
  const vals = series.flatMap((s) => s.values.flatMap((x) => [x.v, x.hi].filter(isNum) as number[]));
  if (!vals.length) return <div className="text-sm text-ink-3">Grafik için veri yok</div>;
  const max = Math.max(...vals, 1e-9);
  return (
    <div role="group" aria-label={ariaLabel} className="space-y-2">
      {series.length > 1 ? <Legend items={series.map((s) => ({ label: s.name, color: s.color }))} /> : null}
      {categories.map((c, ci) => (
        <div key={c} className="grid grid-cols-[minmax(4rem,8rem)_1fr] items-center gap-2">
          <span className="truncate text-xs text-ink-2" title={c}>
            {c}
          </span>
          <div className="space-y-1">
            {series.map((s) => {
              const x = s.values[ci];
              return (
                <MeterBar
                  key={s.key}
                  value={x?.v ?? null}
                  max={max}
                  color={s.color}
                  label={`${c} ${s.name}`}
                  valueText={isNum(x?.v) ? formatV(x!.v as number) : DASH}
                />
              );
            })}
          </div>
        </div>
      ))}
    </div>
  );
}

// ---------------- %100 yığılmış satırlar (ağırlıklar) ----------------

export function StackedShareRows({
  rows,
  keys,
  colors,
  labels,
}: {
  rows: { label: string; values: Record<string, number | null> }[];
  keys: string[];
  colors: Record<string, string>;
  labels: Record<string, string>;
}) {
  return (
    <div className="space-y-2">
      <Legend items={keys.map((k) => ({ label: labels[k] ?? k, color: colors[k] ?? "#94a3b8" }))} />
      {rows.map((r) => {
        const vals = keys.map((k) => (isNum(r.values[k]) ? Math.max(0, r.values[k] as number) : 0));
        const tot = vals.reduce((a, b) => a + b, 0);
        return (
          <div key={r.label} className="grid grid-cols-[4.5rem_1fr] items-center gap-2">
            <span className="tabular text-xs text-ink-2">{r.label}</span>
            {tot > 0 ? (
              <div
                className="flex h-5 w-full gap-[2px] overflow-hidden rounded"
                role="img"
                aria-label={`${r.label}: ${keys.map((k, i) => `${labels[k] ?? k} ${pct(vals[i] / tot)}`).join(", ")}`}
              >
                {keys.map((k, i) =>
                  vals[i] > 0 ? (
                    <div
                      key={k}
                      title={`${labels[k] ?? k}: ${pct(vals[i] / tot)}`}
                      className="flex items-center justify-center text-[0.65rem] font-semibold"
                      style={{ width: `${(vals[i] / tot) * 100}%`, background: colors[k] ?? "#94a3b8", color: "#0b0f14" }}
                    >
                      {vals[i] / tot >= 0.12 ? pct(vals[i] / tot, 0) : null}
                    </div>
                  ) : null,
                )}
              </div>
            ) : (
              <span className="text-xs text-ink-3">Ağırlık yok</span>
            )}
          </div>
        );
      })}
    </div>
  );
}

// ---------------- Form dizisi ----------------

export function FormString({ form }: { form: string | null | undefined }) {
  if (!form) return <span className="text-sm text-ink-3">—</span>;
  const map: Record<string, { cls: string; label: string }> = {
    G: { cls: "bg-ok/20 text-ok border-ok/50", label: "Galibiyet" },
    B: { cls: "bg-neutral/15 text-ink-2 border-neutral/40", label: "Beraberlik" },
    M: { cls: "bg-bad/15 text-bad border-bad/50", label: "Mağlubiyet" },
  };
  return (
    <ol className="flex flex-wrap gap-1" aria-label={`Form (eskiden yeniye): ${form}`}>
      {form.split("").map((c, i) => {
        const m = map[c.toUpperCase()] ?? { cls: "border-line text-ink-3", label: c };
        return (
          <li
            key={i}
            title={m.label}
            className={cx("flex h-6 w-6 items-center justify-center rounded border text-xs font-bold", m.cls)}
          >
            <span aria-hidden>{c}</span>
            <span className="sr-only">{m.label}</span>
          </li>
        );
      })}
    </ol>
  );
}
