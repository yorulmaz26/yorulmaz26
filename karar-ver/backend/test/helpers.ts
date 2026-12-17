import { randomBytes } from "node:crypto";
import type { FastifyInstance } from "fastify";
import pg from "pg";
import { inject } from "vitest";
import { buildApp } from "../src/app.js";
import type { AiAssistRequest, AiClient, AiModelResult } from "../src/ai/types.js";
import type { Session } from "../src/auth/sessions.js";
import { PlayApiError, type PlayApi, type PlaySubscription } from "../src/billing/types.js";
import { loadConfig, type Config } from "../src/config.js";
import type { Clock, Deps, GoogleIdentity, GoogleIdVerifier, PubSubVerifier } from "../src/deps.js";

export const TEST_SECRETS = {
  JWT_SECRET: "test-jwt-secret-0123456789abcdef0123456789",
  SUB_PEPPER: "test-pepper-0123456789abcdef0123456789abcd",
  METRICS_TOKEN: "metrics-token-0123456789",
};

export const KEY1 = randomBytes(32).toString("base64");
export const KEY2 = randomBytes(32).toString("base64");

export function testEnv(overrides: Record<string, string | undefined> = {}): NodeJS.ProcessEnv {
  return {
    NODE_ENV: "test",
    LOG_LEVEL: "info",
    DATABASE_URL: inject("databaseUrl"),
    ...TEST_SECRETS,
    DATA_KEYS: `k1:${KEY1},k2:${KEY2}`,
    DATA_KEY_ACTIVE: "k1",
    GOOGLE_WEB_CLIENT_ID: "web-client.apps.googleusercontent.com",
    PLAY_PACKAGE_NAME: "com.magiclumos.kararver",
    RTDN_AUDIENCE: "https://api.example.test/v1/billing/rtdn",
    RTDN_SERVICE_ACCOUNT_EMAIL: "rtdn-push@example-project.iam.gserviceaccount.com",
    AI_MODEL: "claude-opus-5-5",
    MIN_SUPPORTED_VERSION_CODE: "3",
    LATEST_VERSION_CODE: "5",
    POLICY_VERSION: "2026-12",
    ...overrides,
  };
}

export class FakeClock implements Clock {
  constructor(public t = Date.UTC(2026, 11, 17, 10, 0, 0)) {}
  now() {
    return this.t;
  }
  advance(ms: number) {
    this.t += ms;
  }
}

/** Accepts "google:<sub>" (verified) and "google-unverified:<sub>". */
export class FakeGoogleVerifier implements GoogleIdVerifier {
  async verify(idToken: string): Promise<GoogleIdentity> {
    const m = /^google(-unverified)?:(.+)$/.exec(idToken);
    if (!m) throw new Error("bad token");
    return { sub: m[2]!, emailVerified: !m[1] };
  }
}

export class FakePubSubVerifier implements PubSubVerifier {
  async verify(token: string) {
    if (token !== "good-oidc-token") throw new Error("bad");
  }
}

export class FakePlayApi implements PlayApi {
  subs = new Map<string, PlaySubscription>();
  acks: { productId: string; token: string }[] = [];
  gets: string[] = [];
  failAck = false;
  failGet = false;

  async getSubscriptionV2(token: string) {
    this.gets.push(token);
    if (this.failGet) throw new PlayApiError("boom", 500);
    return this.subs.get(token) ?? null;
  }
  async acknowledge(productId: string, token: string) {
    if (this.failAck) throw new PlayApiError("boom", 500);
    this.acks.push({ productId, token });
    const s = this.subs.get(token);
    if (s) s.acknowledgementState = "ACKNOWLEDGEMENT_STATE_ACKNOWLEDGED";
  }
}

export function playSub(
  state: string,
  opts: { expiry?: number; ack?: boolean; linked?: string; productId?: string; autoRenew?: boolean } = {},
): PlaySubscription {
  return {
    subscriptionState: state,
    acknowledgementState: opts.ack === false ? "ACKNOWLEDGEMENT_STATE_PENDING" : "ACKNOWLEDGEMENT_STATE_ACKNOWLEDGED",
    ...(opts.linked ? { linkedPurchaseToken: opts.linked } : {}),
    lineItems: [
      {
        productId: opts.productId ?? "karar_ver_premium",
        expiryTime: new Date(opts.expiry ?? Date.UTC(2027, 0, 17)).toISOString(),
        autoRenewingPlan: { autoRenewEnabled: opts.autoRenew ?? true },
        offerDetails: { basePlanId: "monthly" },
      },
    ],
  };
}

