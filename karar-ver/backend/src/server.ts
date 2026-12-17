import { buildApp } from "./app.js";
import { AnthropicAiClient } from "./ai/anthropicClient.js";
import { GoogleIdTokenVerifier, GooglePubSubVerifier } from "./auth/googleVerifiers.js";
import { GooglePlayApi } from "./billing/googlePlayApi.js";
import { ConfigError, loadConfig } from "./config.js";
import { createPool } from "./db/pool.js";
import { systemClock } from "./deps.js";
import { runMaintenance } from "./maintenance.js";

async function main() {
  let config;
  try {
    config = loadConfig();
  } catch (err) {
    console.error(err instanceof ConfigError ? err.message : "invalid configuration");
    process.exit(1);
  }
  const db = createPool(config.databaseUrl);
  const app = await buildApp({
    db,
    clock: systemClock,
    config,
    googleIdVerifier: new GoogleIdTokenVerifier(config.googleWebClientId),
    playApi: config.playServiceAccount ? new GooglePlayApi(config.playServiceAccount, config.playPackageName) : null,
    pubSubVerifier: new GooglePubSubVerifier(config.rtdnAudience, config.rtdnServiceAccountEmail),
    aiClient: config.anthropicApiKey ? new AnthropicAiClient({ apiKey: config.anthropicApiKey, model: config.aiModel }) : null,
  });
  if (!config.playServiceAccount) app.log.warn("PLAY_SERVICE_ACCOUNT_JSON not set: billing endpoints return 503");
  if (!config.anthropicApiKey) app.log.warn("ANTHROPIC_API_KEY not set: AI endpoint returns 503");

  const maintenance = setInterval(() => {
    runMaintenance(db, Date.now())
      .then((r) => app.log.info({ ...r }, "maintenance done"))
      .catch(() => app.log.error("maintenance failed"));
  }, 60 * 60 * 1000);
  maintenance.unref();

  const shutdown = async (signal: string) => {
    app.log.info({ signal }, "shutting down");
    clearInterval(maintenance);
    try {
      await app.close();
      await db.end();
    } finally {
      process.exit(0);
    }
  };
  process.once("SIGTERM", () => void shutdown("SIGTERM"));
  process.once("SIGINT", () => void shutdown("SIGINT"));

  await app.listen({ host: config.host, port: config.port });
}

void main();
