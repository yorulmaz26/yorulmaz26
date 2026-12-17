import type { FastifyInstance } from "fastify";
import { z } from "zod";
import type { AppContext } from "../app.js";
import { ApiError, parseOrThrow } from "../errors.js";

/**
 * Strict allowlist: event name -> exact set of allowed props and values.
 * Anything else (free text such as titles, options or notes) is rejected with 400.
 */
export const TELEMETRY_ALLOWLIST: Record<string, z.ZodType<Record<string, string>>> = {
  app_open: z.object({}).strict(),
  decision_saved: z.object({ type: z.enum(["QUICK_PICK", "YES_NO", "COMPARE", "PROS_CONS"]) }).strict(),
  template_used: z.object({ kind: z.enum(["QUICK_PICK", "COMPARE", "PROS_CONS"]) }).strict(),
  ai_requested: z.object({ task: z.enum(["options", "pros_cons", "criteria", "summary"]) }).strict(),
  sync_completed: z.object({ result: z.enum(["success", "conflict", "error"]) }).strict(),
  purchase_flow: z.object({ step: z.enum(["view", "start", "success", "pending", "cancel", "error"]) }).strict(),
};

const EventsBody = z
  .object({
    installId: z.uuid(),
    appVersion: z.number().int().min(1).max(1_000_000_000),
    events: z
      .array(
        z
          .object({
            name: z.string().regex(/^[a-z_]{1,40}$/),
            props: z.record(z.string(), z.string().max(40)).optional(),
          })
          .strict(),
      )
      .min(1)
      .max(50),
  })
  .strict();

const ErrorBody = z
  .object({
    installId: z.uuid(),
    appVersion: z.number().int().min(1).max(1_000_000_000),
    osApi: z.number().int().min(1).max(1000),
    errorType: z.string().regex(/^[A-Za-z0-9_.$]{1,100}$/),
    stackHash: z.string().regex(/^[a-f0-9]{1,64}$/),
    screen: z.string().regex(/^[A-Za-z0-9_]{1,64}$/),
  })
  .strict();

function utcDay(ms: number): string {
  return new Date(ms).toISOString().slice(0, 10);
}

export function registerTelemetryRoutes(app: FastifyInstance, ctx: AppContext) {
  const { deps } = ctx;

  app.post("/v1/telemetry/events", { bodyLimit: 64 * 1024 }, async (req, reply) => {
    const body = parseOrThrow(EventsBody, req.body);
    // installId is validated for shape only and then dropped; it is never stored.
    const counts = new Map<string, { name: string; propsKey: string; n: number }>();
    body.events.forEach((ev, i) => {
      const schema = TELEMETRY_ALLOWLIST[ev.name];
      if (!schema) throw new ApiError("bad_request", `invalid request: events.${i}.name`);
      const props = schema.safeParse(ev.props ?? {});
      if (!props.success) throw new ApiError("bad_request", `invalid request: events.${i}.props`);
      const propsKey = Object.keys(props.data)
        .sort()
        .map((k) => `${k}=${props.data[k]}`)
        .join("&");
      const key = `${ev.name}|${propsKey}`;
      const cur = counts.get(key);
      if (cur) cur.n += 1;
      else counts.set(key, { name: ev.name, propsKey, n: 1 });
    });
    const day = utcDay(deps.clock.now());
    for (const c of counts.values()) {
      await deps.db.query(
        `INSERT INTO telemetry_daily(day, app_version, name, props_key, count) VALUES ($1, $2, $3, $4, $5)
         ON CONFLICT (day, app_version, name, props_key) DO UPDATE SET count = telemetry_daily.count + EXCLUDED.count`,
        [day, body.appVersion, c.name, c.propsKey, c.n],
      );
    }
    return reply.status(202).send();
  });

  app.post("/v1/telemetry/errors", { bodyLimit: 8 * 1024 }, async (req, reply) => {
    const b = parseOrThrow(ErrorBody, req.body);
    await deps.db.query(
      `INSERT INTO error_daily(day, app_version, os_api, error_type, stack_hash, screen, count) VALUES ($1, $2, $3, $4, $5, $6, 1)
       ON CONFLICT (day, app_version, os_api, error_type, stack_hash, screen) DO UPDATE SET count = error_daily.count + 1`,
      [utcDay(deps.clock.now()), b.appVersion, b.osApi, b.errorType, b.stackHash, b.screen],
    );
    return reply.status(202).send();
  });
}
