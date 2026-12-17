import Anthropic from "@anthropic-ai/sdk";
import { zodOutputFormat } from "@anthropic-ai/sdk/helpers/zod";
import { buildUserMessage, SYSTEM_PROMPT } from "./prompt.js";
import { AiUpstreamError, ModelOutputSchema, type AiAssistRequest, type AiClient, type AiModelResult } from "./types.js";

export interface AnthropicAiClientOptions {
  apiKey: string;
  model: string;
  timeoutMs?: number;
}

function retryAfterFrom(headers: Headers | undefined): number | undefined {
  const v = headers?.get("retry-after");
  if (!v) return undefined;
  const n = Number.parseInt(v, 10);
  return Number.isFinite(n) && n > 0 ? Math.min(n, 3600) : undefined;
}

/**
 * Real AI client. The API key is only read from server configuration; request and
 * response content is never logged here.
 */
export class AnthropicAiClient implements AiClient {
  private readonly client: Anthropic;

  constructor(private readonly opts: AnthropicAiClientOptions) {
    this.client = new Anthropic({ apiKey: opts.apiKey, timeout: opts.timeoutMs ?? 45_000, maxRetries: 1 });
  }

  async assist(req: AiAssistRequest): Promise<AiModelResult> {
    let response;
    try {
      response = await this.client.messages.parse({
        model: this.opts.model,
        max_tokens: 4000,
        system: SYSTEM_PROMPT,
        messages: [{ role: "user", content: buildUserMessage(req) }],
        output_config: { effort: "low", format: zodOutputFormat(ModelOutputSchema) },
      });
    } catch (err) {
      if (err instanceof Anthropic.RateLimitError) {
        throw new AiUpstreamError("rate_limited", retryAfterFrom(err.headers));
      }
      if (err instanceof Anthropic.APIConnectionError) {
        throw new AiUpstreamError("unavailable");
      }
      if (err instanceof Anthropic.APIError) {
        throw new AiUpstreamError("unavailable");
      }
      if (err instanceof Anthropic.AnthropicError) {
        // Structured-output parse/validation failure (the SDK throws for invalid JSON).
        throw new AiUpstreamError("invalid_output");
      }
      throw new AiUpstreamError("unavailable");
    }

    if (response.stop_reason === "refusal") {
      return { type: "refusal", model: response.model };
    }
    if (response.stop_reason === "max_tokens" || response.parsed_output == null) {
      throw new AiUpstreamError("invalid_output");
    }
    return { type: "ok", output: response.parsed_output, model: response.model };
  }
}
