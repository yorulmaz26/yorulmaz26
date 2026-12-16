// Firestore/Storage güvenlik kuralı testleri (Emulator Suite).
// Çalıştırma: cd firebase/rules-tests && npm install && npm test
import { test, before, after, beforeEach } from 'node:test';
import { readFileSync } from 'node:fs';
import {
  initializeTestEnvironment,
  assertFails,
  assertSucceeds,
} from '@firebase/rules-unit-testing';
import { doc, getDoc, setDoc, deleteDoc } from 'firebase/firestore';
import { ref, uploadBytes } from 'firebase/storage';

let env;

before(async () => {
  env = await initializeTestEnvironment({
    projectId: 'demo-dolabimda',
    firestore: { rules: readFileSync('../firestore.rules', 'utf8') },
    storage: { rules: readFileSync('../storage.rules', 'utf8') },
  });
});
after(async () => env?.cleanup());
beforeEach(async () => {
  await env.clearFirestore();
});

const alice = () => env.authenticatedContext('alice', { email_verified: true }).firestore();
const bob = () => env.authenticatedContext('bob', { email_verified: true }).firestore();
const anon = () => env.unauthenticatedContext().firestore();

test('kullanıcı kendi hesap belgesini yazar/okur', async () => {
  await assertSucceeds(setDoc(doc(alice(), 'users/alice'), { locale: 'tr' }));
  await assertSucceeds(getDoc(doc(alice(), 'users/alice')));
});

test('izinsiz alan yazılamaz (en az veri)', async () => {
  await assertFails(setDoc(doc(alice(), 'users/alice'), { locale: 'tr', location: 'x' }));
});

test('başka kullanıcının hesap belgesi ve dolabı okunamaz/yazılamaz', async () => {
  await env.withSecurityRulesDisabled(async (ctx) => {
    await setDoc(doc(ctx.firestore(), 'users/alice'), { locale: 'tr' });
    await setDoc(doc(ctx.firestore(), 'users/alice/garments/g1'), { ownerId: 'alice' });
  });
  await assertFails(getDoc(doc(bob(), 'users/alice')));
  await assertFails(getDoc(doc(bob(), 'users/alice/garments/g1')));
  await assertFails(setDoc(doc(bob(), 'users/alice/garments/g2'), { ownerId: 'bob' }));
  await assertFails(deleteDoc(doc(bob(), 'users/alice')));
});

test('oturumsuz erişim kapalı', async () => {
  await assertFails(getDoc(doc(anon(), 'users/alice')));
  await assertFails(setDoc(doc(anon(), 'anything/x'), { a: 1 }));
});

test('sahip, ownerId başka olan kayıt yazamaz', async () => {
  await assertFails(setDoc(doc(alice(), 'users/alice/garments/g1'), { ownerId: 'bob' }));
  await assertSucceeds(setDoc(doc(alice(), 'users/alice/garments/g1'), { ownerId: 'alice' }));
});

test('doğrulanmamış e-posta dolap senkron yoluna yazamaz', async () => {
  const unverified = env.authenticatedContext('carol', { email_verified: false }).firestore();
  await assertFails(setDoc(doc(unverified, 'users/carol/garments/g1'), { ownerId: 'carol' }));
});

test('istemci gönderi/sayaç yazamaz (yalnız backend)', async () => {
  await assertFails(setDoc(doc(alice(), 'posts/p1'), { likeCount: 1000 }));
});

test('tanımsız yollar kapalı', async () => {
  await assertFails(setDoc(doc(alice(), 'admin/config'), { a: 1 }));
});

test('Storage: başkasının fotoğraf yoluna yükleme yapılamaz', async () => {
  const s = env.authenticatedContext('bob').storage();
  await assertFails(uploadBytes(ref(s, 'users/alice/photos/p.jpg'), new Uint8Array([1, 2, 3]), { contentType: 'image/jpeg' }));
});
