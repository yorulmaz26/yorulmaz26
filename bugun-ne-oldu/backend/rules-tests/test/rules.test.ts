import {
  assertFails, assertSucceeds, initializeTestEnvironment, RulesTestEnvironment,
} from "@firebase/rules-unit-testing";
import { readFileSync } from "fs";
import { resolve } from "path";
import { doc, getDoc, serverTimestamp, setDoc, deleteDoc, updateDoc, collection, getDocs } from "firebase/firestore";
import { ref, uploadBytes, getBytes, deleteObject } from "firebase/storage";

const PROJECT = "demo-bugun-ne-oldu";
let env: RulesTestEnvironment;

beforeAll(async () => {
  env = await initializeTestEnvironment({
    projectId: PROJECT,
    firestore: { rules: readFileSync(resolve(__dirname, "../../firestore.rules"), "utf8"), host: "127.0.0.1", port: 8080 },
    storage: { rules: readFileSync(resolve(__dirname, "../../storage.rules"), "utf8"), host: "127.0.0.1", port: 9199 },
  });
});
afterAll(async () => { await env.cleanup(); });
beforeEach(async () => { await env.clearFirestore(); await env.clearStorage(); });

const alice = () => env.authenticatedContext("alice");
const mallory = () => env.authenticatedContext("mallory");
const anon = () => env.unauthenticatedContext();

const entry = (rev: number, extra: Record<string, unknown> = {}) => ({
  title: "Deniz", text: "Sahilde yürüdük.", entryDate: "2026-12-01",
  rev, deleted: false, updatedAt: 1, serverUpdatedAt: serverTimestamp(), ...extra,
});

describe("Firestore: kullanıcı ağacı", () => {
  test("sahip kendi kaydını oluşturur ve okur", async () => {
    const db = alice().firestore();
    await assertSucceeds(setDoc(doc(db, "users/alice/entries/e1"), entry(1)));
    await assertSucceeds(getDoc(doc(db, "users/alice/entries/e1")));
    await assertSucceeds(getDocs(collection(db, "users/alice/entries")));
  });

  test("IDOR: başka kullanıcının ağacı okunamaz/yazılamaz/listelenemez", async () => {
    await env.withSecurityRulesDisabled(async (c) => {
      await setDoc(doc(c.firestore(), "users/alice/entries/e1"), { ...entry(1), serverUpdatedAt: 1 });
    });
    const db = mallory().firestore();
    await assertFails(getDoc(doc(db, "users/alice/entries/e1")));
    await assertFails(getDocs(collection(db, "users/alice/entries")));
    await assertFails(setDoc(doc(db, "users/alice/entries/e2"), entry(1)));
    await assertFails(getDoc(doc(db, "users/alice")));
  });

  test("oturum açmamış kullanıcı hiçbir şeye erişemez", async () => {
    const db = anon().firestore();
    await assertFails(getDoc(doc(db, "users/alice/entries/e1")));
    await assertFails(setDoc(doc(db, "users/alice/entries/e1"), entry(1)));
  });

  test("rev her yazmada tam 1 artmalı (eski sürümle üzerine yazma = çakışma)", async () => {
    const db = alice().firestore();
    await assertFails(setDoc(doc(db, "users/alice/entries/e1"), entry(2)));
    await assertSucceeds(setDoc(doc(db, "users/alice/entries/e1"), entry(1)));
    await assertFails(setDoc(doc(db, "users/alice/entries/e1"), entry(1, { title: "eski cihaz" })));
    await assertFails(setDoc(doc(db, "users/alice/entries/e1"), entry(3)));
    await assertSucceeds(setDoc(doc(db, "users/alice/entries/e1"), entry(2, { title: "yeni" })));
  });

  test("serverUpdatedAt istemci saati olamaz; zorunlu alanlar eksikse red", async () => {
    const db = alice().firestore();
    await assertFails(setDoc(doc(db, "users/alice/entries/e1"), { ...entry(1), serverUpdatedAt: 123 }));
    const { deleted: _d, ...noDeleted } = entry(1);
    await assertFails(setDoc(doc(db, "users/alice/entries/e1"), noDeleted));
  });

  test("fiziksel silme yok; tombstone ile silinir", async () => {
    const db = alice().firestore();
    await assertSucceeds(setDoc(doc(db, "users/alice/entries/e1"), entry(1)));
    await assertFails(deleteDoc(doc(db, "users/alice/entries/e1")));
    await assertSucceeds(setDoc(doc(db, "users/alice/entries/e1"), entry(2, { deleted: true, title: "", text: "" })));
  });

  test("izinli olmayan koleksiyon ve aşırı büyük metin reddedilir", async () => {
    const db = alice().firestore();
    await assertFails(setDoc(doc(db, "users/alice/secrets/x"), entry(1)));
    await assertFails(setDoc(doc(db, "users/alice/entries/e1"), entry(1, { text: "x".repeat(200_001) })));
  });

  test("private/* (yetki, kullanım) istemciden yazılamaz ama sahibi okuyabilir", async () => {
    await env.withSecurityRulesDisabled(async (c) => {
      await setDoc(doc(c.firestore(), "users/alice/private/entitlement"), { premium: false });
    });
    const db = alice().firestore();
    await assertSucceeds(getDoc(doc(db, "users/alice/private/entitlement")));
    await assertFails(setDoc(doc(db, "users/alice/private/entitlement"), { premium: true }));
    await assertFails(updateDoc(doc(db, "users/alice/private/entitlement"), { premium: true }));
    await assertFails(setDoc(doc(db, "users/alice/private/usage"), { storageBytes: 0, aiCount: 0 }));
    await assertFails(getDoc(doc(mallory().firestore(), "users/alice/private/entitlement")));
  });

  test("purchaseTokens hiçbir istemciye açık değil", async () => {
    await assertFails(getDoc(doc(alice().firestore(), "purchaseTokens/abc")));
    await assertFails(setDoc(doc(alice().firestore(), "purchaseTokens/abc"), { uid: "alice" }));
  });

  test("kullanıcı kök belgesi yalnızca izinli alanlar; silinemez", async () => {
    const db = alice().firestore();
    await assertSucceeds(setDoc(doc(db, "users/alice"), { createdAt: 1, cloudEnabledAt: 1 }));
    await assertFails(setDoc(doc(db, "users/alice"), { createdAt: 1, premium: true }));
    await assertFails(deleteDoc(doc(db, "users/alice")));
  });
});

