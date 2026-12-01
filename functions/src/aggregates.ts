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

export const STARS = [1, 2, 3, 4, 5] as const;

export function ratingDistributionFrom(counts: readonly number[]): Record<string, number> {
  return Object.fromEntries(STARS.map((stars, i) => [String(stars), counts[i] ?? 0]));
}

// Recompte au lieu d'incrémenter : un événement rejoué donne le même total.
export async function readRatingStats(db: Firestore, spotId: string) {
  const reviews = db.collection(`spots/${spotId}/reviews`);
  const [snapshot, ...perStar] = await Promise.all([
    reviews
      .aggregate({
        count: AggregateField.count(),
        average: AggregateField.average('rating'),
      })
      .get(),
    ...STARS.map((stars) => reviews.where('rating', '==', stars).count().get()),
  ]);
  const { count, average } = snapshot.data();
  return {
    ...ratingStatsFrom(count, average),
    ratingDistribution: ratingDistributionFrom(perStar.map((s) => s.data().count)),
  };
}

export async function recomputeRatingStats(db: Firestore, spotId: string): Promise<void> {
  await updateIfExists(db, `spots/${spotId}`, await readRatingStats(db, spotId));
}

export async function readFavoriteCount(db: Firestore, spotId: string) {
  const snapshot = await db.collection(`spots/${spotId}/favorites`).count().get();
  return { favoriteCount: snapshot.data().count };
}

export async function recomputeFavoriteCount(db: Firestore, spotId: string): Promise<void> {
  await updateIfExists(db, `spots/${spotId}`, await readFavoriteCount(db, spotId));
}

// Tous les compteurs d'un spot, recomptés : à sa création, on ne risque pas d'écraser un compteur déjà calculé.
export async function readSpotStats(
  db: Firestore,
  spotId: string,
): Promise<Record<string, unknown>> {
  const [rating, favorites] = await Promise.all([
    readRatingStats(db, spotId),
    readFavoriteCount(db, spotId),
  ]);
  return { ...rating, ...favorites };
}
