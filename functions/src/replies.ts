import type { Firestore } from 'firebase-admin/firestore';
import { updateIfExists } from './aggregates.js';

// Le filtre protège les réponses d'un nouvel avis recréé juste après la suppression.
export async function deleteRepliesBefore(
  db: Firestore,
  spotId: string,
  reviewId: string,
  deletedAt: Date,
): Promise<number> {
  const snapshot = await db
    .collection(`spots/${spotId}/reviews/${reviewId}/replies`)
    .where('createdAt', '<=', deletedAt)
    .get();
  const writer = db.bulkWriter();
  for (const doc of snapshot.docs) writer.delete(doc.ref);
  await writer.close();
  return snapshot.docs.length;
}

export async function recomputeReplyCount(
  db: Firestore,
  spotId: string,
  reviewId: string,
): Promise<void> {
  const snapshot = await db.collection(`spots/${spotId}/reviews/${reviewId}/replies`).count().get();
  await updateIfExists(db, `spots/${spotId}/reviews/${reviewId}`, {
    replyCount: snapshot.data().count,
  });
}
