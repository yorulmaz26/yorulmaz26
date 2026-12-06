"use client";

import { useId, useRef, type KeyboardEvent, type ReactNode } from "react";
import { ApiError, errorMessage } from "@/lib/api";
import { isNum, pp } from "@/lib/format";

export function cx(...c: (string | false | null | undefined)[]): string {
  return c.filter(Boolean).join(" ");
}

// ---------------- Yerleşim ----------------

export function PageHeader({ title, subtitle, actions }: { title: string; subtitle?: ReactNode; actions?: ReactNode }) {
  return (
    <header className="mb-5 flex flex-wrap items-end justify-between gap-3">
      <div className="min-w-0">
        <h1 className="text-xl font-semibold tracking-tight text-ink sm:text-2xl">{title}</h1>
        {subtitle ? <div className="mt-1 text-sm text-ink-2">{subtitle}</div> : null}
      </div>
      {actions ? <div className="flex flex-wrap items-center gap-2">{actions}</div> : null}
    </header>
  );
}

export function Card({
  title,
  subtitle,
  actions,
  children,
  className,
  id,
  bodyClassName,
  testId,
}: {
  title?: ReactNode;
  subtitle?: ReactNode;
  actions?: ReactNode;
  children?: ReactNode;
  className?: string;
  id?: string;
  bodyClassName?: string;
  testId?: string;
}) {
  const hid = useId();
  return (
    <section
      id={id}
      data-testid={testId}
      aria-labelledby={title ? hid : undefined}
      className={cx("min-w-0 rounded-xl border border-line bg-surface", className)}
    >
      {title || actions ? (
        <div className="flex flex-wrap items-start justify-between gap-2 px-4 pt-4">
          <div className="min-w-0">
            {title ? (
              <h2 id={hid} className="text-[0.95rem] font-semibold text-ink">
                {title}
              </h2>
            ) : null}
            {subtitle ? <div className="mt-0.5 text-xs text-ink-3">{subtitle}</div> : null}
          </div>
          {actions ? <div className="flex flex-wrap items-center gap-2">{actions}</div> : null}
        </div>
      ) : null}
      <div className={cx("p-4", bodyClassName)}>{children}</div>
    </section>
  );
}

export function SubHeading({ children, className }: { children: ReactNode; className?: string }) {
  return <h3 className={cx("mb-2 text-sm font-semibold text-ink", className)}>{children}</h3>;
}

export function TableScroll({ children, label, className }: { children: ReactNode; label: string; className?: string }) {
  return (
    <div
      className={cx("table-scroll rounded-lg border border-line", className)}
      role="region"
      aria-label={label}
      tabIndex={0}
    >
      {children}
    </div>
  );
}

// ---------------- Rozetler ----------------

type Tone = "neutral" | "ok" | "warn" | "bad" | "info" | "accent" | "home" | "draw" | "away";

const TONE: Record<Tone, string> = {
  neutral: "border-line-strong bg-surface-2 text-ink-2",
  ok: "border-ok/40 bg-ok/10 text-ok",
  warn: "border-warn/40 bg-warn/10 text-warn",
  bad: "border-bad/40 bg-bad/10 text-bad",
  info: "border-accent/40 bg-accent/10 text-accent",
  accent: "border-model-b/50 bg-model-b/10 text-[#c4b9fa]",
  home: "border-home/50 bg-home/10 text-[#9cc6f7]",
  draw: "border-draw/50 bg-draw/10 text-[#e8c25e]",
  away: "border-away/50 bg-away/10 text-[#f29bb2]",
};

export function Badge({
  children,
  tone = "neutral",
  className,
  title,
}: {
  children: ReactNode;
  tone?: Tone;
  className?: string;
  title?: string;
}) {
  return (
    <span
      title={title}
      className={cx(
        "inline-flex max-w-full items-center gap-1 whitespace-nowrap rounded-full border px-2 py-0.5 text-[0.7rem] font-medium leading-4",
        TONE[tone],
        className,
      )}
    >
      {children}
    </span>
  );
}

