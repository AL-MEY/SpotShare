import type { Firestore } from 'firebase-admin/firestore';

// Le strict nécessaire du bucket Storage : un faux suffit dans les tests.
export type FileStore = {
  deleteFiles(options: { prefix: string }): Promise<unknown>;
};

// Dossier Storage des photos d'un spot ; null si l'auteur est inconnu (rien à nettoyer).
// Le « / » final compte : sans lui, « spots/u/ab » effacerait aussi « spots/u/abc/ ».
export function spotFolder(authorId: unknown, spotId: string): string | null {
  if (typeof authorId !== 'string' || authorId.length === 0) return null;
  return `spots/${authorId}/${spotId}/`;
}

export function reviewPhotosFolder(spotId: string, reviewId?: string): string {
  return reviewId === undefined ? `review_photos/${spotId}/` : `review_photos/${spotId}/${reviewId}/`;
}

export async function deleteSpotData(
  db: Firestore,
  files: FileStore,
  spotId: string,
  authorId: unknown,
): Promise<void> {
  await db.recursiveDelete(db.doc(`spots/${spotId}`));
  const folder = spotFolder(authorId, spotId);
  if (folder) await files.deleteFiles({ prefix: folder });
  await files.deleteFiles({ prefix: reviewPhotosFolder(spotId) });
}

export async function deleteReviewPhotos(
  files: FileStore,
  spotId: string,
  reviewId: string,
): Promise<void> {
  await files.deleteFiles({ prefix: reviewPhotosFolder(spotId, reviewId) });
}
