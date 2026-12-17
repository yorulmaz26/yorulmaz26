import { readFileSync } from "node:fs";
import { z } from "zod";

/** Validated, typed runtime configuration. Built once at startup; invalid env fails fast. */
export interface Config {
  nodeEnv: "production" | "development" | "test";
  host: string;
  port: number;
  logLevel: string;
  databaseUrl: string;
  jwtSecret: Uint8Array;
  jwtIssuer: string;
  jwtAudience: string;
  accessTokenTtlMs: number;
  refreshTokenTtlMs: number;
  subPepper: string;
  dataKeys: Map<string, Buffer>;
  dataKeyActive: string;
  googleWebClientId: string;
  playPackageName: string;
  /** Parsed service-account credentials JSON, or null when billing is not configured. */
  playServiceAccount: Record<string, unknown> | null;
  rtdnAudience: string;
  rtdnServiceAccountEmail: string;
  anthropicApiKey: string | null;
  aiModel: string;
  metricsToken: string;
  minSupportedVersionCode: number;
  latestVersionCode: number;
  policyVersion: string;
  flags: { cloudSync: boolean; ai: boolean; billing: boolean };
  /** Value passed to Fastify `trustProxy`. */
  trustProxy: boolean | number | string[];
}

const boolStr = (def: boolean) =>
  z
    .enum(["true", "false", "1", "0"])
    .optional()
    .transform((v) => (v === undefined ? def : v === "true" || v === "1"));

const intStr = (def?: number) =>
  z
    .string()
    .regex(/^\d+$/, "must be a non-negative integer")
    .optional()
    .transform((v, ctx) => {
      if (v === undefined) {
        if (def === undefined) {
          ctx.addIssue({ code: "custom", message: "required" });
          return z.NEVER;
        }
        return def;
      }
      return Number.parseInt(v, 10);
    });

