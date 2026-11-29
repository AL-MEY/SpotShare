import { AggregateField, type Firestore } from 'firebase-admin/firestore';

// Code gRPC NOT_FOUND : le document à mettre à jour n'existe plus.
const GRPC_NOT_FOUND = 5;

export function ratingStatsFrom(count: number, average: number | null) {
  return {
    ratingCount: count,
    averageRating: average === null ? 0 : Math.round(average * 100) / 100,
  };
}

// Met à jour le document ; s'il a été supprimé entre-temps, on ignore l'erreur.
export async function updateIfExists(db: Firestore, path: string, data: Record<string, unknown>) {
  try {
    await db.doc(path).update(data);
  } catch (err) {
    if ((err as { code?: unknown }).code !== GRPC_NOT_FOUND) throw err;
  }
}

// L'avis est aussi réécrit quand seul replyCount change : on ne recalcule que si la note bouge.
export function ratingChanged(
  before: { rating?: unknown } | undefined,
  after: { rating?: unknown } | undefined,
): boolean {
  return before?.rating !== after?.rating;
}

export async function recomputeRatingStats(db: Firestore, spotId: string): Promise<void> {
  const snapshot = await db
    .collection(`spots/${spotId}/reviews`)
    .aggregate({
      count: AggregateField.count(),
      average: AggregateField.average('rating'),
    })
    .get();
  const { count, average } = snapshot.data();
  await updateIfExists(db, `spots/${spotId}`, ratingStatsFrom(count, average));
}

// Un seul objet pour que la paire collection/champ reste cohérente.
export type CountTarget =
  | { collection: 'comments'; field: 'commentCount' }
  | { collection: 'favorites'; field: 'favoriteCount' };

export async function recomputeCount(
  db: Firestore,
  spotId: string,
  target: CountTarget,
): Promise<void> {
  const snapshot = await db
    .collection(`spots/${spotId}/${target.collection}`)
    .count()
    .get();
  await updateIfExists(db, `spots/${spotId}`, { [target.field]: snapshot.data().count });
}
