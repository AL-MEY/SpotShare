import assert from 'node:assert/strict';
import { existsSync } from 'node:fs';
import { test } from 'node:test';
import { buildSeedReviews, SEED_ASSETS_DIR, seedSpots, users } from '../scripts/seed_data.js';
import { geohashFor } from '../src/geohash.js';

test('les médias du seed utilisent les types reconnus par l’app', () => {
  for (const spot of seedSpots) {
    assert.ok(spot.media.length > 0, spot.id);
    for (const m of spot.media) {
      assert.ok(m.type === 'photo' || m.type === 'video', `${spot.id}: ${m.type}`);
      if (m.type === 'video') {
        assert.ok(existsSync(`${SEED_ASSETS_DIR}/${m.thumbnailAsset}`), `${spot.id}: ${m.thumbnailAsset}`);
        assert.ok(m.durationMs <= 60000, spot.id);
      }
    }
  }
});

test('chaque spot du seed a un geohash de 9 caractères', () => {
  for (const spot of seedSpots) {
    assert.equal(geohashFor(spot.lat, spot.lng).length, 9, spot.id);
  }
});

const userIds = users.map((u) => u.id);
const allReviews = seedSpots.map((spot, i) => ({ spot, ...buildSeedReviews(spot, i, userIds) }));

test('le seed contient 24 profils', () => {
  assert.equal(users.length, 24);
  assert.equal(new Set(userIds).size, 24);
});

test('seed-spot-1 a au moins 21 avis', () => {
  assert.ok(allReviews[0].reviews.length >= 21);
});

test('aucun avis n’est écrit par l’auteur de son spot', () => {
  for (const { spot, reviews } of allReviews) {
    assert.ok(reviews.every((r) => r.uid !== spot.authorId), spot.id);
  }
});

test('chaque réponse vise un avis qui a un message', () => {
  for (const { spot, reviews, replies } of allReviews) {
    for (const reply of replies) {
      const review = reviews.find((r) => r.uid === reply.reviewUid);
      assert.ok(review && review.text !== '', `${spot.id}: ${reply.id}`);
    }
  }
});

test('au moins un avis sans message existe', () => {
  assert.ok(allReviews.some(({ reviews }) => reviews.some((r) => r.text === '')));
});

test('buildSeedReviews est déterministe', () => {
  const again = seedSpots.map((spot, i) => buildSeedReviews(spot, i, userIds));
  assert.deepEqual(
    again,
    allReviews.map(({ reviews, replies }) => ({ reviews, replies })),
  );
});
