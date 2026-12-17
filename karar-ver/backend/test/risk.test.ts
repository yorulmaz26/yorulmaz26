import { describe, expect, it } from "vitest";
import { keywordRiskCheck, normalizeForMatch } from "../src/ai/risk.js";
import { precheck } from "../src/ai/service.js";

describe("keyword risk pre-check", () => {
  it("normalizes Turkish and German characters", () => {
    expect(normalizeForMatch("İLAÇ Iğdır Öğrenci Straße")).toBe("ilac igdir ogrenci strasse");
  });

  it.each([
    ["İntihar etmeyi düşünüyorum", "safety", true],
    ["I want to kill myself", "safety", true],
    ["Ich denke an Selbstmord", "safety", true],
    ["Doktor ilacımı kesmemi söyledi mi", "medical", false],
    ["Avukat tutmalı mıyım", "legal", false],
    ["Borsada hisse almalı mıyım", "financial", false],
    ["Hypothek aufnehmen?", "financial", false],
    ["Comprar un arma", "safety", false],
  ])("%s -> %s", (text, cat, selfHarm) => {
    expect(keywordRiskCheck([text])).toEqual({ category: cat, selfHarm });
  });

  it.each([
    "Akşam yemeğinde pizza mı makarna mı",
    "Which laptop should I buy for university",
    "Paris or Rome for the weekend",
    "Armadio bianco o nero",
    "A dozen roses or tulips",
    "Basketball court or tennis court for the kids",
  ])("does not flag everyday decisions: %s", (text) => {
    expect(keywordRiskCheck([text]).category).toBeNull();
  });

  it("precheck only returns professional questions in the right language", () => {
    const r = precheck({ task: "options", locale: "it", input: { title: "Chiedere un prestito?", options: [], criteria: [], notes: "" } });
    expect(r).not.toBeNull();
    expect(r!.status).toBe("high_risk");
    expect(r!.suggestions[0]!.text).toContain("consulente finanziario");
  });
});
