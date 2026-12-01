import { initializeApp } from 'firebase-admin/app';
import { getAuth } from 'firebase-admin/auth';
import { getFirestore } from 'firebase-admin/firestore';
import { getStorage } from 'firebase-admin/storage';
import { setGlobalOptions } from 'firebase-functions/v2';
import {
  onDocumentCreated,
  onDocumentDeleted,
  onDocumentWritten,
} from 'firebase-functions/v2/firestore';
import { type CallableRequest, HttpsError, onCall } from 'firebase-functions/v2/https';
import { defineSecret } from 'firebase-functions/params';
import { isRegistered, parseEmail } from './accounts.js';
import {
  ratingChanged,
  readSpotStats,
  recomputeFavoriteCount,
  recomputeRatingStats,
  updateIfExists,
} from './aggregates.js';
import {
  fetchSuggestions,
  parseReverse,
  parseSearch,
  reverseUrl,
  searchUrl,
  type Suggestion,
} from './geocoding.js';
import { deleteRepliesBefore, eventTimestamp, recomputeReplyCount } from './replies.js';
import { deleteReviewPhotos, deleteSpotData } from './spot_cleanup.js';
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

export const onReviewDeleted = onDocumentDeleted('spots/{spotId}/reviews/{uid}', async (event) => {
  const { spotId, uid } = event.params;
  await deleteRepliesBefore(db, spotId, uid, eventTimestamp(event.time));
  await deleteReviewPhotos(getStorage().bucket(), spotId, uid);
});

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

// Clé du service de géocodage : stockée dans Secret Manager, jamais dans l'app ni dans git.
const geocodingKey = defineSecret('GEOCODING_API_KEY');

// Garde commune aux deux functions : utilisateur connecté, entrée valide, erreur du service sans détail.
async function geocode<Q>(
  request: CallableRequest<unknown>,
  parse: (data: unknown) => Q | null,
  url: (query: Q, apiKey: string) => string,
): Promise<{ suggestions: Suggestion[] }> {
  if (!request.auth) throw new HttpsError('unauthenticated', 'Connexion requise.');
  const query = parse(request.data);
  if (!query) throw new HttpsError('invalid-argument', 'Requête de géocodage invalide.');
  try {
    return { suggestions: await fetchSuggestions(url(query, geocodingKey.value())) };
  } catch {
    throw new HttpsError('unavailable', 'Service de géocodage indisponible.');
  }
}

export const searchAddress = onCall({ secrets: [geocodingKey] }, (request) =>
  geocode(request, parseSearch, searchUrl),
);

export const reverseGeocode = onCall({ secrets: [geocodingKey] }, (request) =>
  geocode(request, parseReverse, reverseUrl),
);

// Le client ne supprime que le document : le serveur nettoie sous-collections et photos.
export const onSpotDeleted = onDocumentDeleted('spots/{spotId}', (event) =>
  deleteSpotData(db, getStorage().bucket(), event.params.spotId, event.data?.data()?.authorId),
);

// Choisit l'écran connexion ou création après la saisie de l'e-mail. Ouvre volontairement
// l'énumération des comptes (on peut savoir si un e-mail est inscrit) : compromis accepté pour l'UX.
export const isEmailRegistered = onCall(async (request) => {
  const email = parseEmail(request.data);
  if (!email) throw new HttpsError('invalid-argument', 'E-mail invalide.');
  return { registered: await isRegistered(email, (value) => getAuth().getUserByEmail(value)) };
});
