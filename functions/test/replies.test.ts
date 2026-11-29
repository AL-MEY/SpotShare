import assert from 'node:assert/strict';
import { test } from 'node:test';
import type { Firestore } from 'firebase-admin/firestore';
import { deleteRepliesBefore } from '../src/replies.js';

test('deleteRepliesBefore filtre sur createdAt <= deletedAt et supprime chaque réponse', async () => {
  const wheres: unknown[][] = [];
  const paths: string[] = [];
  const deleted: unknown[] = [];
  let closed = false;
  const refs = [{ id: 'r1' }, { id: 'r2' }];
  const db = {
    collection: (path: string) => {
      paths.push(path);
      return {
        where: (...args: unknown[]) => {
          wheres.push(args);
          return { get: async () => ({ docs: refs.map((ref) => ({ ref })) }) };
        },
      };
    },
    bulkWriter: () => ({
      delete: (ref: unknown) => deleted.push(ref),
      close: async () => {
        closed = true;
      },
    }),
  } as unknown as Firestore;
  const deletedAt = new Date('2026-11-29T10:00:00.000Z');

  const count = await deleteRepliesBefore(db, 's1', 'u1', deletedAt);

  assert.equal(count, 2);
  assert.deepEqual(paths, ['spots/s1/reviews/u1/replies']);
  assert.deepEqual(wheres, [['createdAt', '<=', deletedAt]]);
  assert.deepEqual(deleted, refs);
  assert.equal(closed, true);
});
