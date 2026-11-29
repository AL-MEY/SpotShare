import assert from 'node:assert/strict';
import { test } from 'node:test';
import type { Firestore } from 'firebase-admin/firestore';
import { deleteRepliesBefore, recomputeReplyCount } from '../src/replies.js';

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

const dbForCount = (updateError?: unknown) => {
  const calls: { path: string; data: unknown }[] = [];
  const db = {
    collection: () => ({ count: () => ({ get: async () => ({ data: () => ({ count: 3 }) }) }) }),
    doc: (path: string) => ({
      update: async (data: unknown) => {
        if (updateError) throw updateError;
        calls.push({ path, data });
      },
    }),
  } as unknown as Firestore;
  return { db, calls };
};

test('recomputeReplyCount écrit replyCount sur le bon avis', async () => {
  const { db, calls } = dbForCount();

  await recomputeReplyCount(db, 's1', 'u1');

  assert.deepEqual(calls, [{ path: 'spots/s1/reviews/u1', data: { replyCount: 3 } }]);
});

test('recomputeReplyCount ignore un avis disparu (NOT_FOUND)', async () => {
  const { db } = dbForCount(Object.assign(new Error('nf'), { code: 5 }));

  await recomputeReplyCount(db, 's1', 'u1');
});