/** ok | kismi | yok → simge + etiket (renk tek başına anlam taşımaz) */
export function AvailabilityBadge({ status }: { status: string | null | undefined }) {
  if (status === "ok")
    return (
      <Badge tone="ok">
        <span aria-hidden>✓</span> Var
      </Badge>
    );
  if (status === "kismi")
    return (
      <Badge tone="warn">
        <span aria-hidden>◐</span> Kısmi
      </Badge>
    );
  if (status === "yok")
    return (
      <Badge tone="bad">
        <span aria-hidden>✕</span> Yok
      </Badge>
    );
  return <Badge>{status ?? "—"}</Badge>;
}

/** `holdoutCorrected === false`: durum, holdout aşamasında çoklu test düzeltmesi yapılmamış eski ölçütle verildi;
 * bu durumda "Doğrulandı" yeşil rozetle değil, düzeltmesiz olduğu yazılarak gösterilir. */
export function PatternStatusBadge({
  status,
  label,
  holdoutCorrected,
}: {
  status: string;
  label?: string | null;
  holdoutCorrected?: boolean | null;
}) {
  const map: Record<string, { tone: Tone; icon: string; text: string }> = {
    dogrulandi: { tone: "ok", icon: "✓", text: "Doğrulandı" },
    dogrulanamadi: { tone: "bad", icon: "✕", text: "Doğrulanamadı" },
    yetersiz_ornek: { tone: "warn", icon: "n", text: "Yetersiz örnek" },
    anlamsiz: { tone: "neutral", icon: "–", text: "Anlamsız" },
  };
  if (status === "dogrulandi" && holdoutCorrected === false) {
    return (
      <Badge
        tone="warn"
        title="Holdout aşamasında çoklu test düzeltmesi yapılmadan verilmiş durum; düzeltmeyle (BH) bu örüntü doğrulanmış sayılmaz"
      >
        <span aria-hidden className="font-bold">
          !
        </span>
        Doğrulandı (düzeltmesiz holdout)
      </Badge>
    );
  }
  const m = map[status] ?? { tone: "neutral" as Tone, icon: "?", text: label ?? status };
  return (
    <Badge tone={m.tone}>
      <span aria-hidden className="font-bold">
        {m.icon}
      </span>
      {label ?? m.text}
    </Badge>
  );
}

export function SourceStatusBadge({ status }: { status: string }) {
  const s = status.toLowerCase();
  if (["active", "ok", "aktif", "etkin"].includes(s))
    return (
      <Badge tone="ok">
        <span aria-hidden>●</span> Etkin
      </Badge>
    );
  if (["suspended", "error", "failed", "blocked", "unavailable", "askida"].includes(s))
    return (
      <Badge tone="bad">
        <span aria-hidden>✕</span> {s === "suspended" ? "Askıda" : s === "blocked" ? "Engelli" : "Erişilemiyor"}
      </Badge>
    );
  if (["not_configured", "inactive", "disabled", "pending", "partial"].includes(s))
    return (
      <Badge tone="warn">
        <span aria-hidden>◐</span> {s === "not_configured" ? "Yapılandırılmadı" : s === "partial" ? "Kısmi" : "Pasif"}
      </Badge>
    );
  if (s === "unknown")
    return (
      <Badge tone="neutral" title="Bu kurulumda kaynağın durumu hiç denetlenmedi">
        <span aria-hidden>?</span> Denetlenmedi
      </Badge>
    );
  return (
    <Badge tone="neutral" title={`Kayıtlı durum: ${status}`}>
      <span aria-hidden>?</span> Bilinmiyor
    </Badge>
  );
}

export function LevelBadge({ kind, level }: { kind: "uncertainty" | "quality" | "agreement"; level: string | null | undefined }) {
  if (!level) return <Badge>—</Badge>;
  const l = level.toLowerCase();
  let tone: Tone = "neutral";
  if (kind === "uncertainty") tone = l === "düşük" ? "ok" : l === "orta" ? "warn" : l === "yüksek" ? "bad" : "neutral";
  if (kind === "quality") tone = l === "iyi" ? "ok" : l === "orta" ? "warn" : l === "zayıf" ? "bad" : "neutral";
  if (kind === "agreement") tone = l === "yüksek" ? "ok" : l === "orta" ? "warn" : l === "düşük" ? "bad" : "neutral";
  const icon = tone === "ok" ? "▲" : tone === "warn" ? "■" : tone === "bad" ? "▼" : "•";
  return (
    <Badge tone={tone}>
      <span aria-hidden className="text-[0.6rem]">
        {icon}
      </span>
      {level}
    </Badge>
  );
}

