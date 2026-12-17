import { randomUUID } from "node:crypto";
import { describe, expect, it } from "vitest";
import { V } from "./helpers.js";
import { useTestApp } from "./setupApp.js";

describe("telemetry", () => {
  const ctx = useTestApp();
  const installId = randomUUID();

  it("aggregates allowlisted events into daily counts without storing installId", async () => {
    const appVersion = 900_000 + Math.floor(Math.random() * 99_999);
    const events = [
      { name: "app_open" },
      { name: "app_open", props: {} },
      { name: "decision_saved", props: { type: "COMPARE" } },
      { name: "decision_saved", props: { type: "COMPARE" } },
      { name: "decision_saved", props: { type: "YES_NO" } },
      { name: "ai_requested", props: { task: "criteria" } },
    ];
    const r = await ctx.t.app.inject({ method: "POST", url: "/v1/telemetry/events", headers: V, payload: { installId, appVersion, events } });
    expect(r.statusCode).toBe(202);
    await ctx.t.app.inject({ method: "POST", url: "/v1/telemetry/events", headers: V, payload: { installId, appVersion, events: [{ name: "app_open" }] } });
    const rows = (
      await ctx.pool.query("SELECT day::text AS day, name, props_key, count::int AS count FROM telemetry_daily WHERE app_version = $1 ORDER BY name, props_key", [appVersion])
    ).rows;
    expect(rows).toEqual([
      { day: "2026-12-17", name: "ai_requested", props_key: "task=criteria", count: 1 },
      { day: "2026-12-17", name: "app_open", props_key: "", count: 3 },
      { day: "2026-12-17", name: "decision_saved", props_key: "type=COMPARE", count: 2 },
      { day: "2026-12-17", name: "decision_saved", props_key: "type=YES_NO", count: 1 },
    ]);
    const dump = (await ctx.pool.query("SELECT string_agg(t::text, '') AS s FROM telemetry_daily t")).rows[0].s as string;
    expect(dump).not.toContain(installId);
  });

  it.each([
    ["unknown event", [{ name: "screen_view" }]],
    ["unknown prop", [{ name: "decision_saved", props: { type: "COMPARE", title: "Bodrum mu?" } }]],
    ["free-text prop value", [{ name: "decision_saved", props: { type: "Bodrum mu Kapadokya mı" } }]],
    ["props on app_open", [{ name: "app_open", props: { note: "x" } }]],
    ["extra field on event", [{ name: "app_open", title: "secret" }]],
    ["empty", []],
  ])("rejects %s with 400", async (_label, events) => {
    const r = await ctx.t.app.inject({ method: "POST", url: "/v1/telemetry/events", headers: V, payload: { installId, appVersion: 3, events } });
    expect(r.statusCode).toBe(400);
    expect(r.json().error.code).toBe("bad_request");
    expect(r.body).not.toContain("Bodrum");
  });

  it("rejects missing installId and unknown top-level fields", async () => {
    expect((await ctx.t.app.inject({ method: "POST", url: "/v1/telemetry/events", headers: V, payload: { appVersion: 3, events: [{ name: "app_open" }] } })).statusCode).toBe(400);
    expect(
      (await ctx.t.app.inject({ method: "POST", url: "/v1/telemetry/events", headers: V, payload: { installId, appVersion: 3, userId: "u", events: [{ name: "app_open" }] } })).statusCode,
    ).toBe(400);
  });

  it("aggregates error reports and rejects free text", async () => {
    const appVersion = 800_000 + Math.floor(Math.random() * 99_999);
    const good = { installId, appVersion, osApi: 34, errorType: "java.lang.IllegalStateException", stackHash: "a1b2c3d4", screen: "DecisionDetail" };
    expect((await ctx.t.app.inject({ method: "POST", url: "/v1/telemetry/errors", headers: V, payload: good })).statusCode).toBe(202);
    expect((await ctx.t.app.inject({ method: "POST", url: "/v1/telemetry/errors", headers: V, payload: good })).statusCode).toBe(202);
    const rows = (await ctx.pool.query("SELECT error_type, stack_hash, screen, count::int AS count FROM error_daily WHERE app_version = $1", [appVersion])).rows;
    expect(rows).toEqual([{ error_type: "java.lang.IllegalStateException", stack_hash: "a1b2c3d4", screen: "DecisionDetail", count: 2 }]);

    const bad = [
      { ...good, message: "NullPointer at user's decision 'Bodrum'" },
      { ...good, errorType: "Crash: user typed Bodrum" },
      { ...good, stackHash: "XYZ-not-hex" },
      { ...good, stackHash: "a".repeat(65) },
      { ...good, screen: "Detail screen with spaces" },
      { ...good, osApi: "34" },
    ];
    for (const b of bad) {
      const r = await ctx.t.app.inject({ method: "POST", url: "/v1/telemetry/errors", headers: V, payload: b });
      expect(r.statusCode).toBe(400);
    }
  });
});
