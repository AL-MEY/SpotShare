import { Timestamp, type Firestore } from 'firebase-admin/firestore';
import { updateIfExists } from './aggregates.js';

// event.time (RFC 3339) va jusqu'à la nanoseconde : new Date() le tronquerait à la milliseconde.
export function eventTimestamp(time: string): Timestamp {
  const match = /^(.+?)(?:\.(\d{1,9}))?(Z|[+-]\d{2}:\d{2})$/.exec(time);
  if (!match) throw new Error(`Heure d'événement invalide : ${time}`);
  const [, base, fraction = '', zone] = match;
  const millis = Date.parse(`${base}${zone}`);
  if (Number.isNaN(millis)) throw new Error(`Heure d'événement invalide : ${time}`);
  return new Timestamp(millis / 1000, Number(fraction.padEnd(9, '0')));
}

// Le filtre protège les réponses d'un nouvel avis recréé juste après la suppression.
export async function deleteRepliesBefore(
  db: Firestore,
  spotId: string,
  reviewId: string,
  deletedAt: Timestamp,
): Promise<void> {
  const snapshot = await db
    .collection(`spots/${spotId}/reviews/${reviewId}/replies`)
    .where('createdAt', '<=', deletedAt)
    .get();
  const writer = db.bulkWriter();
  // Promesses gardées : une suppression refusée fait échouer la Function au lieu d'être ignorée.
  const deletions = snapshot.docs.map((doc) => writer.delete(doc.ref));
  await Promise.all([...deletions, writer.close()]);
}

// Recompte au lieu d'incrémenter : un événement rejoué donne le même total.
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
