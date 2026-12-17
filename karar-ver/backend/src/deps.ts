import type { Pool } from "pg";
import type { DestinationStream } from "pino";
import type { Config } from "./config.js";
import type { AiClient } from "./ai/types.js";
import type { PlayApi } from "./billing/types.js";

export interface Clock {
  now(): number;
}

export const systemClock: Clock = { now: () => Date.now() };

export interface GoogleIdentity {
  sub: string;
  emailVerified: boolean;
}

/** Verifies a Google Sign-In ID token (signature, iss, aud, exp). Throws on any failure. */
export interface GoogleIdVerifier {
  verify(idToken: string): Promise<GoogleIdentity>;
}

/** Verifies the Google-signed OIDC token that Pub/Sub push attaches. Throws on any failure. */
export interface PubSubVerifier {
  verify(bearerToken: string): Promise<void>;
}

export interface Deps {
  db: Pool;
  clock: Clock;
  config: Config;
  googleIdVerifier: GoogleIdVerifier;
  /** null when PLAY_SERVICE_ACCOUNT_JSON is not configured -> billing returns 503. */
  playApi: PlayApi | null;
  pubSubVerifier: PubSubVerifier;
  /** null when ANTHROPIC_API_KEY is not configured -> AI returns 503. */
  aiClient: AiClient | null;
  /** Optional log destination (tests capture logs through this). Defaults to stdout. */
  logStream?: DestinationStream;
}
