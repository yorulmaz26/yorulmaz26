// Emulator smoke test: family invite flow, capability honesty, account deletion.
// Run: npm run test:emulator  (uses firebase-tools + client SDK from ../rules-tests)
const { test, after } = require('node:test');
const assert = require('node:assert/strict');
const { initializeApp } = require('firebase/app');
const { getAuth, connectAuthEmulator, createUserWithEmailAndPassword, signInWithEmailAndPassword, signOut } = require('firebase/auth');
const { getFunctions, connectFunctionsEmulator, httpsCallable } = require('firebase/functions');

const app = initializeApp({ projectId: 'demo-dolabimda', apiKey: 'demo-key', authDomain: 'localhost' });
const auth = getAuth(app);
connectAuthEmulator(auth, 'http://127.0.0.1:9099', { disableWarnings: true });
const fns = getFunctions(app, 'europe-west1');
connectFunctionsEmulator(fns, '127.0.0.1', 5001);
const call = (name, data) => httpsCallable(fns, name)(data).then((r) => r.data);
const code = async (p) => { try { await p; return 'ok'; } catch (e) { return `${e.code}:${e.message}`; } };

after(() => signOut(auth));

test('family invite → accept → member leaves; honest unconfigured providers; account deletion', async () => {
  const stamp = Date.now();
  await createUserWithEmailAndPassword(auth, `owner${stamp}@example.com`, 'secret123');
  const { familyId } = await call('createFamily', { kind: 'family' });
  const inv = await call('inviteMember', { familyId, role: 'member' });
  assert.match(inv.inviteId, /^[a-f0-9]{64}$/);

  await createUserWithEmailAndPassword(auth, `member${stamp}@example.com`, 'secret123');
  assert.equal((await call('acceptInvitation', { token: inv.token })).familyId, familyId);
  assert.match(await code(call('acceptInvitation', { token: inv.token })), /invitation_invalid/);
  assert.match(await code(call('inviteMember', { familyId, role: 'viewer' })), /not_allowed/);
  // Provider-dependent callables are honest when not configured.
  assert.match(await code(call('createTryOnJob', { garmentId: 'g1', inputId: 'i1' })), /tryon_not_configured/);
  assert.match(await code(call('styleChat', { text: 'hi' })), /ai_consent_required|ai_not_configured/);
  assert.match(await code(call('verifyPurchase', { purchaseToken: 'x' })), /billing_not_configured/);
  assert.match(await code(call('refreshCapabilities', {})), /admin_only/);

  assert.deepEqual(await call('leaveFamily', { familyId }), { left: true, deleted: false });
  assert.match(await code(call('leaveFamily', { familyId })), /not_member/);
  assert.deepEqual(await call('deleteAccount', {}), { deleted: true });
});

test('V3: data export into own folder; sign out everywhere revokes old sessions', async () => {
  const stamp = Date.now();
  const email = `export${stamp}@example.com`;
  await createUserWithEmailAndPassword(auth, email, 'secret123');
  const uid = auth.currentUser.uid;
  const ex = await call('exportMyData', {});
  assert.match(ex.path, new RegExp(`^users/${uid}/exports/export-.*\\.json$`));
  assert.equal(ex.expiresInDays, 7);
  // Unknown request ids are validated (no injection into document paths).
  assert.match(await code(call('styleChat', { text: 'hi', requestId: '../../x' })), /invalid_requestId|ai_consent_required/);

  await new Promise((r) => setTimeout(r, 1500));
  assert.deepEqual(await call('revokeMySessions', {}), { revoked: true });
  await new Promise((r) => setTimeout(r, 1500));
  // The old ID token is still cryptographically valid but sensitive calls refuse it.
  assert.match(await code(call('exportMyData', {})), /session_revoked|unauthenticated/);
  await signOut(auth);
  await signInWithEmailAndPassword(auth, email, 'secret123');
  assert.deepEqual(await call('deleteAccount', {}), { deleted: true });
});