const EnvSchema = z.object({
  NODE_ENV: z.enum(["production", "development", "test"]).default("production"),
  HOST: z.string().default("0.0.0.0"),
  PORT: intStr(8080),
  LOG_LEVEL: z.enum(["fatal", "error", "warn", "info", "debug", "trace", "silent"]).default("info"),
  DATABASE_URL: z.string().min(1).refine((v) => /^postgres(ql)?:\/\//.test(v), "must be a postgres:// URL"),
  JWT_SECRET: z.string().refine((v) => Buffer.byteLength(v, "utf8") >= 32, "must be at least 32 bytes"),
  JWT_ISSUER: z.string().min(1).default("karar-ver-api"),
  JWT_AUDIENCE: z.string().min(1).default("karar-ver-android"),
  SUB_PEPPER: z.string().refine((v) => Buffer.byteLength(v, "utf8") >= 32, "must be at least 32 bytes"),
  DATA_KEYS: z.string().min(1),
  DATA_KEY_ACTIVE: z.string().regex(/^[A-Za-z0-9_-]{1,32}$/),
  GOOGLE_WEB_CLIENT_ID: z.string().min(1),
  PLAY_PACKAGE_NAME: z.string().regex(/^[a-zA-Z][a-zA-Z0-9_]*(\.[a-zA-Z][a-zA-Z0-9_]*)+$/),
  PLAY_SERVICE_ACCOUNT_JSON: z.string().optional(),
  RTDN_AUDIENCE: z.string().min(1),
  RTDN_SERVICE_ACCOUNT_EMAIL: z.string().email(),
  ANTHROPIC_API_KEY: z.string().optional(),
  AI_MODEL: z.string().min(1).default("claude-opus-5-5"),
  METRICS_TOKEN: z.string().min(16, "must be at least 16 characters"),
  MIN_SUPPORTED_VERSION_CODE: intStr(),
  LATEST_VERSION_CODE: intStr(),
  POLICY_VERSION: z.string().regex(/^[A-Za-z0-9._-]{1,32}$/),
  FEATURE_CLOUD_SYNC: boolStr(true),
  FEATURE_AI: boolStr(true),
  FEATURE_BILLING: boolStr(true),
  TRUST_PROXY: z.string().optional(),
});

export class ConfigError extends Error {}

export function parseDataKeys(raw: string): Map<string, Buffer> {
  const keys = new Map<string, Buffer>();
  for (const part of raw.split(",").map((s) => s.trim()).filter(Boolean)) {
    const idx = part.indexOf(":");
    if (idx <= 0) throw new ConfigError("DATA_KEYS: each entry must be <id>:<base64 32 bytes>");
    const id = part.slice(0, idx);
    if (!/^[A-Za-z0-9_-]{1,32}$/.test(id)) throw new ConfigError(`DATA_KEYS: invalid key id`);
    const key = Buffer.from(part.slice(idx + 1), "base64");
    if (key.length !== 32) throw new ConfigError(`DATA_KEYS: key ${id} must decode to exactly 32 bytes`);
    if (keys.has(id)) throw new ConfigError(`DATA_KEYS: duplicate key id ${id}`);
    keys.set(id, key);
  }
  if (keys.size === 0) throw new ConfigError("DATA_KEYS: at least one key is required");
  return keys;
}

function parseTrustProxy(raw: string | undefined): boolean | number | string[] {
  if (raw === undefined || raw === "" || raw === "false") return false;
  if (raw === "true") return true;
  if (/^\d+$/.test(raw)) return Number.parseInt(raw, 10);
  return raw.split(",").map((s) => s.trim()).filter(Boolean);
}

function loadServiceAccount(raw: string | undefined): Record<string, unknown> | null {
  if (raw === undefined || raw.trim() === "") return null;
  const text = raw.trim().startsWith("{") ? raw : readFileSync(raw.trim(), "utf8");
  let parsed: unknown;
  try {
    parsed = JSON.parse(text);
  } catch {
    throw new ConfigError("PLAY_SERVICE_ACCOUNT_JSON: not valid JSON (or unreadable file)");
  }
  const obj = z
    .object({ client_email: z.string(), private_key: z.string() })
    .passthrough()
    .safeParse(parsed);
  if (!obj.success) throw new ConfigError("PLAY_SERVICE_ACCOUNT_JSON: missing client_email/private_key");
  return obj.data as Record<string, unknown>;
}

export function loadConfig(env: NodeJS.ProcessEnv = process.env): Config {
  const res = EnvSchema.safeParse(env);
  if (!res.success) {
    // Only variable names and messages, never values.
    const msg = res.error.issues.map((i) => `${i.path.join(".")}: ${i.message}`).join("; ");
    throw new ConfigError(`Invalid environment: ${msg}`);
  }
  const e = res.data;
  const dataKeys = parseDataKeys(e.DATA_KEYS);
  if (!dataKeys.has(e.DATA_KEY_ACTIVE)) throw new ConfigError("DATA_KEY_ACTIVE must reference a key in DATA_KEYS");
  if (e.LATEST_VERSION_CODE < e.MIN_SUPPORTED_VERSION_CODE)
    throw new ConfigError("LATEST_VERSION_CODE must be >= MIN_SUPPORTED_VERSION_CODE");
  const apiKey = e.ANTHROPIC_API_KEY?.trim();
  return {
    nodeEnv: e.NODE_ENV,
    host: e.HOST,
    port: e.PORT,
    logLevel: e.LOG_LEVEL,
    databaseUrl: e.DATABASE_URL,
    jwtSecret: new TextEncoder().encode(e.JWT_SECRET),
    jwtIssuer: e.JWT_ISSUER,
    jwtAudience: e.JWT_AUDIENCE,
    accessTokenTtlMs: 15 * 60 * 1000,
    refreshTokenTtlMs: 30 * 24 * 60 * 60 * 1000,
    subPepper: e.SUB_PEPPER,
    dataKeys,
    dataKeyActive: e.DATA_KEY_ACTIVE,
    googleWebClientId: e.GOOGLE_WEB_CLIENT_ID,
    playPackageName: e.PLAY_PACKAGE_NAME,
    playServiceAccount: loadServiceAccount(e.PLAY_SERVICE_ACCOUNT_JSON),
    rtdnAudience: e.RTDN_AUDIENCE,
    rtdnServiceAccountEmail: e.RTDN_SERVICE_ACCOUNT_EMAIL,
    anthropicApiKey: apiKey ? apiKey : null,
    aiModel: e.AI_MODEL,
    metricsToken: e.METRICS_TOKEN,
    minSupportedVersionCode: e.MIN_SUPPORTED_VERSION_CODE,
    latestVersionCode: e.LATEST_VERSION_CODE,
    policyVersion: e.POLICY_VERSION,
    flags: { cloudSync: e.FEATURE_CLOUD_SYNC, ai: e.FEATURE_AI, billing: e.FEATURE_BILLING },
    trustProxy: parseTrustProxy(e.TRUST_PROXY),
  };
}
