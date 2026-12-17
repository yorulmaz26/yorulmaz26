import { test } from 'node:test';
import assert from 'node:assert/strict';

process.env.GCLOUD_PROJECT ??= 'demo-closetnexa';

test('account deletion requires a login within 5 minutes', async () => {
  const { recentlyAuthenticated } = await import('../account');
  const now = 1_800_000_000_000;
  assert.equal(recentlyAuthenticated(now / 1000 - 60, now), true);
  assert.equal(recentlyAuthenticated(now / 1000 - 301, now), false);
  assert.equal(recentlyAuthenticated(undefined, now), false);
});

test('no try-on adapter ships; post-deploy script list matches', async () => {
  const { TRYON_ADAPTERS } = await import('../tryon');
  assert.deepEqual(TRYON_ADAPTERS(), []);
  const src = await import('node:fs').then((fs) => fs.readFileSync(`${__dirname}/../../src/scripts/capabilities.ts`, 'utf8'));
  assert.match(src, /const TRYON_ADAPTERS: string\[\] = \[\];/);
});

test('all functions load and export', async () => {
  const idx = await import('../index');
  for (const name of ['verifyPurchase', 'restorePurchases', 'playRtdn', 'styleChat', 'createTryOnJob',
    'cancelTryOnJob', 'deleteTryOnResult', 'processTryOnJob', 'sweepTryOnJobs', 'weatherForecast',
    'createFamily', 'inviteMember', 'acceptInvitation', 'revokeInvitation', 'removeMember',
    'transferOwnership', 'leaveFamily', 'setCoupleConsent', 'listMyFamilies', 'closeExpiredPolls', 'onPollClosed',
    'deleteAccount', 'refreshCapabilities', 'refreshCapabilitiesDaily']) {
    assert.ok((idx as Record<string, unknown>)[name], name);
  }
});
