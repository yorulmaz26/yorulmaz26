import pg from "pg";
import { afterAll, afterEach, beforeAll, beforeEach, inject } from "vitest";
import { makeApp, type TestApp } from "./helpers.js";

/** Fresh app per test (fresh in-memory rate-limit state), shared DB pool per file. */
export function useTestApp(
  envOverrides: Record<string, string | undefined> = {},
  opts: { noPlay?: boolean; noAi?: boolean } = {},
): { get t(): TestApp; get pool(): pg.Pool } {
  let pool: pg.Pool;
  let t: TestApp;
  beforeAll(() => {
    pool = new pg.Pool({ connectionString: inject("databaseUrl"), max: 5 });
  });
  afterAll(async () => {
    await pool.end();
  });
  beforeEach(async () => {
    t = await makeApp(envOverrides, { ...opts, db: pool });
  });
  afterEach(async () => {
    await t.app.close();
  });
  return {
    get t() {
      return t;
    },
    get pool() {
      return pool;
    },
  };
}
