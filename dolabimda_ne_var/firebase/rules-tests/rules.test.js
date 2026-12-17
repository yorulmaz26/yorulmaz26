// Firestore/Storage güvenlik kuralı testleri (Emulator Suite).
// Çalıştırma: cd firebase/rules-tests && npm install && npm test
import { test, before, after, beforeEach } from 'node:test';
import { readFileSync } from 'node:fs';
import {
  initializeTestEnvironment,
  assertFails,
  assertSucceeds,
} from '@firebase/rules-unit-testing';
import {
  doc, getDoc, setDoc, deleteDoc, updateDoc, serverTimestamp, Timestamp,
} from 'firebase/firestore';
import { ref, uploadBytes, getBytes } from 'firebase/storage';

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
// Geçerli senkron belgesi (docs/v2-cloud-model.md).
const syncDoc = (owner, id, revision = 1, extra = {}) => ({
  id, ownerId: owner, revision, opId: `op-${id}-${revision}`,
  updatedAt: serverTimestamp(), deletedAt: null, ...extra,
});
const carolV = () => env.authenticatedContext('carol', { email_verified: true }).firestore();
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
  await assertFails(setDoc(doc(bob(), 'users/alice/garments/g2'), syncDoc('bob', 'g2')));
  await assertFails(setDoc(doc(bob(), 'users/alice/garments/g3'), syncDoc('alice', 'g3')));
  await assertFails(deleteDoc(doc(bob(), 'users/alice')));
});

test('oturumsuz erişim kapalı', async () => {
  await assertFails(getDoc(doc(anon(), 'users/alice')));
  await assertFails(setDoc(doc(anon(), 'anything/x'), { a: 1 }));
});

test('sahip, ownerId başka olan kayıt yazamaz', async () => {
  await assertFails(setDoc(doc(alice(), 'users/alice/garments/g1'), syncDoc('bob', 'g1')));
  await assertSucceeds(setDoc(doc(alice(), 'users/alice/garments/g1'), syncDoc('alice', 'g1')));
});

