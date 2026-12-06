"use client";

import Link from "next/link";
import { usePathname } from "next/navigation";
import type { ReactNode } from "react";
import { dateShort, dateTime } from "@/lib/format";
import { progressPercent } from "@/lib/updates";
import { useData } from "./DataProvider";
import { ProgressBar, cx } from "./ui";
import { useUpdateState } from "./UpdateManager";

const NAV = [
  { href: "/", label: "Maçlar", icon: "ball" },
  { href: "/dogrulama/", label: "Doğrulama", icon: "check" },
  { href: "/oruntuler/", label: "Örüntüler", icon: "pattern" },
  { href: "/veri/", label: "Veri", icon: "db" },
  { href: "/ayarlar/", label: "Ayarlar", icon: "gear" },
] as const;

function Icon({ name, className }: { name: string; className?: string }) {
  const common = {
    className: cx("h-5 w-5", className),
    viewBox: "0 0 24 24",
    fill: "none",
    stroke: "currentColor",
    strokeWidth: 1.8,
    strokeLinecap: "round" as const,
    strokeLinejoin: "round" as const,
    "aria-hidden": true,
  };
  switch (name) {
    case "ball":
      return (
        <svg {...common}>
          <circle cx="12" cy="12" r="9" />
          <path d="M12 7.5l3.8 2.8-1.5 4.4H9.7l-1.5-4.4z" />
          <path d="M12 3v4.5M20.6 9.6l-4.8.7M17.4 19.5l-3.1-4.8M6.6 19.5l3.1-4.8M3.4 9.6l4.8.7" />
        </svg>
      );
    case "check":
      return (
        <svg {...common}>
          <path d="M4 19V5M4 19h16" />
          <path d="M7 15l4-4 3 3 5-6" />
        </svg>
      );
    case "pattern":
      return (
        <svg {...common}>
          <circle cx="6" cy="6" r="2" />
          <circle cx="18" cy="6" r="2" />
          <circle cx="12" cy="18" r="2" />
          <circle cx="12" cy="11" r="2" />
          <path d="M7.6 7.2l2.8 2.6M16.4 7.2l-2.8 2.6M12 13v3" />
        </svg>
      );
    case "db":
      return (
        <svg {...common}>
          <ellipse cx="12" cy="5.5" rx="7" ry="2.5" />
          <path d="M5 5.5v6c0 1.4 3.1 2.5 7 2.5s7-1.1 7-2.5v-6M5 11.5v6c0 1.4 3.1 2.5 7 2.5s7-1.1 7-2.5v-6" />
        </svg>
      );
    default:
      return (
        <svg {...common}>
          <circle cx="12" cy="12" r="3" />
          <path d="M19.4 15a1.7 1.7 0 00.3 1.8l.1.1a2 2 0 11-2.8 2.8l-.1-.1a1.7 1.7 0 00-1.8-.3 1.7 1.7 0 00-1 1.5V21a2 2 0 11-4 0v-.1a1.7 1.7 0 00-1.1-1.5 1.7 1.7 0 00-1.8.3l-.1.1a2 2 0 11-2.8-2.8l.1-.1a1.7 1.7 0 00.3-1.8 1.7 1.7 0 00-1.5-1H3a2 2 0 110-4h.1a1.7 1.7 0 001.5-1.1 1.7 1.7 0 00-.3-1.8l-.1-.1a2 2 0 112.8-2.8l.1.1a1.7 1.7 0 001.8.3H9a1.7 1.7 0 001-1.5V3a2 2 0 114 0v.1a1.7 1.7 0 001 1.5 1.7 1.7 0 001.8-.3l.1-.1a2 2 0 112.8 2.8l-.1.1a1.7 1.7 0 00-.3 1.8V9a1.7 1.7 0 001.5 1H21a2 2 0 110 4h-.1a1.7 1.7 0 00-1.5 1z" />
        </svg>
      );
  }
}

function isActive(pathname: string, href: string): boolean {
  const p = pathname.endsWith("/") ? pathname : `${pathname}/`;
  if (href === "/") return p === "/" || p.startsWith("/mac/");
  return p.startsWith(href);
}

const STRIP_PHASE: Record<string, string> = {
  checking: "Veri güncellemesi denetleniyor…",
  downloading: "Veriler indiriliyor…",
  verifying: "Veriler doğrulanıyor…",
  extracting: "Veri paketi açılıyor…",
  saving: "Veriler kaydediliyor…",
};

