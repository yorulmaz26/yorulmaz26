import { keywordRiskCheck } from "./risk.js";
import { professionalQuestions, textsFor } from "./texts.js";
import type { AiAssistRequest, AiClient, AiTask, ModelOutput, RiskCategory, SuggestionKind } from "./types.js";

export interface AiSuggestion {
  text: string;
  kind: SuggestionKind;
  forOption: string | null;
  reason: string;
}

export interface AiAssistResponse {
  status: "ok" | "high_risk";
  riskCategory: RiskCategory | null;
  suggestions: AiSuggestion[];
  uncertainty: string;
  disclaimer: string;
  model: string;
}

export type AiOutcome = "ok" | "high_risk_precheck" | "high_risk_model" | "refusal";

const MAX_SUGGESTIONS = 8;
const MAX_TEXT = 300;
const MAX_REASON = 300;
const MAX_UNCERTAINTY = 500;
export const PRECHECK_MODEL_NAME = "server-safety-rules";

const KINDS_FOR_TASK: Record<AiTask, SuggestionKind[]> = {
  options: ["option"],
  pros_cons: ["pro", "con"],
  criteria: ["criterion"],
  summary: ["summary"],
};

function cap(s: string, n: number): string {
  // eslint-disable-next-line no-control-regex
  const clean = s.replace(/[\u0000-\u0008\u000B\u000C\u000E-\u001F\u007F]/g, "").trim();
  return clean.length > n ? `${clean.slice(0, n - 1).trimEnd()}…` : clean;
}

function highRisk(req: AiAssistRequest, category: RiskCategory | null, selfHarm: boolean, model: string): AiAssistResponse {
  const t = textsFor(req.locale);
  return {
    status: "high_risk",
    riskCategory: category,
    suggestions: professionalQuestions(req.locale, category ?? "general"),
    uncertainty: t.uncertainty,
    disclaimer: selfHarm ? `${t.emergency} ${t.highRiskDisclaimer}` : t.highRiskDisclaimer,
    model,
  };
}

/** Server-side pre-check. Returns a final response when the model must not be called. */
export function precheck(req: AiAssistRequest): AiAssistResponse | null {
  const { input } = req;
  const risk = keywordRiskCheck([input.title, ...input.options, ...input.criteria, input.notes]);
  if (!risk.category) return null;
  return highRisk(req, risk.category, risk.selfHarm, PRECHECK_MODEL_NAME);
}

/** Validates, filters and caps model output; never trusts the model's shape or lengths. */
export function shapeModelOutput(req: AiAssistRequest, out: ModelOutput, model: string): AiAssistResponse {
  const t = textsFor(req.locale);
  if (out.riskCategory !== "none" || out.selfHarmIndicators) {
    const category: RiskCategory = out.riskCategory === "none" ? "safety" : out.riskCategory;
    return highRisk(req, category, out.selfHarmIndicators, model);
  }
  const allowedKinds = KINDS_FOR_TASK[req.task];
  const optionSet = new Set(req.input.options);
  const suggestions: AiSuggestion[] = [];
  for (const s of out.suggestions) {
    if (suggestions.length >= MAX_SUGGESTIONS) break;
    if (!allowedKinds.includes(s.kind)) continue;
    const text = cap(s.text, MAX_TEXT);
    if (!text) continue;
    suggestions.push({
      text,
      kind: s.kind,
      forOption: s.forOption !== null && optionSet.has(s.forOption) ? s.forOption : null,
      reason: cap(s.reason, MAX_REASON),
    });
  }
  return {
    status: "ok",
    riskCategory: null,
    suggestions,
    uncertainty: cap(out.uncertainty, MAX_UNCERTAINTY) || t.uncertainty,
    disclaimer: t.disclaimer,
    model,
  };
}

export async function runAssist(
  client: AiClient,
  req: AiAssistRequest,
): Promise<{ response: AiAssistResponse; outcome: AiOutcome }> {
  const pre = precheck(req);
  if (pre) return { response: pre, outcome: "high_risk_precheck" };
  const result = await client.assist(req);
  if (result.type === "refusal") {
    return { response: highRisk(req, null, false, result.model), outcome: "refusal" };
  }
  const shaped = shapeModelOutput(req, result.output, result.model);
  return { response: shaped, outcome: shaped.status === "high_risk" ? "high_risk_model" : "ok" };
}
