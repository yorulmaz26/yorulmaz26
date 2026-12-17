import { test } from 'node:test';
import assert from 'node:assert/strict';
import { computeCapabilities, CapabilityInputs, parseDotenv } from '../lib/capabilities';

const none: CapabilityInputs = {
  aiProvider: '', aiModel: '', aiKeyPresent: false, supportedAiProviders: ['anthropic'],
  playPackage: '', premiumProductIds: [], tryOnProvider: '', tryOnAdapters: [],
  weatherProvider: 'open-meteo', weatherAdapters: ['open-meteo'], functionsDeployed: true,
};

test('nothing configured: only provider-free capabilities are on', () => {
  assert.deepEqual(computeCapabilities(none), {
    ai: false, tryOn: false, billing: false, weather: true, cloudSync: true, family: true, polls: true,
  });
});

test('not deployed: everything off', () => {
  const c = computeCapabilities({ ...none, functionsDeployed: false, aiProvider: 'anthropic', aiModel: 'm', aiKeyPresent: true });
  assert.ok(Object.values(c).every((v) => v === false));
});

test('ai needs provider, model and secret', () => {
  const base = { ...none, aiProvider: 'anthropic', aiModel: 'm', aiKeyPresent: true };
  assert.equal(computeCapabilities(base).ai, true);
  assert.equal(computeCapabilities({ ...base, aiKeyPresent: false }).ai, false);
  assert.equal(computeCapabilities({ ...base, aiModel: '' }).ai, false);
  assert.equal(computeCapabilities({ ...base, aiProvider: 'other' }).ai, false);
});

test('billing needs package and product ids; try-on needs a bundled adapter', () => {
  assert.equal(computeCapabilities({ ...none, playPackage: 'p' }).billing, false);
  assert.equal(computeCapabilities({ ...none, playPackage: 'p', premiumProductIds: ['x'] }).billing, true);
  assert.equal(computeCapabilities({ ...none, tryOnProvider: 'vendor' }).tryOn, false);
  assert.equal(computeCapabilities({ ...none, tryOnProvider: 'vendor', tryOnAdapters: ['vendor'] }).tryOn, true);
  assert.equal(computeCapabilities({ ...none, weatherProvider: '' }).weather, false);
});

test('dotenv parsing', () => {
  assert.deepEqual(parseDotenv('# c\nA=1\nB = "two"\n\nC=\'x=y\'\nbad'), { A: '1', B: 'two', C: 'x=y' });
});