export class FakeAiClient implements AiClient {
  calls: AiAssistRequest[] = [];
  next: AiModelResult | Error = {
    type: "ok",
    model: "claude-opus-5-5",
    output: {
      riskCategory: "none",
      selfHarmIndicators: false,
      suggestions: [{ text: "Consider renting first", kind: "option", forOption: null, reason: "Lower commitment" }],
      uncertainty: "Budget unknown",
    },
  };
  async assist(req: AiAssistRequest): Promise<AiModelResult> {
    this.calls.push(req);
    if (this.next instanceof Error) throw this.next;
    return this.next;
  }
}

export interface TestApp {
  app: FastifyInstance;
  deps: Deps;
  config: Config;
  clock: FakeClock;
  play: FakePlayApi;
  ai: FakeAiClient;
  logs: string[];
  db: pg.Pool;
}

export async function makeApp(
  envOverrides: Record<string, string | undefined> = {},
  opts: { noPlay?: boolean; noAi?: boolean; db?: pg.Pool } = {},
): Promise<TestApp> {
  const config = loadConfig(testEnv(envOverrides));
  const db = opts.db ?? new pg.Pool({ connectionString: config.databaseUrl, max: 5 });
  const clock = new FakeClock();
  const play = new FakePlayApi();
  const ai = new FakeAiClient();
  const logs: string[] = [];
  const deps: Deps = {
    db,
    clock,
    config,
    googleIdVerifier: new FakeGoogleVerifier(),
    playApi: opts.noPlay ? null : play,
    pubSubVerifier: new FakePubSubVerifier(),
    aiClient: opts.noAi ? null : ai,
    logStream: { write: (msg: string) => void logs.push(msg) },
  };
  const app = await buildApp(deps, { collectDefaultMetrics: false });
  await app.ready();
  return { app, deps, config, clock, play, ai, logs, db };
}

export async function closeApp(t: TestApp) {
  await t.app.close();
  await t.db.end();
}

export const V = { "x-app-version": "3", "x-platform": "android" };

let subCounter = 0;
export function uniqueSub(prefix = "sub") {
  subCounter += 1;
  return `${prefix}-${process.pid}-${Date.now()}-${subCounter}-${randomBytes(4).toString("hex")}`;
}

export async function signIn(t: TestApp, sub = uniqueSub()): Promise<Session & { sub: string }> {
  const res = await t.app.inject({ method: "POST", url: "/v1/auth/google", headers: V, payload: { idToken: `google:${sub}` } });
  if (res.statusCode !== 200) throw new Error(`signIn failed ${res.statusCode} ${res.body}`);
  return { ...(res.json() as Session), sub };
}

export function auth(s: { accessToken: string }) {
  return { ...V, authorization: `Bearer ${s.accessToken}` };
}

export async function setConsents(t: TestApp, s: Session, c: { cloudSync?: boolean; ai?: boolean }) {
  const res = await t.app.inject({ method: "PUT", url: "/v1/me/consents", headers: auth(s), payload: { ...c, policyVersion: "2026-12" } });
  if (res.statusCode !== 200) throw new Error(`consents failed ${res.statusCode} ${res.body}`);
  return res.json();
}

/** Grants premium through the real verify flow with the fake Play API. */
export async function grantPremium(t: TestApp, s: Session, token = `tok-${uniqueSub()}`) {
  t.play.subs.set(token, playSub("SUBSCRIPTION_STATE_ACTIVE", { expiry: t.clock.now() + 30 * 86_400_000 }));
  const res = await t.app.inject({
    method: "POST",
    url: "/v1/billing/verify",
    headers: auth(s),
    payload: { productId: "karar_ver_premium", purchaseToken: token },
  });
  if (res.statusCode !== 200) throw new Error(`verify failed ${res.statusCode} ${res.body}`);
  return token;
}
