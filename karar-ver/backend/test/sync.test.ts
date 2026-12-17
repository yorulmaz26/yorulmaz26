import { randomUUID } from "node:crypto";
import { describe, expect, it } from "vitest";
import { auth, setConsents, signIn, type TestApp } from "./helpers.js";
import { useTestApp } from "./setupApp.js";
import type { Session } from "../src/auth/sessions.js";

async function pushChanges(t: TestApp, s: Session, changes: unknown[]) {
  return t.app.inject({ method: "POST", url: "/v1/sync/push", headers: auth(s), payload: { changes } });
}

describe("sync", () => {
  const ctx = useTestApp();

  async function syncUser() {
    const s = await signIn(ctx.t);
    await setConsents(ctx.t, s, { cloudSync: true });
    return s;
  }

  it("requires cloudSync consent (403 consent_required)", async () => {
    const s = await signIn(ctx.t);
    const p = await pushChanges(ctx.t, s, []);
    expect(p.statusCode).toBe(403);
    expect(p.json().error.code).toBe("consent_required");
    const g = await ctx.t.app.inject({ method: "GET", url: "/v1/sync/changes", headers: auth(s) });
    expect(g.statusCode).toBe(403);
  });

  it("push/pull round-trip, encrypted at rest", async () => {
    const s = await syncUser();
    const id = randomUUID();
    const secret = "Gizli karar: İstanbul'a taşınmak mı?";
    const r = await pushChanges(ctx.t, s, [{ collection: "decisions", id, baseVersion: 0, deleted: false, payload: { title: secret, n: 1 } }]);
    expect(r.statusCode).toBe(200);
    expect(r.json()).toEqual({ results: [{ id, status: "applied", version: 1, updatedAt: ctx.t.clock.now() }] });

    const pull = await ctx.t.app.inject({ method: "GET", url: "/v1/sync/changes", headers: auth(s) });
    expect(pull.statusCode).toBe(200);
    const body = pull.json();
    expect(body.hasMore).toBe(false);
    expect(body.cursor).toEqual(expect.any(String));
    expect(body.changes).toEqual([
      { collection: "decisions", id, version: 1, deleted: false, updatedAt: ctx.t.clock.now(), payload: { title: secret, n: 1 } },
    ]);

    // Directly inspect the table: ciphertext must not contain the plaintext.
    const row = (await ctx.pool.query("SELECT key_id, iv, ciphertext, tag FROM sync_docs WHERE user_id = $1 AND id = $2", [s.user.id, id])).rows[0];
    expect(row.key_id).toBe("k1");
    expect(row.iv).toHaveLength(12);
    expect(row.tag).toHaveLength(16);
    const raw = Buffer.from(row.ciphertext).toString("latin1");
    expect(raw).not.toContain("Gizli");
    expect(raw).not.toContain("title");
    const dump = (await ctx.pool.query("SELECT sync_docs::text AS t FROM sync_docs WHERE user_id = $1", [s.user.id])).rows[0].t;
    expect(dump).not.toContain("Gizli");

    // Next pull from cursor is empty.
    const p2 = await ctx.t.app.inject({ method: "GET", url: `/v1/sync/changes?since=${body.cursor}`, headers: auth(s) });
    expect(p2.json()).toEqual({ changes: [], cursor: body.cursor, hasMore: false });
  });

  it("conflict returns server copy and does not overwrite", async () => {
    const s = await syncUser();
    const id = randomUUID();
    await pushChanges(ctx.t, s, [{ collection: "decisions", id, baseVersion: 0, deleted: false, payload: { v: "A" } }]);
    ctx.t.clock.advance(1000);
    const ok = await pushChanges(ctx.t, s, [{ collection: "decisions", id, baseVersion: 1, deleted: false, payload: { v: "B" } }]);
    expect(ok.json().results[0]).toMatchObject({ status: "applied", version: 2 });
    const updatedAt = ctx.t.clock.now();
    ctx.t.clock.advance(1000);
    // Another device still at version 1.
    const stale = await pushChanges(ctx.t, s, [{ collection: "decisions", id, baseVersion: 1, deleted: false, payload: { v: "C" } }]);
    expect(stale.json().results[0]).toEqual({
      id,
      status: "conflict",
      server: { collection: "decisions", id, version: 2, deleted: false, updatedAt, payload: { v: "B" } },
    });
    // New doc with baseVersion 0 when it already exists -> conflict too.
    const dup = await pushChanges(ctx.t, s, [{ collection: "decisions", id, baseVersion: 0, deleted: false, payload: { v: "D" } }]);
    expect(dup.json().results[0].status).toBe("conflict");
    const pull = (await ctx.t.app.inject({ method: "GET", url: "/v1/sync/changes", headers: auth(s) })).json();
    expect(pull.changes).toHaveLength(1);
    expect(pull.changes[0]).toMatchObject({ version: 2, payload: { v: "B" } });
  });

  it("baseVersion > 0 for a document the server does not have -> conflict with server: null", async () => {
    const s = await syncUser();
    const id = randomUUID();
    const r = await pushChanges(ctx.t, s, [{ collection: "templates", id, baseVersion: 3, deleted: false, payload: { a: 1 } }]);
    expect(r.json().results[0]).toEqual({ id, status: "conflict", server: null });
  });

  it("tombstones: deleted docs have payload null and are synced", async () => {
    const s = await syncUser();
    const id = randomUUID();
    await pushChanges(ctx.t, s, [{ collection: "templates", id, baseVersion: 0, deleted: false, payload: { name: "x" } }]);
    const del = await pushChanges(ctx.t, s, [{ collection: "templates", id, baseVersion: 1, deleted: true, payload: null }]);
    expect(del.json().results[0]).toMatchObject({ status: "applied", version: 2 });
    const row = (await ctx.pool.query("SELECT deleted, ciphertext FROM sync_docs WHERE user_id = $1 AND id = $2", [s.user.id, id])).rows[0];
    expect(row).toEqual({ deleted: true, ciphertext: null });
    const pull = (await ctx.t.app.inject({ method: "GET", url: "/v1/sync/changes", headers: auth(s) })).json();
    expect(pull.changes).toEqual([{ collection: "templates", id, version: 2, deleted: true, updatedAt: ctx.t.clock.now(), payload: null }]);
    // Non-deleted change without payload is rejected.
    const bad = await pushChanges(ctx.t, s, [{ collection: "templates", id: randomUUID(), baseVersion: 0, deleted: false, payload: null }]);
    expect(bad.statusCode).toBe(400);
  });

  it("cursor paging with limit and hasMore; updated docs move to the end", async () => {
    const s = await syncUser();
    const ids = Array.from({ length: 5 }, () => randomUUID());
    await pushChanges(
      ctx.t,
      s,
      ids.map((id, i) => ({ collection: "decisions", id, baseVersion: 0, deleted: false, payload: { i } })),
    );
    // Canonical server order (rows are locked/sequenced in a deterministic order within one push).
    const all = (await ctx.t.app.inject({ method: "GET", url: "/v1/sync/changes?limit=500", headers: auth(s) })).json();
    expect(all.changes.map((d: { id: string }) => d.id).sort()).toEqual([...ids].sort());
    ids.splice(0, ids.length, ...all.changes.map((d: { id: string }) => d.id));
    const p1 = (await ctx.t.app.inject({ method: "GET", url: "/v1/sync/changes?limit=2", headers: auth(s) })).json();
    expect(p1.changes.map((d: { id: string }) => d.id)).toEqual(ids.slice(0, 2));
    expect(p1.hasMore).toBe(true);
    const p2 = (await ctx.t.app.inject({ method: "GET", url: `/v1/sync/changes?limit=2&since=${p1.cursor}`, headers: auth(s) })).json();
    expect(p2.changes.map((d: { id: string }) => d.id)).toEqual(ids.slice(2, 4));
    expect(p2.hasMore).toBe(true);
    // Update the first doc between pages: it must reappear after the cursor.
    await pushChanges(ctx.t, s, [{ collection: "decisions", id: ids[0], baseVersion: 1, deleted: false, payload: { i: 99 } }]);
    const p3 = (await ctx.t.app.inject({ method: "GET", url: `/v1/sync/changes?limit=2&since=${p2.cursor}`, headers: auth(s) })).json();
    expect(p3.changes.map((d: { id: string }) => d.id)).toEqual([ids[4], ids[0]]);
    expect(p3.hasMore).toBe(false);
    // Bad inputs.
    expect((await ctx.t.app.inject({ method: "GET", url: "/v1/sync/changes?limit=501", headers: auth(s) })).statusCode).toBe(400);
    expect((await ctx.t.app.inject({ method: "GET", url: "/v1/sync/changes?since=!!", headers: auth(s) })).statusCode).toBe(400);
    expect((await ctx.t.app.inject({ method: "GET", url: "/v1/sync/changes?since=Zm9v", headers: auth(s) })).statusCode).toBe(400);
  });

  it("users never see each other's documents", async () => {
    const a = await syncUser();
    const b = await syncUser();
    const id = randomUUID();
    await pushChanges(ctx.t, a, [{ collection: "decisions", id, baseVersion: 0, deleted: false, payload: { owner: "a" } }]);
    const pb = (await ctx.t.app.inject({ method: "GET", url: "/v1/sync/changes", headers: auth(b) })).json();
    expect(pb.changes).toEqual([]);
    // Same id under user B is an independent document.
    const r = await pushChanges(ctx.t, b, [{ collection: "decisions", id, baseVersion: 0, deleted: false, payload: { owner: "b" } }]);
    expect(r.json().results[0].status).toBe("applied");
  });

  it("turning cloudSync consent off deletes all of the user's sync docs", async () => {
    const s = await syncUser();
    await pushChanges(ctx.t, s, [
      { collection: "decisions", id: randomUUID(), baseVersion: 0, deleted: false, payload: { a: 1 } },
      { collection: "templates", id: randomUUID(), baseVersion: 0, deleted: false, payload: { b: 2 } },
    ]);
    expect((await ctx.pool.query("SELECT count(*)::int AS n FROM sync_docs WHERE user_id = $1", [s.user.id])).rows[0].n).toBe(2);
    const c = await setConsents(ctx.t, s, { cloudSync: false });
    expect(c).toEqual({ cloudSync: false, ai: false, updatedAt: ctx.t.clock.now() });
    expect((await ctx.pool.query("SELECT count(*)::int AS n FROM sync_docs WHERE user_id = $1", [s.user.id])).rows[0].n).toBe(0);
    const hist = (await ctx.pool.query("SELECT field, value, policy_version FROM consent_events WHERE user_id = $1 ORDER BY id", [s.user.id])).rows;
    expect(hist).toEqual([
      { field: "cloudSync", value: true, policy_version: "2026-12" },
      { field: "cloudSync", value: false, policy_version: "2026-12" },
    ]);
  });

  it("enforces 256 KB per payload and 100 changes per push", async () => {
    const s = await syncUser();
    const big = { blob: "x".repeat(256 * 1024) };
    const id = randomUUID();
    const r = await pushChanges(ctx.t, s, [{ collection: "decisions", id, baseVersion: 0, deleted: false, payload: big }]);
    expect(r.statusCode).toBe(413);
    expect(r.json().error.code).toBe("payload_too_large");
    expect((await ctx.pool.query("SELECT count(*)::int AS n FROM sync_docs WHERE user_id = $1", [s.user.id])).rows[0].n).toBe(0);
    const okSize = { blob: "x".repeat(200 * 1024) };
    expect((await pushChanges(ctx.t, s, [{ collection: "decisions", id, baseVersion: 0, deleted: false, payload: okSize }])).statusCode).toBe(200);
    const many = Array.from({ length: 101 }, () => ({ collection: "decisions", id: randomUUID(), baseVersion: 0, deleted: false, payload: {} }));
    expect((await pushChanges(ctx.t, s, many)).statusCode).toBe(400);
    expect((await pushChanges(ctx.t, s, many.slice(0, 100))).statusCode).toBe(200);
  });

  it("rejects invalid collections and ids", async () => {
    const s = await syncUser();
    expect((await pushChanges(ctx.t, s, [{ collection: "secrets", id: randomUUID(), baseVersion: 0, deleted: false, payload: {} }])).statusCode).toBe(400);
    expect((await pushChanges(ctx.t, s, [{ collection: "decisions", id: "not-a-uuid", baseVersion: 0, deleted: false, payload: {} }])).statusCode).toBe(400);
  });

  it("decrypts documents written under a rotated (non-active) key", async () => {
    const s = await syncUser();
    const id = randomUUID();
    await pushChanges(ctx.t, s, [{ collection: "decisions", id, baseVersion: 0, deleted: false, payload: { k: "old" } }]);
    // Restart with k2 active: old docs (k1) still readable, new writes use k2.
    const { makeApp } = await import("./helpers.js");
    const t2 = await makeApp({ DATA_KEY_ACTIVE: "k2" }, { db: ctx.pool });
    try {
      const pull = (await t2.app.inject({ method: "GET", url: "/v1/sync/changes", headers: auth(s) })).json();
      expect(pull.changes[0].payload).toEqual({ k: "old" });
      const { reencryptAll } = await import("../src/db/reencrypt.js");
      const { DataCipher } = await import("../src/crypto/dataCipher.js");
      await reencryptAll(ctx.pool, new DataCipher(t2.config.dataKeys, "k2"));
      const row = (await ctx.pool.query("SELECT key_id FROM sync_docs WHERE user_id = $1 AND id = $2", [s.user.id, id])).rows[0];
      expect(row.key_id).toBe("k2");
      const pull2 = (await t2.app.inject({ method: "GET", url: "/v1/sync/changes", headers: auth(s) })).json();
      expect(pull2.changes[0].payload).toEqual({ k: "old" });
    } finally {
      await t2.app.close();
    }
  });

  it("AAD binds ciphertext to its row (swapping ciphertexts fails to decrypt)", async () => {
    const s = await syncUser();
    const a = randomUUID();
    const b = randomUUID();
    await pushChanges(ctx.t, s, [
      { collection: "decisions", id: a, baseVersion: 0, deleted: false, payload: { x: "a" } },
      { collection: "decisions", id: b, baseVersion: 0, deleted: false, payload: { x: "b" } },
    ]);
    await ctx.pool.query(
      `UPDATE sync_docs d SET iv = o.iv, ciphertext = o.ciphertext, tag = o.tag FROM sync_docs o
        WHERE d.user_id = $1 AND d.id = $2 AND o.user_id = $1 AND o.id = $3`,
      [s.user.id, a, b],
    );
    const pull = await ctx.t.app.inject({ method: "GET", url: "/v1/sync/changes", headers: auth(s) });
    expect(pull.statusCode).toBe(500);
    expect(pull.json().error.code).toBe("internal");
  });
});