// ---------------- Fark değerleri ----------------

/** B−A farkı (puan): renk + ok + işaret; renk tek başına bilgi taşımaz. */
export function DiffValue({
  value,
  digits = 1,
  unit = " puan",
  className,
}: {
  value: number | null | undefined;
  digits?: number;
  unit?: string;
  className?: string;
}) {
  if (!isNum(value)) return <span className={cx("text-ink-3", className)}>—</span>;
  const pts = value * 100;
  const tiny = Math.abs(pts) < Math.pow(10, -digits) / 2;
  const cls = tiny ? "text-ink-2" : value > 0 ? "text-up" : "text-down";
  const arrow = tiny ? "≈" : value > 0 ? "▲" : "▼";
  return (
    <span className={cx("tabular inline-flex items-center gap-1 whitespace-nowrap font-medium", cls, className)}>
      <span aria-hidden className="text-[0.6rem]">
        {arrow}
      </span>
      {pp(value, digits)}
      {unit}
    </span>
  );
}

// ---------------- Durumlar ----------------

export function Skeleton({ className, label }: { className?: string; label?: string }) {
  return <div className={cx("skeleton", className)} aria-hidden={label ? undefined : true} aria-label={label} />;
}

export function LoadingBlock({ lines = 3, label = "Yükleniyor…" }: { lines?: number; label?: string }) {
  return (
    <div role="status" aria-live="polite" aria-busy="true" className="space-y-3">
      <span className="sr-only">{label}</span>
      {Array.from({ length: lines }).map((_, i) => (
        <Skeleton key={i} className={cx("h-4", i % 3 === 2 ? "w-2/3" : i % 3 === 1 ? "w-5/6" : "w-full")} />
      ))}
    </div>
  );
}

export function LoadingCards({ count = 3, height = "h-28" }: { count?: number; height?: string }) {
  return (
    <div role="status" aria-busy="true" className="grid gap-3">
      <span className="sr-only">Yükleniyor…</span>
      {Array.from({ length: count }).map((_, i) => (
        <Skeleton key={i} className={cx("w-full rounded-xl", height)} />
      ))}
    </div>
  );
}

export function ErrorState({
  error,
  title = "Veri yüklenemedi",
  onRetry,
  compact,
}: {
  error: unknown;
  title?: string;
  onRetry?: () => void;
  compact?: boolean;
}) {
  const msg = errorMessage(error);
  const status = error instanceof ApiError ? error.status : undefined;
  const notFound = error instanceof ApiError && error.kind === "notfound";
  return (
    <div
      role="alert"
      className={cx(
        "rounded-xl border px-4 py-3 text-sm",
        notFound ? "border-line-strong bg-surface-2 text-ink-2" : "border-bad/40 bg-bad/10 text-ink",
        compact ? "" : "my-2",
      )}
    >
      <div className="flex items-start gap-2">
        <span aria-hidden className={cx("mt-0.5", notFound ? "text-ink-3" : "text-bad")}>
          {notFound ? "ⓘ" : "⚠"}
        </span>
        <div className="min-w-0 flex-1">
          <p className="font-semibold">
            {notFound ? "Veri yok" : title}
            {status && !notFound ? <span className="ml-2 text-xs font-normal text-ink-3">HTTP {status}</span> : null}
          </p>
          <p className="mt-0.5 break-words text-ink-2">{msg}</p>
        </div>
        {onRetry ? (
          <button
            type="button"
            onClick={onRetry}
            className="shrink-0 rounded-md border border-line-strong px-2.5 py-1 text-xs text-ink hover:bg-surface-3"
          >
            Tekrar dene
          </button>
        ) : null}
      </div>
    </div>
  );
}

export function EmptyState({ title = "Veri yok", children }: { title?: string; children?: ReactNode }) {
  return (
    <div className="rounded-lg border border-dashed border-line-strong px-4 py-4 text-sm text-ink-2">
      <p className="font-medium text-ink">
        <span aria-hidden className="mr-1.5 text-ink-3">
          ⓘ
        </span>
        {title}
      </p>
      {children ? <div className="mt-1 text-ink-2">{children}</div> : null}
    </div>
  );
}

