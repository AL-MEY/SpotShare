import { initializeApp } from 'firebase-admin/app';
import { getFirestore } from 'firebase-admin/firestore';
import { setGlobalOptions } from 'firebase-functions/v2';
import {
  onDocumentCreated,
  onDocumentDeleted,
  onDocumentWritten,
} from 'firebase-functions/v2/firestore';
import { ratingChanged, recomputeCount, recomputeRatingStats, updateIfExists } from './aggregates.js';
import { geohashFor, locationChanged } from './geohash.js';
import { deleteRepliesBefore, recomputeReplyCount } from './replies.js';

// Doit correspondre à la localisation de la base Firestore (nam5 → us-central1).
export const REGION = 'us-central1';

setGlobalOptions({ region: REGION });
initializeApp();

const db = getFirestore();

const comments = { collection: 'comments', field: 'commentCount' } as const;
const favorites = { collection: 'favorites', field: 'favoriteCount' } as const;

export const onReviewWritten = onDocumentWritten('spots/{spotId}/reviews/{uid}', (event) => {
  if (!ratingChanged(event.data?.before.data(), event.data?.after.data())) return;
  return recomputeRatingStats(db, event.params.spotId);
});

export const onReviewDeleted = onDocumentDeleted('spots/{spotId}/reviews/{uid}', (event) =>
  deleteRepliesBefore(db, event.params.spotId, event.params.uid, new Date(event.time)),
);

const repliesPath = 'spots/{spotId}/reviews/{reviewId}/replies/{replyId}';

export const onReplyCreated = onDocumentCreated(repliesPath, (event) =>
  recomputeReplyCount(db, event.params.spotId, event.params.reviewId),
);

export const onReplyDeleted = onDocumentDeleted(repliesPath, (event) =>
  recomputeReplyCount(db, event.params.spotId, event.params.reviewId),
);

export const onCommentCreated = onDocumentCreated('spots/{spotId}/comments/{commentId}', (event) =>
  recomputeCount(db, event.params.spotId, comments),
);

export const onCommentDeleted = onDocumentDeleted('spots/{spotId}/comments/{commentId}', (event) =>
  recomputeCount(db, event.params.spotId, comments),
);

export const onFavoriteCreated = onDocumentCreated('spots/{spotId}/favorites/{uid}', (event) =>
  recomputeCount(db, event.params.spotId, favorites),
);

export const onFavoriteDeleted = onDocumentDeleted('spots/{spotId}/favorites/{uid}', (event) =>
  recomputeCount(db, event.params.spotId, favorites),
);

// Ne réécrit rien si la position est inchangée : sans cette garde, l'écriture du geohash relancerait la function.
export const onSpotWritten = onDocumentWritten('spots/{spotId}', (event) => {
  const before = event.data?.before.data()?.location;
  const after = event.data?.after.data()?.location;
  if (!locationChanged(before, after)) return;
  return updateIfExists(db, `spots/${event.params.spotId}`, {
    geohash: geohashFor(after.latitude, after.longitude),
  });
});