function StatusStrip() {
  const { status, src, meta, error, liveFallbackReason, refresh } = useData();
  const upd = useUpdateState();
  if (status === "error" && upd.busy) {
    // Hiç veri yok (ör. anlık görüntüsüz derlenmiş APK'nın ilk açılışı): indirme ilerlemesi gösterilir
    const pct = progressPercent(upd);
    return (
      <div
        role="status"
        aria-live="polite"
        data-testid="update-progress-strip"
        className="border-b border-line bg-surface px-4 py-2 text-sm text-ink"
      >
        <div className="mx-auto flex max-w-6xl flex-wrap items-center gap-x-3 gap-y-1.5">
          <span className="min-w-0 flex-1">
            {STRIP_PHASE[upd.phase] ?? "Veriler hazırlanıyor…"}
            {pct != null ? ` %${pct}` : ""}
          </span>
          <ProgressBar value={pct} label="Veri indirme ilerlemesi" className="max-w-xs basis-40" />
        </div>
      </div>
    );
  }
  if (status === "resolving") {
    return (
      <div className="border-b border-line bg-surface px-4 py-1.5 text-center text-xs text-ink-3" role="status" aria-live="polite">
        Veri kaynağı denetleniyor…
      </div>
    );
  }
  if (status === "error") {
    return (
      <div role="alert" className="border-b border-bad/40 bg-bad/10 px-4 py-2 text-sm text-ink">
        <div className="mx-auto flex max-w-6xl flex-wrap items-center gap-x-3 gap-y-1">
          <span aria-hidden className="text-bad">
            ⚠
          </span>
          <span className="min-w-0 flex-1 break-words">{error}</span>
          <span className="flex gap-2">
            <button
              type="button"
              onClick={refresh}
              className="rounded-md border border-line-strong px-2.5 py-1 text-xs hover:bg-surface-3"
            >
              Tekrar dene
            </button>
            <Link href="/ayarlar/" className="rounded-md border border-line-strong px-2.5 py-1 text-xs hover:bg-surface-3">
              Ayarlar
            </Link>
          </span>
        </div>
      </div>
    );
  }
  if (src?.mode === "snapshot") {
    const downloaded = src.snap?.origin === "downloaded";
    return (
      <div
        role="note"
        data-testid="snapshot-banner"
        className="border-b border-warn/50 bg-[#2a2008] px-4 py-2 text-sm text-[#fde7a6]"
      >
        <div className="mx-auto flex max-w-6xl flex-wrap items-center gap-x-3 gap-y-1">
          <strong className="font-semibold">
            <span aria-hidden className="mr-1.5 text-warn">
              ◷
            </span>
            {downloaded ? (
              <>Anlık görüntü verisi — {dateTime(meta?.generated_at)} tarihli (indirilen güncelleme)</>
            ) : (
              <>Anlık görüntü verisi — {dateTime(meta?.generated_at)} tarihli; güncel değildir</>
            )}
          </strong>
          {downloaded ? (
            <span className="text-xs text-[#e9d9a8]">Son oynanmış maç: {dateShort(meta?.data_cutoff)}</span>
          ) : null}
          {liveFallbackReason ? (
            <span className="text-xs text-[#e9d9a8]">Canlı sunucuya ulaşılamadığı için otomatik seçildi.</span>
          ) : null}
          <Link
            href={downloaded ? "/ayarlar/#guncellemeler" : "/ayarlar/"}
            className="ml-auto text-xs underline underline-offset-2 hover:text-white"
          >
            {downloaded ? "Güncellemeler" : "Veri modu"}
          </Link>
        </div>
      </div>
    );
  }
  return null;
}

export function AppShell({ children }: { children: ReactNode }) {
  const pathname = usePathname() || "/";
  return (
    <div className="flex min-h-dvh flex-col">
      <a
        href="#icerik"
        className="sr-only-focusable fixed left-2 top-2 z-50 rounded bg-surface-3 px-3 py-2 text-sm text-ink"
      >
        İçeriğe geç
      </a>
      <header className="sticky top-0 z-30 border-b border-line bg-bg/95 backdrop-blur supports-[backdrop-filter]:bg-bg/80">
        <div className="mx-auto flex h-14 max-w-6xl items-center gap-4 px-4">
          <Link href="/" className="flex min-w-0 items-center gap-2 font-semibold text-ink">
            <span
              aria-hidden
              className="flex h-7 w-7 shrink-0 items-center justify-center rounded-lg bg-gradient-to-br from-model-a to-model-b text-[0.7rem] font-bold text-bg"
            >
              A|B
            </span>
            <span className="truncate text-[0.95rem]">Çift Modelli Futbol Analiz</span>
          </Link>
          <nav aria-label="Ana menü" className="ml-auto hidden md:block">
            <ul className="flex items-center gap-1">
              {NAV.map((n) => {
                const active = isActive(pathname, n.href);
                return (
                  <li key={n.href}>
                    <Link
                      href={n.href}
                      aria-current={active ? "page" : undefined}
                      className={cx(
                        "rounded-lg px-3 py-2 text-sm font-medium transition-colors",
                        active ? "bg-surface-3 text-ink" : "text-ink-2 hover:bg-surface-2 hover:text-ink",
                      )}
                    >
                      {n.label}
                    </Link>
                  </li>
                );
              })}
            </ul>
          </nav>
        </div>
        <StatusStrip />
      </header>

      <main id="icerik" className="mx-auto w-full max-w-6xl flex-1 px-4 pb-28 pt-5 md:pb-12">
        {children}
      </main>

      <footer className="hidden border-t border-line px-4 py-4 text-center text-xs text-ink-3 md:block">
        Olasılık tahminidir; kesin sonuç değildir. Bahis tavsiyesi değildir. Veri kaynakları ve atıflar için Veri sayfasına bakın.
      </footer>

      <nav
        aria-label="Alt menü"
        className="pb-safe fixed inset-x-0 bottom-0 z-30 border-t border-line bg-surface/95 backdrop-blur md:hidden"
      >
        <ul className="grid grid-cols-5">
          {NAV.map((n) => {
            const active = isActive(pathname, n.href);
            return (
              <li key={n.href}>
                <Link
                  href={n.href}
                  aria-current={active ? "page" : undefined}
                  className={cx(
                    "flex flex-col items-center gap-0.5 px-1 pb-2 pt-2 text-[0.68rem] font-medium",
                    active ? "text-ink" : "text-ink-3 hover:text-ink-2",
                  )}
                >
                  <span
                    className={cx(
                      "flex h-7 w-12 items-center justify-center rounded-full transition-colors",
                      active ? "bg-surface-3 text-accent" : "",
                    )}
                  >
                    <Icon name={n.icon} />
                  </span>
                  {n.label}
                </Link>
              </li>
            );
          })}
        </ul>
      </nav>
    </div>
  );
}
