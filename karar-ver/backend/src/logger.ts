import pino, { type DestinationStream, type LoggerOptions } from "pino";

/**
 * Logger options. Request/response logging is done manually (method, route, status,
 * latency, request id only). Redaction is defence in depth for anything that slips through.
 */
export function loggerOptions(level: string): LoggerOptions {
  return {
    level,
    base: { service: "karar-ver-api" },
    timestamp: pino.stdTimeFunctions.isoTime,
    redact: {
      paths: [
        "req.headers.authorization",
        "req.headers.cookie",
        "headers.authorization",
        "authorization",
        "*.authorization",
        "*.idToken",
        "*.refreshToken",
        "*.accessToken",
        "*.purchaseToken",
        "*.token",
        "*.password",
        "*.apiKey",
        "body",
        "*.body",
        "payload",
        "*.payload",
        "input",
        "*.input",
      ],
      censor: "[redacted]",
    },
    serializers: {
      // Never serialize full error objects (they may embed URLs with tokens or user content).
      err: (e: unknown) =>
        e instanceof Error ? { type: e.constructor.name, code: (e as { code?: unknown }).code } : { type: typeof e },
    },
  };
}

export function createLogger(level: string, stream?: DestinationStream) {
  return stream ? pino(loggerOptions(level), stream) : pino(loggerOptions(level));
}
