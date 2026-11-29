import { initializeApp } from 'firebase-admin/app';
import { getFirestore } from 'firebase-admin/firestore';
import { getStorage } from 'firebase-admin/storage';
import { setGlobalOptions } from 'firebase-functions/v2';
import {
  onDocumentCreated,
  onDocumentDeleted,
  onDocumentWritten,
} from 'firebase-functions/v2/firestore';
import {
  ratingChanged,
  readSpotStats,
  recomputeFavoriteCount,
  recomputeRatingStats,
  updateIfExists,
} from './aggregates.js';
import { deleteRepliesBefore, eventTimestamp, recomputeReplyCount } from './replies.js';
import { deleteSpotData } from './spot_cleanup.js';
import { spotServerFields } from './spot_fields.js';

// Doit correspondre à la localisation de la base Firestore (nam5 → us-central1).
const REGION = 'us-central1';

setGlobalOptions({ region: REGION });
initializeApp();

const db = getFirestore();

export const onReviewWritten = onDocumentWritten('spots/{spotId}/reviews/{uid}', (event) => {
  if (!ratingChanged(event.data?.before.data(), event.data?.after.data())) return;
  return recomputeRatingStats(db, event.params.spotId);
});

export const onReviewDeleted = onDocumentDeleted('spots/{spotId}/reviews/{uid}', (event) =>
  deleteRepliesBefore(db, event.params.spotId, event.params.uid, eventTimestamp(event.time)),
);

const repliesPath = 'spots/{spotId}/reviews/{reviewId}/replies/{replyId}';

export const onReplyCreated = onDocumentCreated(repliesPath, (event) =>
  recomputeReplyCount(db, event.params.spotId, event.params.reviewId),
);

export const onReplyDeleted = onDocumentDeleted(repliesPath, (event) =>
  recomputeReplyCount(db, event.params.spotId, event.params.reviewId),
);

export const onFavoriteCreated = onDocumentCreated('spots/{spotId}/favorites/{uid}', (event) =>
  recomputeFavoriteCount(db, event.params.spotId),
);

export const onFavoriteDeleted = onDocumentDeleted('spots/{spotId}/favorites/{uid}', (event) =>
  recomputeFavoriteCount(db, event.params.spotId),
);

// Pose geohash (création ou position modifiée) et compteurs (création). Rien à écrire = on s'arrête :
// sans cette garde, l'écriture de ces champs relancerait la function sans fin.
export const onSpotWritten = onDocumentWritten('spots/{spotId}', async (event) => {
  const { spotId } = event.params;
  const fields = await spotServerFields(
    event.data?.before.data(),
    event.data?.after.data(),
    () => readSpotStats(db, spotId),
  );
  if (Object.keys(fields).length === 0) return;
  await updateIfExists(db, `spots/${spotId}`, fields);
});

// Le client ne supprime que le document : le serveur nettoie sous-collections et photos.
export const onSpotDeleted = onDocumentDeleted('spots/{spotId}', (event) =>
  deleteSpotData(db, getStorage().bucket(), event.params.spotId, event.data?.data()?.authorId),
);
