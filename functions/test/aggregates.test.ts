import assert from 'node:assert/strict';
import { test } from 'node:test';
import type { Firestore } from 'firebase-admin/firestore';
import {
  ratingChanged,
  ratingDistributionFrom,
  ratingStatsFrom,
  readSpotStats,
  recomputeFavoriteCount,
  updateIfExists,
} from '../src/aggregates.js';

test('ratingStatsFrom sans note donne 0 et 0', () => {
  assert.deepEqual(ratingStatsFrom(0, null), { ratingCount: 0, averageRating: 0 });
});

test('ratingStatsFrom arrondit 4.3333 à 4.33', () => {
  assert.deepEqual(ratingStatsFrom(3, 4.3333), { ratingCount: 3, averageRating: 4.33 });
});

test('recomputeFavoriteCount écrit le nombre de favoris dans favoriteCount', async () => {
  const calls: { path: string; data: unknown }[] = [];
  const db = {
    collection: (path: string) => ({
      count: () => ({ get: async () => ({ data: () => ({ count: 3 }) }) }),
    }),
    doc: (path: string) => ({
      update: async (data: unknown) => {
        calls.push({ path, data });
      },
    }),
  } as unknown as Firestore;

  await recomputeFavoriteCount(db, 's1');

  assert.deepEqual(calls, [
    { path: 'spots/s1', data: { favoriteCount: 3 } },
  ]);
});

test('readSpotStats recompte les avis, leur répartition et les favoris, sans rien écrire', async () => {
  const paths: string[] = [];
  const counted = (count: number) => ({ get: async () => ({ data: () => ({ count }) }) });
  const db = {
    collection: (path: string) => {
      paths.push(path);
      return {
        aggregate: () => ({ get: async () => ({ data: () => ({ count: 2, average: 4.5 }) }) }),
        where: (_field: string, _op: string, stars: number) => ({
          count: () => counted(stars >= 4 ? 1 : 0),
        }),
        count: () => counted(3),
      };
    },
  } as unknown as Firestore;

  const stats = await readSpotStats(db, 's1');

  assert.deepEqual(stats, {
    ratingCount: 2,
    averageRating: 4.5,
    ratingDistribution: { '1': 0, '2': 0, '3': 0, '4': 1, '5': 1 },
    favoriteCount: 3,
  });
  assert.deepEqual(paths.sort(), ['spots/s1/favorites', 'spots/s1/reviews']);
});

test('ratingDistributionFrom donne une clé texte par note, 0 si absente', () => {
  assert.deepEqual(ratingDistributionFrom([1, 0, 2]), {
    '1': 1,
    '2': 0,
    '3': 2,
    '4': 0,
    '5': 0,
  });
});

test('ratingChanged vaut faux quand seule la note identique est réécrite', () => {
  assert.equal(ratingChanged({ rating: 4 }, { rating: 4 }), false);
});

test('ratingChanged vaut vrai quand un avis apparaît ou disparaît', () => {
  assert.equal(ratingChanged(undefined, { rating: 4 }), true);
  assert.equal(ratingChanged({ rating: 4 }, undefined), true);
});

test('ratingChanged vaut vrai quand la note change', () => {
  assert.equal(ratingChanged({ rating: 4 }, { rating: 2 }), true);
});

test('updateIfExists ignore NOT_FOUND et relance les autres erreurs', async () => {
  const dbWith = (code: number) =>
    ({
      doc: () => ({
        update: async () => {
          throw Object.assign(new Error('boom'), { code });
        },
      }),
    }) as unknown as Firestore;

  await updateIfExists(dbWith(5), 'spots/s1', {});
  await assert.rejects(updateIfExists(dbWith(7), 'spots/s1', {}));
});