export function Disclaimer({ text }: { text?: string | null }) {
  return (
    <div
      role="note"
      className="flex items-start gap-2 rounded-lg border border-warn/40 bg-warn/10 px-3 py-2 text-[0.8rem] text-ink"
    >
      <span aria-hidden className="text-warn">
        ⚠
      </span>
      <div>
        <strong className="font-semibold">Olasılık tahminidir; kesin sonuç değildir. Bahis tavsiyesi değildir.</strong>
        {text ? <span className="ml-1 text-ink-2">{text}</span> : null}
      </div>
    </div>
  );
}

// ---------------- Seçiciler ----------------

export function Segmented<T extends string>({
  options,
  value,
  onChange,
  label,
  size = "md",
}: {
  options: { value: T; label: string; disabled?: boolean; title?: string }[];
  value: T;
  onChange: (v: T) => void;
  label: string;
  size?: "sm" | "md";
}) {
  const ref = useRef<HTMLDivElement>(null);
  const onKey = (e: KeyboardEvent<HTMLDivElement>) => {
    if (!["ArrowLeft", "ArrowRight"].includes(e.key)) return;
    e.preventDefault();
    const enabled = options.filter((o) => !o.disabled);
    const i = enabled.findIndex((o) => o.value === value);
    const n = enabled[(i + (e.key === "ArrowRight" ? 1 : enabled.length - 1)) % enabled.length];
    if (n) {
      onChange(n.value);
      requestAnimationFrame(() => {
        ref.current?.querySelector<HTMLButtonElement>(`[data-value="${CSS.escape(n.value)}"]`)?.focus();
      });
    }
  };
  return (
    <div
      ref={ref}
      role="radiogroup"
      aria-label={label}
      onKeyDown={onKey}
      className="inline-flex max-w-full flex-wrap rounded-lg border border-line bg-bg p-0.5"
    >
      {options.map((o) => {
        const active = o.value === value;
        return (
          <button
            key={o.value}
            type="button"
            role="radio"
            aria-checked={active}
            data-value={o.value}
            disabled={o.disabled}
            title={o.title}
            tabIndex={active ? 0 : -1}
            onClick={() => onChange(o.value)}
            className={cx(
              "rounded-md font-medium transition-colors",
              size === "sm" ? "px-2.5 py-1 text-xs" : "px-3 py-1.5 text-sm",
              active ? "bg-surface-3 text-ink shadow-sm ring-1 ring-line-strong" : "text-ink-2 hover:text-ink",
              o.disabled && "cursor-not-allowed opacity-40",
            )}
          >
            {o.label}
          </button>
        );
      })}
    </div>
  );
}

export interface TabDef {
  id: string;
  label: ReactNode;
}

export function Tabs({
  tabs,
  active,
  onChange,
  label,
  idPrefix,
}: {
  tabs: TabDef[];
  active: string;
  onChange: (id: string) => void;
  label: string;
  idPrefix: string;
}) {
  const ref = useRef<HTMLDivElement>(null);
  const onKey = (e: KeyboardEvent<HTMLDivElement>) => {
    const keys = ["ArrowLeft", "ArrowRight", "Home", "End"];
    if (!keys.includes(e.key)) return;
    e.preventDefault();
    const i = tabs.findIndex((t) => t.id === active);
    let n = i;
    if (e.key === "ArrowRight") n = (i + 1) % tabs.length;
    if (e.key === "ArrowLeft") n = (i - 1 + tabs.length) % tabs.length;
    if (e.key === "Home") n = 0;
    if (e.key === "End") n = tabs.length - 1;
    onChange(tabs[n].id);
    requestAnimationFrame(() => document.getElementById(`${idPrefix}-tab-${tabs[n].id}`)?.focus());
  };
  return (
    <div
      ref={ref}
      role="tablist"
      aria-label={label}
      onKeyDown={onKey}
      className="grid grid-cols-2 gap-1 rounded-xl border border-line bg-surface p-1"
    >
      {tabs.map((t) => {
        const sel = t.id === active;
        return (
          <button
            key={t.id}
            id={`${idPrefix}-tab-${t.id}`}
            type="button"
            role="tab"
            aria-selected={sel}
            aria-controls={`${idPrefix}-panel-${t.id}`}
            tabIndex={sel ? 0 : -1}
            onClick={() => onChange(t.id)}
            className={cx(
              "min-w-0 rounded-lg px-2 py-2 text-left text-[0.8rem] font-semibold leading-tight transition-colors sm:px-3 sm:text-sm",
              sel ? "bg-surface-3 text-ink ring-1 ring-line-strong" : "text-ink-2 hover:bg-surface-2 hover:text-ink",
            )}
          >
            {t.label}
          </button>
        );
      })}
    </div>
  );
}

