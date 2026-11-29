import assert from 'node:assert/strict';
import { test } from 'node:test';
import { Timestamp, type Firestore } from 'firebase-admin/firestore';
import { deleteRepliesBefore, eventTimestamp, recomputeReplyCount } from '../src/replies.js';

const dbForDelete = (deleteError?: unknown) => {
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
      delete: async (ref: unknown) => {
        deleted.push(ref);
        if (deleteError && ref === refs[1]) throw deleteError;
      },
      close: async () => {
        closed = true;
      },
    }),
  } as unknown as Firestore;
  return { db, refs, wheres, paths, deleted, isClosed: () => closed };
};

test('deleteRepliesBefore filtre sur createdAt <= deletedAt et supprime chaque réponse', async () => {
  const { db, refs, wheres, paths, deleted, isClosed } = dbForDelete();
  const deletedAt = new Timestamp(1795946400, 123456789);

  const count = await deleteRepliesBefore(db, 's1', 'u1', deletedAt);

  assert.equal(count, 2);
  assert.deepEqual(paths, ['spots/s1/reviews/u1/replies']);
  assert.deepEqual(wheres, [['createdAt', '<=', deletedAt]]);
  assert.deepEqual(deleted, refs);
  assert.equal(isClosed(), true);
});

test('deleteRepliesBefore échoue si une suppression échoue', async () => {
  const error = new Error('refusé');
  const { db } = dbForDelete(error);

  await assert.rejects(deleteRepliesBefore(db, 's1', 'u1', Timestamp.now()), error);
});

test('eventTimestamp garde les nanosecondes de l’heure de l’événement', () => {
  const timestamp = eventTimestamp('2026-11-29T10:00:00.123456789Z');

  assert.equal(timestamp.seconds, Date.parse('2026-11-29T10:00:00Z') / 1000);
  assert.equal(timestamp.nanoseconds, 123456789);
});

test('eventTimestamp complète une fraction courte et accepte son absence', () => {
  assert.equal(eventTimestamp('2026-11-29T10:00:00.5Z').nanoseconds, 500000000);
  assert.equal(eventTimestamp('2026-11-29T10:00:00Z').nanoseconds, 0);
});

test('eventTimestamp refuse une heure invalide', () => {
  assert.throws(() => eventTimestamp('pas une date'));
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
