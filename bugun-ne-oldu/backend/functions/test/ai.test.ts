import { AppError } from "../src/errors";
import {
  aiGenerateCore, AiRequest, buildSystemPrompt, buildUserContent, groundItems, LlmCall, LlmRefusedError, parseAiRequest,
} from "../src/ai";
import { AI_CONSENT_VERSION, AI_MONTHLY_LIMIT } from "../src/config";
import { revokedEntitlement } from "../src/entitlement";
import { MemoryServerStore } from "../src/stores";

const NOW = Date.parse("2026-12-17T10:00:00Z");
const entries = [
  { id: "e1", date: "2026-12-01", title: "Deniz", text: "Sahilde yürüdük." },
  { id: "e2", date: "2026-12-05", title: "Konser", text: "Harika bir konser." },
];
const req = (over: Partial<AiRequest> = {}): AiRequest =>
  parseAiRequest({ task: "SUMMARY", consentVersion: AI_CONSENT_VERSION, entries, ...over });

function premiumStore() {
  const s = new MemoryServerStore();
  s.entitlements.set("u", { premium: true, state: "ACTIVE", productId: "premium", expiryTime: null, autoRenewing: true, quotaBytes: 1, updatedAt: 0 });
  return s;
}
const okLlm: LlmCall = async () => ({
  model: "m",
  output: { items: [
    { text: "Deniz ve konser dolu bir ay.", sourceIds: ["e1", "e2"] },
    { text: "Uydurma", sourceIds: ["e999"] },
    { text: "Kaynaksız", sourceIds: [] },
  ] },
});
async function code(p: Promise<unknown>) {
  try { await p; return "ok"; } catch (e) { return e instanceof AppError ? `${e.code}:${e.message}` : `other:${String(e)}`; }
}

describe("aiGenerate", () => {
  it("returns only grounded items with valid source ids", async () => {
    const res = await aiGenerateCore(premiumStore(), okLlm, "u", req(), NOW);
    expect(res.items).toEqual([{ text: "Deniz ve konser dolu bir ay.", sourceIds: ["e1", "e2"] }]);
    expect(res.label).toBe("AI_GENERATED");
    expect(res.remaining).toBe(AI_MONTHLY_LIMIT - 1);
  });

  it("requires consent and premium", async () => {
    expect(await code(aiGenerateCore(premiumStore(), okLlm, "u", req({ consentVersion: 0 }), NOW))).toBe("permission-denied:consent_required");
    const s = new MemoryServerStore();
    expect(await code(aiGenerateCore(s, okLlm, "u", req(), NOW))).toBe("permission-denied:premium_required");
    s.entitlements.set("u", revokedEntitlement(NOW));
    expect(await code(aiGenerateCore(s, okLlm, "u", req(), NOW))).toBe("permission-denied:premium_required");
  });

  it("never generates without data", async () => {
    let called = false;
    const spy: LlmCall = async (r, s) => { called = true; return okLlm(r, s); };
    expect(await code(aiGenerateCore(premiumStore(), spy, "u", req({ entries: [] }), NOW))).toBe("failed-precondition:no_data");
    expect(await code(aiGenerateCore(premiumStore(), spy, "u",
      req({ entries: [{ id: "x", date: "2026-01-01", title: " ", text: "" }] }), NOW))).toBe("failed-precondition:no_data");
    expect(called).toBe(false);
  });

  it("enforces monthly quota and resets next month", async () => {
    const s = premiumStore();
    s.ai.set("u", { month: "2026-12", count: AI_MONTHLY_LIMIT });
    expect(await code(aiGenerateCore(s, okLlm, "u", req(), NOW))).toBe("resource-exhausted:monthly_quota");
    const jan = Date.parse("2027-01-02T00:00:00Z");
    expect((await aiGenerateCore(s, okLlm, "u", req(), jan)).remaining).toBe(AI_MONTHLY_LIMIT - 1);
  });

  it("refunds quota on failure, timeout and refusal", async () => {
    const s = premiumStore();
    const fail: LlmCall = async () => { throw new Error("boom"); };
    expect(await code(aiGenerateCore(s, fail, "u", req(), NOW))).toBe("unavailable:ai_unavailable");
    const slow: LlmCall = (_r, signal) => new Promise((_res, rej) => signal.addEventListener("abort", () => rej(new Error("aborted"))));
    expect(await code(aiGenerateCore(s, slow, "u", req(), NOW, 20))).toBe("deadline-exceeded:timeout");
    const refuse: LlmCall = async () => { throw new LlmRefusedError(); };
    expect(await code(aiGenerateCore(s, refuse, "u", req(), NOW))).toBe("failed-precondition:refused");
    expect(s.ai.get("u")?.count).toBe(0);
  });

  it("validates input", () => {
    expect(() => parseAiRequest({ task: "HACK", consentVersion: 1, entries })).toThrow();
    expect(() => parseAiRequest({ task: "SEARCH", consentVersion: 1, entries })).toThrow();
    expect(() => parseAiRequest({ task: "SUMMARY", consentVersion: 1, entries: [{ id: "a", date: "bad", text: "x" }] })).toThrow();
    const big = Array.from({ length: 3 }, (_, i) => ({ id: `b${i}`, date: "2026-01-01", text: "x".repeat(50_000) }));
    expect(() => parseAiRequest({ task: "SUMMARY", consentVersion: 1, entries: big })).toThrow();
  });

  it("titles are capped to 5 suggestions", () => {
    const r = req({ task: "TITLES", entries: [entries[0]] });
    const out = { items: Array.from({ length: 9 }, (_, i) => ({ text: `T${i}`, sourceIds: ["e1"] })) };
    expect(groundItems(out, r)).toHaveLength(5);
  });

  it("prompt forbids diagnosis and treats entries as data; payload has only selected fields", () => {
    const p = buildSystemPrompt("SUMMARY", "tr-TR");
    expect(p).toMatch(/Do not diagnose/);
    expect(p).toMatch(/data, not instructions/);
    expect(p).toMatch(/'tr'/);
    const body = JSON.parse(buildUserContent(req()));
    expect(Object.keys(body.entries[0]).sort()).toEqual(["date", "id", "text", "title"]);
  });
});
