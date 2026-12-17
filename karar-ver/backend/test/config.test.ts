import { describe, expect, it } from "vitest";
import { ConfigError, loadConfig } from "../src/config.js";
import { testEnv, V } from "./helpers.js";
import { useTestApp } from "./setupApp.js";

describe("config validation", () => {
  it("accepts a valid environment", () => {
    const c = loadConfig(testEnv());
    expect(c.minSupportedVersionCode).toBe(3);
    expect(c.aiModel).toBe("claude-opus-5-5");
    expect(c.playServiceAccount).toBeNull();
    expect(c.anthropicApiKey).toBeNull();
    expect(c.flags).toEqual({ cloudSync: true, ai: true, billing: true });
  });

  it("fails fast on short JWT secret without echoing the value", () => {
    const secret = "short-secret-value";
    let msg = "";
    try {
      loadConfig(testEnv({ JWT_SECRET: secret }));
    } catch (e) {
      expect(e).toBeInstanceOf(ConfigError);
      msg = (e as Error).message;
    }
    expect(msg).toContain("JWT_SECRET");
    expect(msg).not.toContain(secret);
  });

  it("rejects bad DATA_KEYS and missing active key", () => {
    expect(() => loadConfig(testEnv({ DATA_KEYS: "k1:abcd" }))).toThrow(/32 bytes/);
    expect(() => loadConfig(testEnv({ DATA_KEY_ACTIVE: "k9" }))).toThrow(/DATA_KEY_ACTIVE/);
    expect(() => loadConfig(testEnv({ DATABASE_URL: undefined }))).toThrow(/DATABASE_URL/);
  });

  it("parses TRUST_PROXY and feature flags", () => {
    expect(loadConfig(testEnv({ TRUST_PROXY: "1" })).trustProxy).toBe(1);
    expect(loadConfig(testEnv({ TRUST_PROXY: "10.0.0.0/8,127.0.0.1" })).trustProxy).toEqual(["10.0.0.0/8", "127.0.0.1"]);
    expect(loadConfig(testEnv({ FEATURE_AI: "false" })).flags.ai).toBe(false);
  });
});

describe("GET /v1/config and version gate", () => {
  const ctx = useTestApp();

  it("returns config (flags reflect configured upstreams)", async () => {
    const res = await ctx.t.app.inject({ method: "GET", url: "/v1/config?versionCode=1", headers: { "x-app-version": "1" } });
    expect(res.statusCode).toBe(200);
    expect(res.json()).toEqual({
      minSupportedVersionCode: 3,
      latestVersionCode: 5,
      policyVersion: "2026-12",
      flags: { cloudSync: true, ai: true, billing: true },
    });
  });

  it("returns 426 upgrade_required for old versions on other routes", async () => {
    for (const url of ["/v1/me", "/v1/billing/products", "/v1/sync/changes"]) {
      const res = await ctx.t.app.inject({ method: "GET", url, headers: { "x-app-version": "2" } });
      expect(res.statusCode).toBe(426);
      expect(res.json()).toEqual({ error: { code: "upgrade_required", message: expect.any(String) } });
    }
    const post = await ctx.t.app.inject({ method: "POST", url: "/v1/auth/google", headers: { "x-app-version": "2" }, payload: { idToken: "google:x-something" } });
    expect(post.statusCode).toBe(426);
  });

  it("does not gate /healthz, /readyz and /v1/config", async () => {
    for (const url of ["/healthz", "/readyz", "/v1/config"]) {
      const res = await ctx.t.app.inject({ method: "GET", url, headers: { "x-app-version": "1" } });
      expect(res.statusCode).toBe(200);
    }
  });

  it("rejects a malformed X-App-Version", async () => {
    const res = await ctx.t.app.inject({ method: "GET", url: "/v1/billing/products", headers: { "x-app-version": "abc" } });
    expect(res.statusCode).toBe(400);
  });

  it("sets security headers, no CORS, no-store and request id", async () => {
    const res = await ctx.t.app.inject({ method: "GET", url: "/v1/billing/products", headers: { ...V, origin: "https://evil.example" } });
    expect(res.statusCode).toBe(200);
    expect(res.headers["x-content-type-options"]).toBe("nosniff");
    expect(res.headers["strict-transport-security"]).toContain("max-age=31536000");
    expect(res.headers["content-security-policy"]).toContain("default-src 'none'");
    expect(res.headers["access-control-allow-origin"]).toBeUndefined();
    expect(res.headers["cache-control"]).toBe("no-store");
    expect(res.headers["x-request-id"]).toMatch(/^[0-9a-f-]{36}$/);
  });

  it("returns error envelope for unknown routes", async () => {
    const res = await ctx.t.app.inject({ method: "GET", url: "/v1/nope", headers: V });
    expect(res.statusCode).toBe(404);
    expect(res.json()).toEqual({ error: { code: "not_found", message: "not found" } });
  });

  it("returns 413 payload_too_large above the 4 MB body limit", async () => {
    const big = JSON.stringify({ changes: [], pad: "x".repeat(4 * 1024 * 1024 + 10) });
    const res = await ctx.t.app.inject({
      method: "POST",
      url: "/v1/sync/push",
      headers: { ...V, "content-type": "application/json" },
      payload: big,
    });
    expect(res.statusCode).toBe(413);
    expect(res.json().error.code).toBe("payload_too_large");
  });

  it("protects /metrics with the bearer METRICS_TOKEN", async () => {
    expect((await ctx.t.app.inject({ method: "GET", url: "/metrics" })).statusCode).toBe(401);
    expect((await ctx.t.app.inject({ method: "GET", url: "/metrics", headers: { authorization: "Bearer wrong-token-xxxxxxxx" } })).statusCode).toBe(401);
    await ctx.t.app.inject({ method: "GET", url: "/healthz" });
    const ok = await ctx.t.app.inject({ method: "GET", url: "/metrics", headers: { authorization: `Bearer ${ctx.t.config.metricsToken}` } });
    expect(ok.statusCode).toBe(200);
    expect(ok.body).toContain("karar_http_requests_total");
    expect(ok.body).toContain('route="/healthz"');
  });
});

describe("flags without upstream credentials", () => {
  const ctx = useTestApp({}, { noAi: true, noPlay: true });
  it("reports ai/billing as unavailable", async () => {
    const res = await ctx.t.app.inject({ method: "GET", url: "/v1/config" });
    expect(res.json().flags).toEqual({ cloudSync: true, ai: false, billing: false });
  });
});
