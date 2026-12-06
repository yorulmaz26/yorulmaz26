"use client";

import { dateTime } from "@/lib/format";
import type { DataSourceInfo } from "@/lib/types";
import { EmptyState, SourceStatusBadge } from "./ui";

export function SourcesList({ sources }: { sources: DataSourceInfo[] }) {
  if (!sources.length) return <EmptyState title="Kaynak bilgisi yok" />;
  return (
    <ul className="grid gap-3 md:grid-cols-2">
      {sources.map((s) => (
        <li key={s.code} className="min-w-0 rounded-lg border border-line bg-surface-2 p-3">
          <div className="flex flex-wrap items-start justify-between gap-2">
            <div className="min-w-0">
              <div className="font-medium text-ink">{s.name}</div>
              {s.url ? (
                <a
                  href={s.url}
                  target="_blank"
                  rel="noopener noreferrer"
                  className="break-all text-xs text-accent underline-offset-2 hover:underline"
                >
                  {s.url}
                </a>
              ) : null}
            </div>
            <SourceStatusBadge status={s.status} />
          </div>
          {s.status_detail ? <p className="mt-2 break-words text-sm text-ink-2">{s.status_detail}</p> : null}
          <dl className="mt-2 space-y-1.5 text-xs">
            {s.attribution ? (
              <div>
                <dt className="text-ink-3">Atıf</dt>
                <dd className="break-words text-ink">{s.attribution}</dd>
              </div>
            ) : null}
            {s.license_note ? (
              <div>
                <dt className="text-ink-3">Lisans / kullanım koşulu</dt>
                <dd className="break-words text-ink-2">{s.license_note}</dd>
              </div>
            ) : null}
            {s.last_checked_at ? (
              <div>
                <dt className="text-ink-3">Son denetim</dt>
                <dd className="text-ink-2">{dateTime(s.last_checked_at)}</dd>
              </div>
            ) : null}
          </dl>
        </li>
      ))}
    </ul>
  );
}

