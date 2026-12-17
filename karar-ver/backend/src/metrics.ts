import { collectDefaultMetrics, Counter, Histogram, Registry } from "prom-client";

/** Per-app metrics registry (not the global one) so several apps can coexist in tests. */
export function createMetrics(collectDefaults = true) {
  const registry = new Registry();
  if (collectDefaults) collectDefaultMetrics({ register: registry });
  return {
    registry,
    httpRequests: new Counter({
      name: "karar_http_requests_total",
      help: "HTTP requests by method, route template and status",
      labelNames: ["method", "route", "status"] as const,
      registers: [registry],
    }),
    httpDuration: new Histogram({
      name: "karar_http_request_duration_seconds",
      help: "HTTP request latency by route template",
      labelNames: ["method", "route"] as const,
      buckets: [0.01, 0.025, 0.05, 0.1, 0.25, 0.5, 1, 2.5, 5, 10, 30],
      registers: [registry],
    }),
    aiRequests: new Counter({
      name: "karar_ai_requests_total",
      help: "AI assist outcomes",
      labelNames: ["outcome"] as const,
      registers: [registry],
    }),
    billingEvents: new Counter({
      name: "karar_billing_events_total",
      help: "Billing verify/RTDN outcomes",
      labelNames: ["kind", "outcome"] as const,
      registers: [registry],
    }),
    securityEvents: new Counter({
      name: "karar_security_events_total",
      help: "Security-relevant events (token reuse, rejected tokens, conflicts)",
      labelNames: ["type"] as const,
      registers: [registry],
    }),
    syncChanges: new Counter({
      name: "karar_sync_changes_total",
      help: "Sync push results",
      labelNames: ["status"] as const,
      registers: [registry],
    }),
  };
}
export type Metrics = ReturnType<typeof createMetrics>;
