import assert from 'node:assert/strict';
import { existsSync } from 'node:fs';
import { test } from 'node:test';
import { buildSeedFavorites, buildSeedReviews, SEED_ASSETS_DIR, seedSpots, users } from '../scripts/seed_data.js';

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

const userIds = users.map((u) => u.id);
const allReviews = seedSpots.map((spot, i) => ({ spot, ...buildSeedReviews(spot, i, userIds) }));

test('un spot a plus de 20 avis, pour montrer la pagination', () => {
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

test('au moins 5 spots partagent la même position, pour la liste d’un même endroit', () => {
  const byPlace = new Map<string, number>();
  for (const spot of seedSpots) {
    const key = `${spot.lat},${spot.lng}`;
    byPlace.set(key, (byPlace.get(key) ?? 0) + 1);
  }
  assert.ok(Math.max(...byPlace.values()) >= 5);
});

test('les ids des spots sont uniques', () => {
  assert.equal(new Set(seedSpots.map((s) => s.id)).size, seedSpots.length);
});

test('les favoris : jamais de l’auteur, sans doublon, autant que demandé', () => {
  for (const spot of seedSpots) {
    const favorites = buildSeedFavorites(spot, userIds);
    assert.equal(favorites.length, spot.favorites ?? 0, spot.id);
    assert.ok(!favorites.includes(spot.authorId), spot.id);
    assert.equal(new Set(favorites).size, favorites.length, spot.id);
  }
});

