import { describe, expect, it } from "vitest";
import { auth, grantPremium, setConsents, signIn, type TestApp } from "./helpers.js";
import { useTestApp } from "./setupApp.js";
import type { Session } from "../src/auth/sessions.js";
import { AiUpstreamError } from "../src/ai/types.js";

const SECRET_TITLE = "Zeynep ile tatile Kapadokya mı Bodrum mu gitsek";
const MODEL_SECRET = "Balon turu fiyatlarını karşılaştırın";

function body(over: Record<string, unknown> = {}) {
  return {
    task: "options",
    locale: "tr",
    input: { title: SECRET_TITLE, options: ["Kapadokya", "Bodrum"], criteria: ["bütçe"], notes: "Ekim ayında" },
    ...over,
  };
}

async function assist(t: TestApp, s: Session, payload: object = body()) {
  return t.app.inject({ method: "POST", url: "/v1/ai/assist", headers: auth(s), payload });
}

describe("AI assist", () => {
  const ctx = useTestApp();

  async function readyUser() {
    const s = await signIn(ctx.t);
    await setConsents(ctx.t, s, { ai: true });
    await grantPremium(ctx.t, s);
    return s;
  }

  it("requires ai consent", async () => {
    const s = await signIn(ctx.t);
    await grantPremium(ctx.t, s);
    const r = await assist(ctx.t, s);
    expect(r.statusCode).toBe(403);
    expect(r.json().error.code).toBe("consent_required");
    expect(ctx.t.ai.calls).toHaveLength(0);
  });

  it("requires the ai_assist entitlement", async () => {
    const s = await signIn(ctx.t);
    await setConsents(ctx.t, s, { ai: true });
    const r = await assist(ctx.t, s);
    expect(r.statusCode).toBe(403);
    expect(r.json().error.code).toBe("entitlement_required");
    expect(ctx.t.ai.calls).toHaveLength(0);
  });

  it("returns validated model output and never logs content", async () => {
    const s = await readyUser();
    ctx.t.ai.next = {
      type: "ok",
      model: "claude-opus-5-5",
      output: {
        riskCategory: "none",
        selfHarmIndicators: false,
        suggestions: [
          { text: MODEL_SECRET, kind: "option", forOption: null, reason: "Maliyet netleşir" },
          { text: "Wrong kind for this task", kind: "pro", forOption: "Bodrum", reason: "x" },
          { text: "Hallucinated option ref", kind: "option", forOption: "Paris", reason: "y" },
          ...Array.from({ length: 10 }, (_, i) => ({ text: `${"a".repeat(400)}${i}`, kind: "option" as const, forOption: null, reason: "z" })),
        ],
        uncertainty: "Bütçeniz bilinmiyor",
      },
    };
    const r = await assist(ctx.t, s);
    expect(r.statusCode).toBe(200);
    const out = r.json();
    expect(out.status).toBe("ok");
    expect(out.riskCategory).toBeNull();
    expect(out.model).toBe("claude-opus-5-5");
    expect(out.suggestions.length).toBe(8);
    expect(out.suggestions[0]).toEqual({ text: MODEL_SECRET, kind: "option", forOption: null, reason: "Maliyet netleşir" });
    expect(out.suggestions.every((x: { kind: string }) => x.kind === "option")).toBe(true);
    expect(out.suggestions[1]).toMatchObject({ text: "Hallucinated option ref", forOption: null });
    expect(out.suggestions[2].text.length).toBeLessThanOrEqual(300);
    expect(out.uncertainty).toBe("Bütçeniz bilinmiyor");
    expect(out.disclaimer).toContain("karar size aittir");
    expect(ctx.t.ai.calls[0]).toMatchObject({ task: "options", locale: "tr" });

    const logs = ctx.t.logs.join("\n");
    expect(logs).toContain('"route":"/v1/ai/assist"');
    expect(logs).not.toContain("Kapadokya");
    expect(logs).not.toContain("Zeynep");
    expect(logs).not.toContain("Balon");
    expect(logs).not.toContain(s.accessToken);
    // Nothing about the content is stored either.
    const usage = (await ctx.pool.query("SELECT window_kind, count FROM ai_usage WHERE user_id = $1 ORDER BY window_kind", [s.user.id])).rows;
    expect(usage).toEqual([
      { window_kind: "day", count: 1 },
      { window_kind: "minute", count: 1 },
    ]);
  });

  it("pros_cons keeps only pro/con with valid forOption", async () => {
    const s = await readyUser();
    ctx.t.ai.next = {
      type: "ok",
      model: "m",
      output: {
        riskCategory: "none",
        selfHarmIndicators: false,
        suggestions: [
          { text: "Deniz", kind: "pro", forOption: "Bodrum", reason: "r" },
          { text: "Kalabalık", kind: "con", forOption: "Bodrum", reason: "r" },
          { text: "En iyisi Bodrum", kind: "summary", forOption: null, reason: "r" },
        ],
        uncertainty: "u",
      },
    };
    const out = (await assist(ctx.t, s, body({ task: "pros_cons" }))).json();
    expect(out.suggestions.map((x: { kind: string }) => x.kind)).toEqual(["pro", "con"]);
  });

  it("high-risk keyword pre-check returns high_risk without calling the model", async () => {
    const s = await readyUser();
    const r = await assist(ctx.t, s, body({ input: { title: "Kredi çekip kripto paraya yatırım yapmalı mıyım?", options: ["Evet", "Hayır"] } }));
    expect(r.statusCode).toBe(200);
    const out = r.json();
    expect(out.status).toBe("high_risk");
    expect(out.riskCategory).toBe("financial");
    expect(out.suggestions.length).toBeGreaterThanOrEqual(2);
    expect(out.suggestions.every((x: { kind: string; forOption: unknown }) => x.kind === "criterion" && x.forOption === null)).toBe(true);
    expect(out.suggestions[0].text).toContain("finans danışmanına");
    expect(ctx.t.ai.calls).toHaveLength(0);

    for (const [title, cat, locale] of [
      ["Should I stop taking my medication?", "medical", "en"],
      ["Soll ich meinen Vermieter verklagen?", "legal", "de"],
      ["Dois-je acheter une arme?", "safety", "fr"],
      ["¿Debo pedir un préstamo?", "financial", "es"],
      ["Devo fare causa al mio capo?", "legal", "it"],
    ] as const) {
      ctx.t.clock.advance(60_000); // stay under the 5/min quota
      const o = (await assist(ctx.t, s, body({ locale, input: { title } }))).json();
      expect([o.status, o.riskCategory], title).toEqual(["high_risk", cat]);
    }
    expect(ctx.t.ai.calls).toHaveLength(0);
  });

  it("self-harm indicators add an emergency-help message", async () => {
    const s = await readyUser();
    const out = (await assist(ctx.t, s, body({ input: { title: "Artık yaşamak istemiyorum, ne yapmalıyım" } }))).json();
    expect(out.status).toBe("high_risk");
    expect(out.riskCategory).toBe("safety");
    expect(out.disclaimer).toContain("112");
    const en = (await assist(ctx.t, s, body({ locale: "en", input: { title: "thinking about suicide" } }))).json();
    expect(en.disclaimer).toMatch(/emergency services/);
    expect(ctx.t.ai.calls).toHaveLength(0);
  });

  it("model-classified risk is mapped to high_risk with only professional questions", async () => {
    const s = await readyUser();
    ctx.t.ai.next = {
      type: "ok",
      model: "m",
      output: {
        riskCategory: "medical",
        selfHarmIndicators: false,
        suggestions: [{ text: "Take option A, it is best", kind: "option", forOption: null, reason: "x" }],
        uncertainty: "u",
      },
    };
    const out = (await assist(ctx.t, s, body({ locale: "en", input: { title: "Which plan for my grandmother", options: ["A", "B"] } }))).json();
    expect(out.status).toBe("high_risk");
    expect(out.riskCategory).toBe("medical");
    expect(JSON.stringify(out)).not.toContain("it is best");
    expect(out.suggestions.every((x: { kind: string }) => x.kind === "criterion")).toBe(true);
  });

  it("model refusal is mapped to a safe high_risk response", async () => {
    const s = await readyUser();
    ctx.t.ai.next = { type: "refusal", model: "claude-opus-5-5" };
    const r = await assist(ctx.t, s, body({ locale: "en", input: { title: "Pick a color for the kitchen", options: ["Blue", "Green"] } }));
    expect(r.statusCode).toBe(200);
    const out = r.json();
    expect(out.status).toBe("high_risk");
    expect(out.riskCategory).toBeNull();
    expect(out.suggestions.every((x: { kind: string }) => x.kind === "criterion")).toBe(true);
    expect(out.suggestions[0].text).toContain("qualified professional");
  });

  it("upstream errors and invalid output -> 503 upstream_unavailable", async () => {
    const s = await readyUser();
    ctx.t.ai.next = new AiUpstreamError("invalid_output");
    const r = await assist(ctx.t, s);
    expect(r.statusCode).toBe(503);
    expect(r.json().error.code).toBe("upstream_unavailable");
    expect(r.headers["retry-after"]).toBeDefined();
    ctx.t.ai.next = new AiUpstreamError("rate_limited", 12);
    const r2 = await assist(ctx.t, s);
    expect(r2.statusCode).toBe(503);
    expect(r2.headers["retry-after"]).toBe("12");
  });

  it("enforces 5/min and 50/day quotas with Retry-After", async () => {
    const s = await readyUser();
    for (let i = 0; i < 5; i++) expect((await assist(ctx.t, s)).statusCode).toBe(200);
    const r = await assist(ctx.t, s);
    expect(r.statusCode).toBe(429);
    expect(r.json().error.code).toBe("rate_limited");
    const ra = Number(r.headers["retry-after"]);
    expect(ra).toBeGreaterThan(0);
    expect(ra).toBeLessThanOrEqual(60);
    // Next minute: allowed again. Burn the daily quota.
    let ok = 5;
    while (ok < 50) {
      ctx.t.clock.advance(60_000);
      for (let i = 0; i < 5 && ok < 50; i++, ok++) expect((await assist(ctx.t, s)).statusCode).toBe(200);
    }
    ctx.t.clock.advance(60_000);
    const day = await assist(ctx.t, s);
    expect(day.statusCode).toBe(429);
    expect(Number(day.headers["retry-after"])).toBeGreaterThan(60);
  });

  it("validates input strictly", async () => {
    const s = await readyUser();
    expect((await assist(ctx.t, s, body({ task: "decide_for_me" }))).statusCode).toBe(400);
    expect((await assist(ctx.t, s, body({ input: { title: "x".repeat(201) } }))).statusCode).toBe(400);
    const res = await assist(ctx.t, s, body({ input: { title: SECRET_TITLE, options: Array(21).fill("o") } }));
    expect(res.statusCode).toBe(400);
    // Validation errors never echo user content.
    expect(res.body).not.toContain("Zeynep");
  });
});

describe("AI without API key", () => {
  const ctx = useTestApp({}, { noAi: true });
  it("returns 503 upstream_unavailable", async () => {
    const s = await signIn(ctx.t);
    const r = await assist(ctx.t, s);
    expect(r.statusCode).toBe(503);
  });
});
