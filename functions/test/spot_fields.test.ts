import assert from 'node:assert/strict';
import { test } from 'node:test';
import { spotServerFields } from '../src/spot_fields.js';

const paris = { latitude: 48.8584, longitude: 2.2945 };
const stats = { ratingCount: 0, averageRating: 0, favoriteCount: 0 };
const readStats = async () => stats;
const neverRead = async () => {
  throw new Error('les compteurs ne doivent pas être relus');
};

test('à la création, pose le geohash et les compteurs', async () => {
  const fields = await spotServerFields(undefined, { location: paris }, readStats);

  assert.deepEqual(fields, { geohash: 'u09tunquc', ...stats });
});

test('quand la position change, ne recalcule que le geohash', async () => {
  const moved = { latitude: 48.8566, longitude: 2.3522 };

  const fields = await spotServerFields({ location: paris }, { location: moved }, neverRead);

  assert.deepEqual(Object.keys(fields), ['geohash']);
  assert.notEqual(fields.geohash, 'u09tunquc');
});

test('quand rien ne bouge, n\'écrit rien (pas de boucle d\'écriture)', async () => {
  const fields = await spotServerFields({ location: paris }, { location: { ...paris } }, neverRead);

  assert.deepEqual(fields, {});
});

test('à la suppression, n\'écrit rien', async () => {
  assert.deepEqual(await spotServerFields({ location: paris }, undefined, neverRead), {});
});