export function TabPanel({ idPrefix, id, children }: { idPrefix: string; id: string; children: ReactNode }) {
  return (
    <div id={`${idPrefix}-panel-${id}`} role="tabpanel" aria-labelledby={`${idPrefix}-tab-${id}`} tabIndex={-1}>
      {children}
    </div>
  );
}

// ---------------- Küçük göstergeler ----------------

export function Stat({
  label,
  value,
  hint,
  className,
}: {
  label: ReactNode;
  value: ReactNode;
  hint?: ReactNode;
  className?: string;
}) {
  return (
    <div className={cx("min-w-0 rounded-lg border border-line bg-surface-2 px-3 py-2.5", className)}>
      <div className="text-xs text-ink-3">{label}</div>
      <div className="mt-0.5 text-lg font-semibold text-ink">{value}</div>
      {hint ? <div className="mt-0.5 text-xs text-ink-3">{hint}</div> : null}
    </div>
  );
}

export function KeyValues({ items, className }: { items: { k: ReactNode; v: ReactNode }[]; className?: string }) {
  return (
    <dl className={cx("grid grid-cols-[auto_1fr] gap-x-4 gap-y-1.5 text-sm", className)}>
      {items.map((it, i) => (
        <div key={i} className="contents">
          <dt className="text-ink-3">{it.k}</dt>
          <dd className="min-w-0 break-words text-ink">{it.v}</dd>
        </div>
      ))}
    </dl>
  );
}

export function Swatch({ color, shape = "rect" }: { color: string; shape?: "rect" | "line" | "dot" }) {
  if (shape === "line")
    return <span aria-hidden className="inline-block h-0.5 w-3.5 rounded" style={{ background: color }} />;
  if (shape === "dot") return <span aria-hidden className="inline-block h-2 w-2 rounded-full" style={{ background: color }} />;
  return <span aria-hidden className="inline-block h-2.5 w-2.5 rounded-sm" style={{ background: color }} />;
}

export function Legend({ items }: { items: { label: string; color: string; shape?: "rect" | "line" | "dot" }[] }) {
  return (
    <ul className="flex flex-wrap gap-x-4 gap-y-1 text-xs text-ink-2" aria-label="Gösterge">
      {items.map((it) => (
        <li key={it.label} className="inline-flex items-center gap-1.5">
          <Swatch color={it.color} shape={it.shape} />
          {it.label}
        </li>
      ))}
    </ul>
  );
}

/** Erişilebilir ilerleme çubuğu; `value` null ise belirsiz (yalnızca hareketli şerit). */
export function ProgressBar({ value, label, className }: { value: number | null; label: string; className?: string }) {
  const v = value == null ? null : Math.max(0, Math.min(100, Math.round(value)));
  return (
    <div
      role="progressbar"
      aria-label={label}
      aria-valuemin={0}
      aria-valuemax={100}
      aria-valuenow={v ?? undefined}
      aria-valuetext={v == null ? "Sürüyor" : `%${v}`}
      className={cx("h-1.5 w-full overflow-hidden rounded-full bg-surface-3", className)}
    >
      <div
        className={cx("h-full rounded-full bg-accent transition-[width] duration-200", v == null && "skeleton")}
        style={{ width: v == null ? "100%" : `${v}%` }}
      />
    </div>
  );
}

export function Note({ children }: { children: ReactNode }) {
  return <p className="text-xs leading-relaxed text-ink-3">{children}</p>;
}
