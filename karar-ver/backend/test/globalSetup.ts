import { execFileSync } from "node:child_process";
import { chmodSync, chownSync, mkdtempSync, readdirSync, rmSync } from "node:fs";
import { createServer } from "node:net";
import { tmpdir } from "node:os";
import { join } from "node:path";
import pg from "pg";
import type { TestProject } from "vitest/node";
import { runMigrations } from "../src/db/migrate.js";

declare module "vitest" {
  export interface ProvidedContext {
    databaseUrl: string;
  }
}

const PG_BIN = process.env.PG_BIN ?? "/usr/lib/postgresql/16/bin";

function freePort(): Promise<number> {
  return new Promise((resolve, reject) => {
    const srv = createServer();
    srv.unref();
    srv.on("error", reject);
    srv.listen(0, "127.0.0.1", () => {
      const addr = srv.address();
      srv.close(() => (typeof addr === "object" && addr ? resolve(addr.port) : reject(new Error("no port"))));
    });
  });
}

function chownRecursive(path: string, uid: number, gid: number) {
  chownSync(path, uid, gid);
  for (const entry of readdirSync(path, { withFileTypes: true })) {
    const p = join(path, entry.name);
    if (entry.isDirectory()) chownRecursive(p, uid, gid);
    else chownSync(p, uid, gid);
  }
}

export default async function setup(project: TestProject) {
  let url = process.env.TEST_DATABASE_URL;
  let teardown: () => Promise<void> = async () => undefined;

  if (!url) {
    const dir = mkdtempSync(join(tmpdir(), "karar-pg-"));
    const dataDir = join(dir, "data");
    const asRoot = process.getuid?.() === 0;
    // initdb/postgres refuse to run as root: run them as the "postgres" system user.
    let run = (cmd: string, args: string[]) => execFileSync(join(PG_BIN, cmd), args, { stdio: "pipe" });
    if (asRoot) {
      const uid = Number(execFileSync("id", ["-u", "postgres"]).toString().trim());
      const gid = Number(execFileSync("id", ["-g", "postgres"]).toString().trim());
      chmodSync(dir, 0o700);
      chownRecursive(dir, uid, gid);
      run = (cmd, args) => execFileSync("runuser", ["-u", "postgres", "--", join(PG_BIN, cmd), ...args], { stdio: "pipe" });
    }
    const port = await freePort();
    run("initdb", ["-D", dataDir, "-U", "postgres", "-A", "trust", "-E", "UTF8", "--no-locale"]);
    run("pg_ctl", [
      "-D",
      dataDir,
      "-l",
      join(dir, "postgres.log"),
      "-w",
      "-o",
      `-p ${port} -k ${dir} -c listen_addresses=127.0.0.1 -c fsync=off -c synchronous_commit=off -c full_page_writes=off`,
      "start",
    ]);
    const admin = new pg.Client({ host: "127.0.0.1", port, user: "postgres", database: "postgres" });
    await admin.connect();
    await admin.query("CREATE DATABASE karar_test");
    await admin.end();
    url = `postgres://postgres@127.0.0.1:${port}/karar_test`;
    teardown = async () => {
      try {
        run("pg_ctl", ["-D", dataDir, "-m", "immediate", "-w", "stop"]);
      } finally {
        rmSync(dir, { recursive: true, force: true });
      }
    };
  }

  const pool = new pg.Pool({ connectionString: url, max: 1 });
  try {
    await runMigrations(pool);
  } finally {
    await pool.end();
  }
  project.provide("databaseUrl", url);
  return teardown;
}
