/**
 * Emülatörde çalışır (Auth + Firestore + Storage):
 *   npm run test:integration
 * firebase-admin/auth yalnızca ESM bağımlılık içerdiğinden Jest yerine Node'un test koşucusu kullanılır.
 */
import assert from "node:assert/strict";
import { describe, it } from "node:test";
import { initializeApp } from "firebase-admin/app";
import { getAuth } from "firebase-admin/auth";
import { getFirestore } from "firebase-admin/firestore";
import { getStorage } from "firebase-admin/storage";
import { deleteAccountData } from "../src/account";
import { FirestoreServerStore } from "../src/stores";

const PROJECT = process.env.GCLOUD_PROJECT ?? "demo-bugun-ne-oldu";
initializeApp({ projectId: PROJECT, storageBucket: `${PROJECT}.appspot.com` });

async function seed(uid: string) {
  const db = getFirestore();
  await getAuth().createUser({ uid, email: `${uid}@example.com` });
  await db.doc(`users/${uid}`).set({ createdAt: 1 });
  await db.doc(`users/${uid}/entries/e1`).set({ title: "t", rev: 1, deleted: false });
  await db.doc(`users/${uid}/capsules/c1`).set({ rev: 1, deleted: false });
  await db.doc(`users/${uid}/private/entitlement`).set({ premium: true });
  await db.doc(`users/${uid}/private/usage`).set({ storageBytes: 3 });
  await db.doc(`purchaseTokens/hash-${uid}`).set({ uid });
  await getStorage().bucket().file(`users/${uid}/media/a.jpg`).save(Buffer.from("abc"), { contentType: "image/jpeg" });
}

describe("deleteAccount (emülatör)", () => {
  it("removes Firestore tree, tokens, Storage files and Auth user; keeps other users", async () => {
    await seed("alice");
    await seed("bob");
    await deleteAccountData("alice");

    const db = getFirestore();
    assert.equal((await db.doc("users/alice").get()).exists, false);
    assert.equal((await db.collection("users/alice/entries").get()).size, 0);
    assert.equal((await db.doc("users/alice/private/entitlement").get()).exists, false);
    assert.equal((await db.doc("purchaseTokens/hash-alice").get()).exists, false);
    const [files] = await getStorage().bucket().getFiles({ prefix: "users/alice/" });
    assert.equal(files.length, 0);
    await assert.rejects(getAuth().getUser("alice"), { code: "auth/user-not-found" });

    assert.equal((await db.doc("users/bob/entries/e1").get()).exists, true);
    assert.equal((await db.doc("purchaseTokens/hash-bob").get()).exists, true);
    const [bobFiles] = await getStorage().bucket().getFiles({ prefix: "users/bob/" });
    assert.equal(bobFiles.length, 1);
  });

  it("is idempotent (second call after partial failure succeeds)", async () => {
    await deleteAccountData("alice");
    await deleteAccountData("nobody");
  });
});

describe("FirestoreServerStore (emülatör)", () => {
  const store = () => new FirestoreServerStore(getFirestore());

  it("binds a token to one account only, concurrently", async () => {
    const results = await Promise.all([
      store().bindToken("tok-race", "u1", "premium", null, 1),
      store().bindToken("tok-race", "u2", "premium", null, 1),
    ]);
    assert.equal(results.filter(Boolean).length, 1);
  });

  it("AI quota is never exceeded under concurrent requests", async () => {
    const results = await Promise.all(Array.from({ length: 8 }, () => store().reserveAi("q", "2026-12", 5)));
    assert.equal(results.filter((r) => r !== null).length, 5);
    await store().refundAi("q", "2026-12");
    assert.equal(await store().reserveAi("q", "2026-12", 5), 0);
    assert.equal(await store().reserveAi("q", "2026-12", 5), null);
  });
});
