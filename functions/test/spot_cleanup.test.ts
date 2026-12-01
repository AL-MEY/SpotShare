import assert from 'node:assert/strict';
import { test } from 'node:test';
import type { Firestore } from 'firebase-admin/firestore';
import { deleteReviewPhotos, deleteSpotData, reviewPhotosFolder, spotFolder } from '../src/spot_cleanup.js';

function fakes() {
  const calls: string[] = [];
  const db = {
    doc: (path: string) => path,
    recursiveDelete: async (path: string) => {
      calls.push(`firestore:${path}`);
    },
  } as unknown as Firestore;
  const files = {
    deleteFiles: async ({ prefix }: { prefix: string }) => {
      calls.push(`storage:${prefix}`);
    },
  };
  return { calls, db, files };
}

test('spotFolder se termine par / pour ne pas toucher un spot au nom voisin', () => {
  assert.equal(spotFolder('uid', 'ab'), 'spots/uid/ab/');
});

test('spotFolder est null sans auteur', () => {
  assert.equal(spotFolder(undefined, 's1'), null);
  assert.equal(spotFolder('', 's1'), null);
  assert.equal(spotFolder(42, 's1'), null);
});

test('deleteSpotData supprime les sous-collections puis le dossier de photos', async () => {
  const { calls, db, files } = fakes();

  await deleteSpotData(db, files, 's1', 'uid');

  assert.deepEqual(calls, [
    'firestore:spots/s1',
    'storage:spots/uid/s1/',
    'storage:review_photos/s1/',
  ]);
});

test('deleteSpotData ne touche pas à Storage quand l\'auteur est inconnu', async () => {
  const { calls, db, files } = fakes();

  await deleteSpotData(db, files, 's1', undefined);

  assert.deepEqual(calls, ['firestore:spots/s1', 'storage:review_photos/s1/']);
});

test('reviewPhotosFolder se termine par /, pour un spot ou un seul avis', () => {
  assert.equal(reviewPhotosFolder('s1'), 'review_photos/s1/');
  assert.equal(reviewPhotosFolder('s1', 'uid'), 'review_photos/s1/uid/');
});

test('deleteReviewPhotos ne supprime que le dossier de cet avis', async () => {
  const { calls, files } = fakes();

  await deleteReviewPhotos(files, 's1', 'uid');

  assert.deepEqual(calls, ['storage:review_photos/s1/uid/']);
});
