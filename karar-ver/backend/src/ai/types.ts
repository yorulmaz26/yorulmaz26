import { z } from "zod";

export const AI_TASKS = ["options", "pros_cons", "criteria", "summary"] as const;
export type AiTask = (typeof AI_TASKS)[number];
export const SUGGESTION_KINDS = ["option", "pro", "con", "criterion", "summary"] as const;
export type SuggestionKind = (typeof SUGGESTION_KINDS)[number];
export const RISK_CATEGORIES = ["medical", "legal", "financial", "safety"] as const;
export type RiskCategory = (typeof RISK_CATEGORIES)[number];

export const AiAssistRequestSchema = z.object({
  task: z.enum(AI_TASKS),
  locale: z.string().regex(/^[a-z]{2,3}([-_][A-Za-z]{2,4})?$/),
  input: z.object({
    title: z.string().trim().min(1).max(200),
    options: z.array(z.string().trim().min(1).max(200)).max(20).default([]),
    criteria: z.array(z.string().trim().min(1).max(200)).max(20).default([]),
    notes: z.string().max(2000).default(""),
  }),
});
export type AiAssistRequest = z.infer<typeof AiAssistRequestSchema>;

/**
 * Schema the model must answer with (structured outputs). Deliberately free of length
 * constraints so the JSON schema stays within what structured outputs supports; lengths
 * and counts are capped server-side after parsing.
 */
export const ModelOutputSchema = z.object({
  riskCategory: z.enum(["none", ...RISK_CATEGORIES]),
  selfHarmIndicators: z.boolean(),
  suggestions: z.array(
    z.object({
      text: z.string(),
      kind: z.enum(SUGGESTION_KINDS),
      forOption: z.string().nullable(),
      reason: z.string(),
    }),
  ),
  uncertainty: z.string(),
});
export type ModelOutput = z.infer<typeof ModelOutputSchema>;

export type AiModelResult =
  | { type: "ok"; output: ModelOutput; model: string }
  | { type: "refusal"; model: string };

export class AiUpstreamError extends Error {
  constructor(
    readonly kind: "rate_limited" | "unavailable" | "invalid_output",
    readonly retryAfterSeconds?: number,
  ) {
    super(`ai upstream: ${kind}`);
  }
}

export interface AiClient {
  assist(req: AiAssistRequest): Promise<AiModelResult>;
}