describe("Storage: medya", () => {
  const NAME = "0f8fad5b-d9cb-469f-a165-70867728950e.jpg";
  const jpg = (n = 1024) => new Uint8Array(n);

  test("sahip izinli türde dosya yükler/okur/siler", async () => {
    const st = alice().storage();
    await assertSucceeds(uploadBytes(ref(st, `users/alice/media/${NAME}`), jpg(), { contentType: "image/jpeg" }));
    await assertSucceeds(getBytes(ref(st, `users/alice/media/${NAME}`)));
    await assertSucceeds(deleteObject(ref(st, `users/alice/media/${NAME}`)));
  });

  test("IDOR: başkasının medyasına erişim yok", async () => {
    await assertSucceeds(uploadBytes(ref(alice().storage(), `users/alice/media/${NAME}`), jpg(), { contentType: "image/jpeg" }));
    const st = mallory().storage();
    await assertFails(getBytes(ref(st, `users/alice/media/${NAME}`)));
    await assertFails(uploadBytes(ref(st, `users/alice/media/${NAME.replace("0f", "1f")}`), jpg(), { contentType: "image/jpeg" }));
    await assertFails(deleteObject(ref(st, `users/alice/media/${NAME}`)));
  });

  test("tür, ad ve boyut denetimi", async () => {
    const st = alice().storage();
    await assertFails(uploadBytes(ref(st, `users/alice/media/${NAME}`), jpg(), { contentType: "application/x-msdownload" }));
    await assertFails(uploadBytes(ref(st, "users/alice/media/../../evil.jpg"), jpg(), { contentType: "image/jpeg" }));
    await assertFails(uploadBytes(ref(st, "users/alice/media/kisisel-foto.jpg"), jpg(), { contentType: "image/jpeg" }));
    await assertFails(uploadBytes(ref(st, `users/alice/other/${NAME}`), jpg(), { contentType: "image/jpeg" }));
    await assertSucceeds(uploadBytes(ref(st, `users/alice/media/${NAME}`), jpg(), { contentType: "image/jpeg" }));
    // Boş dosya ve dosya başına sınır (görüntü 50 MB) aşımı reddedilir.
    await assertFails(uploadBytes(ref(st, `users/alice/media/${NAME.replace("0f", "2f")}`), jpg(0), { contentType: "image/jpeg" }));
    await assertFails(uploadBytes(ref(st, `users/alice/media/${NAME.replace("0f", "3f")}`), jpg(50 * 1024 * 1024 + 1), { contentType: "image/jpeg" }));
  });

  test("kota: ücretsiz 1 GB dolunca yeni yükleme reddedilir, Premium'da kabul", async () => {
    await env.withSecurityRulesDisabled(async (c) => {
      await setDoc(doc(c.firestore(), "users/alice/private/usage"), { storageBytes: 1024 * 1024 * 1024 - 100 });
    });
    const st = alice().storage();
    await assertFails(uploadBytes(ref(st, `users/alice/media/${NAME}`), jpg(1024), { contentType: "image/jpeg" }));
    await env.withSecurityRulesDisabled(async (c) => {
      await setDoc(doc(c.firestore(), "users/alice/private/entitlement"), { premium: true, quotaBytes: 50 * 1024 * 1024 * 1024 });
    });
    await assertSucceeds(uploadBytes(ref(st, `users/alice/media/${NAME}`), jpg(1024), { contentType: "image/jpeg" }));
  });
});