test('doğrulanmamış e-posta dolap senkron yoluna yazamaz', async () => {
  const unverified = env.authenticatedContext('carol', { email_verified: false }).firestore();
  await assertFails(setDoc(doc(unverified, 'users/carol/garments/g1'), syncDoc('carol', 'g1')));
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

// ---------- V2: senkron ----------

test('senkron: revizyon kesin artmalı, eski yazım reddedilir', async () => {
  const p = 'users/alice/garments/g1';
  await assertSucceeds(setDoc(doc(alice(), p), syncDoc('alice', 'g1', 1)));
  await assertSucceeds(setDoc(doc(alice(), p), syncDoc('alice', 'g1', 2)));
  await assertFails(setDoc(doc(alice(), p), syncDoc('alice', 'g1', 2)));
  await assertFails(setDoc(doc(alice(), p), syncDoc('alice', 'g1', 1)));
});

test('senkron: belge kimliği ve opId zorunlu, istemci silemez', async () => {
  await assertFails(setDoc(doc(alice(), 'users/alice/garments/g1'), syncDoc('alice', 'other')));
  const { opId, ...noOp } = syncDoc('alice', 'g1');
  await assertFails(setDoc(doc(alice(), 'users/alice/garments/g1'), noOp));
  await assertSucceeds(setDoc(doc(alice(), 'users/alice/garments/g1'), syncDoc('alice', 'g1')));
  await assertFails(deleteDoc(doc(alice(), 'users/alice/garments/g1')));
});

test('senkron: tombstone edilmiş kayıt diriltilemez', async () => {
  const p = 'users/alice/outfits/o1';
  await assertSucceeds(setDoc(doc(alice(), p), syncDoc('alice', 'o1', 1)));
  await assertSucceeds(setDoc(doc(alice(), p), syncDoc('alice', 'o1', 2, { deletedAt: Timestamp.now() })));
  await assertFails(setDoc(doc(alice(), p), syncDoc('alice', 'o1', 3, { deletedAt: null })));
});

test('senkron: tanımsız koleksiyon kapalı', async () => {
  await assertFails(setDoc(doc(alice(), 'users/alice/secrets/x'), syncDoc('alice', 'x')));
});

test('hak/kota/deneme işi istemciden yazılamaz, sahibi okuyabilir', async () => {
  await assertFails(setDoc(doc(alice(), 'users/alice/entitlements/premium'), { active: true }));
  await assertFails(setDoc(doc(alice(), 'users/alice/usage/2026-12'), { chat: 0 }));
  await assertFails(setDoc(doc(alice(), 'users/alice/tryOnJobs/j1'), { status: 'done' }));
  await env.withSecurityRulesDisabled(async (ctx) => {
    await setDoc(doc(ctx.firestore(), 'users/alice/entitlements/premium'), { active: true });
  });
  await assertSucceeds(getDoc(doc(alice(), 'users/alice/entitlements/premium')));
  await assertFails(getDoc(doc(bob(), 'users/alice/entitlements/premium')));
});

test('hesap belgesi istemciden silinemez', async () => {
  await assertSucceeds(setDoc(doc(alice(), 'users/alice'), { locale: 'tr' }));
  await assertFails(deleteDoc(doc(alice(), 'users/alice')));
});

// ---------- V2: aile / çift ----------

async function seedFamily(kind, members, consents = {}) {
  await env.withSecurityRulesDisabled(async (ctx) => {
    await setDoc(doc(ctx.firestore(), 'families/f1'), { kind, members, consents });
  });
}
const share = (owner) => ({
  ownerId: owner, kind: 'garment', refId: 'g1', snapshot: { name: 'x' },
  createdAt: serverTimestamp(),
});

test('aile: üye paylaşır ve okur, üye olmayan erişemez', async () => {
  await seedFamily('family', { alice: 'owner', bob: 'member' });
  await assertSucceeds(setDoc(doc(bob(), 'families/f1/shared/s1'), share('bob')));
  await assertSucceeds(getDoc(doc(alice(), 'families/f1/shared/s1')));
  await assertFails(getDoc(doc(carolV(), 'families/f1/shared/s1')));
  await assertFails(getDoc(doc(carolV(), 'families/f1')));
  await assertFails(setDoc(doc(bob(), 'families/f1/shared/s2'), share('alice')));
});

test('aile: üyelik istemciden değiştirilemez, okuyucu paylaşamaz', async () => {
  await seedFamily('family', { alice: 'owner', carol: 'viewer' });
  await assertFails(setDoc(doc(carolV(), 'families/f1'), { kind: 'family', members: { carol: 'owner' } }));
  await assertFails(setDoc(doc(carolV(), 'families/f1/shared/s1'), share('carol')));
});

test('aile: erişim kaldırılınca paylaşım okunamaz', async () => {
  await seedFamily('family', { alice: 'owner', bob: 'member' });
  await assertSucceeds(setDoc(doc(bob(), 'families/f1/shared/s1'), share('bob')));
  await seedFamily('family', { alice: 'owner' });
  await assertFails(getDoc(doc(bob(), 'families/f1/shared/s1')));
});

test('çift: iki yetişkinin onayı olmadan paylaşım kapalı', async () => {
  await seedFamily('couple', { alice: 'owner', bob: 'member' }, { alice: true });
  await assertFails(setDoc(doc(bob(), 'families/f1/shared/s1'), share('bob')));
  await seedFamily('couple', { alice: 'owner', bob: 'member' }, { alice: true, bob: true });
  await assertSucceeds(setDoc(doc(bob(), 'families/f1/shared/s1'), share('bob')));
  await seedFamily('couple', { alice: 'owner', bob: 'member' }, { alice: true, bob: false });
  await assertFails(getDoc(doc(alice(), 'families/f1/shared/s1')));
});

test('davet belgeleri istemciye kapalı', async () => {
  await assertFails(getDoc(doc(alice(), 'invitations/abc')));
  await assertFails(setDoc(doc(alice(), 'invitations/abc'), { familyId: 'f1' }));
});

// ---------- V2: anketler ----------

const inDays = (d) => Timestamp.fromMillis(Date.now() + d * 86400000);
const poll = (extra = {}) => ({
  ownerId: 'alice', title: 'Hangisi?',
  options: [{ outfitSnapshotId: 'a', label: 'A' }, { outfitSnapshotId: 'b', label: 'B' }],
  invitees: ['bob'], anonymous: true, expiresAt: inDays(2), closed: false,
  createdAt: serverTimestamp(), ...extra,
});

test('anket: geçerli anket oluşturulur, hatalılar reddedilir', async () => {
  await assertSucceeds(setDoc(doc(alice(), 'polls/p1'), poll()));
  await assertFails(setDoc(doc(alice(), 'polls/p2'), poll({ options: [{ outfitSnapshotId: 'a' }] })));
  await assertFails(setDoc(doc(alice(), 'polls/p3'), poll({ expiresAt: inDays(30) })));
  await assertFails(setDoc(doc(alice(), 'polls/p4'), poll({ ownerId: 'bob' })));
  await assertFails(setDoc(doc(alice(), 'polls/p5'), poll({ closed: true })));
});

test('anket: davetli tek oy verir, tekrar/değişiklik yok, davetsiz oy veremez', async () => {
  await assertSucceeds(setDoc(doc(alice(), 'polls/p1'), poll()));
  const vote = { option: 1, createdAt: serverTimestamp(), voterUid: 'bob' };
  await assertSucceeds(setDoc(doc(bob(), 'polls/p1/votes/bob'), vote));
  await assertFails(setDoc(doc(bob(), 'polls/p1/votes/bob'), { option: 0, createdAt: serverTimestamp(), voterUid: 'bob' }));
  await assertFails(deleteDoc(doc(bob(), 'polls/p1/votes/bob')));
  await assertFails(setDoc(doc(bob(), 'polls/p1/votes/carol'), vote));
  await assertFails(setDoc(doc(carolV(), 'polls/p1/votes/carol'), { ...vote, voterUid: 'carol' }));
  await assertFails(setDoc(doc(bob(), 'polls/p1/votes/bob'), { option: 0, createdAt: serverTimestamp() }));
  await assertFails(setDoc(doc(alice(), 'polls/p1/votes/alice'), vote));
});

test('anket: geçersiz seçenek ve kapalı ankete oy reddedilir', async () => {
  await assertSucceeds(setDoc(doc(alice(), 'polls/p1'), poll()));
  await assertFails(setDoc(doc(bob(), 'polls/p1/votes/bob'), { option: 5, createdAt: serverTimestamp(), voterUid: 'bob' }));
  await assertSucceeds(updateDoc(doc(alice(), 'polls/p1'), { closed: true }));
  await assertFails(setDoc(doc(bob(), 'polls/p1/votes/bob'), { option: 0, createdAt: serverTimestamp(), voterUid: 'bob' }));
});

test('anket: anonim oylarda sahip tek tek oyları göremez, sahip yalnız kapatabilir', async () => {
  await assertSucceeds(setDoc(doc(alice(), 'polls/p1'), poll()));
  await assertSucceeds(setDoc(doc(bob(), 'polls/p1/votes/bob'), { option: 0, createdAt: serverTimestamp(), voterUid: 'bob' }));
  await assertFails(getDoc(doc(alice(), 'polls/p1/votes/bob')));
  await assertSucceeds(getDoc(doc(bob(), 'polls/p1/votes/bob')));
  await assertFails(updateDoc(doc(alice(), 'polls/p1'), { title: 'x' }));
  await assertFails(getDoc(doc(carolV(), 'polls/p1')));
});

// ---------- V2: Storage ----------

const img = new Uint8Array([0xff, 0xd8, 0xff]);

test('Storage: deneme sonucu yalnız backend yazar; girdi sahibine açık', async () => {
  const s = env.authenticatedContext('alice').storage();
  await assertSucceeds(uploadBytes(ref(s, 'users/alice/tryon/j1/input.jpg'), img, { contentType: 'image/jpeg' }));
  await assertFails(uploadBytes(ref(s, 'users/alice/tryon/j1/result.jpg'), img, { contentType: 'image/jpeg' }));
  const b = env.authenticatedContext('bob').storage();
  await assertFails(getBytes(ref(b, 'users/alice/tryon/j1/input.jpg')));
});

test('Storage: görüntü dışı içerik reddedilir', async () => {
  const s = env.authenticatedContext('alice').storage();
  await assertFails(uploadBytes(ref(s, 'users/alice/photos/x.txt'), img, { contentType: 'text/plain' }));
});

test('Storage: aile paylaşımı yalnız üyeye ve kendi önekiyle', async () => {
  await seedFamily('family', { alice: 'owner', bob: 'member' });
  const b = env.authenticatedContext('bob').storage();
  await assertSucceeds(uploadBytes(ref(b, 'families/f1/shared/bob_1.jpg'), img, { contentType: 'image/jpeg' }));
  await assertFails(uploadBytes(ref(b, 'families/f1/shared/alice_1.jpg'), img, { contentType: 'image/jpeg' }));
  const c = env.authenticatedContext('carol').storage();
  await assertFails(getBytes(ref(c, 'families/f1/shared/bob_1.jpg')));
});

test('yetenek belgesi oturumlu kullanıcıya okunur, kimse yazamaz; diğer config kapalı', async () => {
  await env.withSecurityRulesDisabled(async (ctx) => {
    await setDoc(doc(ctx.firestore(), 'config/capabilities'), { ai: false });
    await setDoc(doc(ctx.firestore(), 'config/quotas'), { chat: 5 });
  });
  await assertSucceeds(getDoc(doc(alice(), 'config/capabilities')));
  await assertFails(getDoc(doc(anon(), 'config/capabilities')));
  await assertFails(setDoc(doc(alice(), 'config/capabilities'), { ai: true }));
  await assertFails(getDoc(doc(alice(), 'config/quotas')));
});

// ── V3 güvenlik ──
test('V3: AI önbelleği, istek işaretleri, bütçe ve kullanım günlüğü istemciye kapalı', async () => {
  await env.withSecurityRulesDisabled(async (ctx) => {
    const f = ctx.firestore();
    await setDoc(doc(f, 'users/alice/aiCache/k1'), { answer: { reply: 'x' } });
    await setDoc(doc(f, 'users/alice/aiRequests/r1'), { status: 'done' });
    await setDoc(doc(f, 'users/alice/aiUsageLog/l1'), { feature: 'chat' });
    await setDoc(doc(f, 'system/aiBudget/days/2026-12-17'), { spentCents: 1 });
  });
  for (const p of ['users/alice/aiCache/k1', 'users/alice/aiRequests/r1', 'users/alice/aiUsageLog/l1']) {
    await assertFails(getDoc(doc(alice(), p)));
    await assertFails(setDoc(doc(alice(), p), { x: 1 }));
  }
  await assertFails(getDoc(doc(alice(), 'system/aiBudget/days/2026-12-17')));
  await assertFails(setDoc(doc(alice(), 'system/aiBudget/days/2026-12-17'), { spentCents: 0 }));
});

test('V3 Storage: deneme girdisi yalnız JPEG ve ≤ 4 MB', async () => {
  const s = env.authenticatedContext('alice').storage();
  const jpeg = new Uint8Array([0xff, 0xd8, 0xff, 0xe0, 0, 0]);
  await assertSucceeds(uploadBytes(ref(s, 'users/alice/tryon/j2/input.jpg'), jpeg, { contentType: 'image/jpeg' }));
  await assertFails(uploadBytes(ref(s, 'users/alice/tryon/j3/input.jpg'), jpeg, { contentType: 'image/png' }));
  const big = new Uint8Array(4 * 1024 * 1024 + 1);
  await assertFails(uploadBytes(ref(s, 'users/alice/tryon/j4/input.jpg'), big, { contentType: 'image/jpeg' }));
});

test('V3 Storage: veri dışa aktarımı yalnız sahibine okunur, istemci yazamaz', async () => {
  await env.withSecurityRulesDisabled(async (ctx) => {
    await uploadBytes(ref(ctx.storage(), 'users/alice/exports/e.json'), new Uint8Array([123, 125]),
      { contentType: 'application/json' });
  });
  await assertSucceeds(getBytes(ref(env.authenticatedContext('alice').storage(), 'users/alice/exports/e.json')));
  await assertFails(getBytes(ref(env.authenticatedContext('bob').storage(), 'users/alice/exports/e.json')));
  await assertFails(uploadBytes(ref(env.authenticatedContext('alice').storage(), 'users/alice/exports/x.json'),
    new Uint8Array([1]), { contentType: 'application/json' }));
});
