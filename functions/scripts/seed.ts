import { randomUUID } from 'node:crypto';
import { initializeApp } from 'firebase-admin/app';
import { GeoPoint, getFirestore, Timestamp } from 'firebase-admin/firestore';
import { getStorage } from 'firebase-admin/storage';
import { STARS, ratingDistributionFrom, ratingStatsFrom } from '../src/aggregates.js';
import { geohashFor } from '../src/geohash.js';
import {
  BASE_DATE,
  buildSeedFavorites,
  buildSeedReviews,
  HOUR_MS,
  SEED_ASSETS_DIR,
  type SeedMedia,
  seedSpots as spots,
  users,
} from './seed_data.js';

const DEV_PROJECT_ID = 'spotshare-dev-b6185';

function parseProject(argv: string[]): string | undefined {
  const i = argv.indexOf('--project');
  return i >= 0 ? argv[i + 1] : undefined;
}

// Envoie la vignette sur Storage et renvoie son URL de téléchargement (jeton = accès sans règles).
async function uploadThumbnail(bucketName: string, asset: string): Promise<string> {
  const destination = `seed/thumbnails/${asset}`;
  const token = randomUUID();
  await getStorage()
    .bucket(bucketName)
    .upload(`${SEED_ASSETS_DIR}/${asset}`, {
      destination,
      metadata: {
        contentType: 'image/jpeg',
        metadata: { firebaseStorageDownloadTokens: token },
      },
    });
  return `https://firebasestorage.googleapis.com/v0/b/${bucketName}/o/${encodeURIComponent(destination)}?alt=media&token=${token}`;
}

function storedMedia(m: SeedMedia, thumbnails: Map<string, string>) {
  if (m.type === 'photo') return m;
  return { type: m.type, url: m.url, thumbnailUrl: thumbnails.get(m.thumbnailAsset)!, durationMs: m.durationMs };
}

async function main() {
  const projectId = parseProject(process.argv.slice(2));
  if (projectId !== DEV_PROJECT_ID) {
    console.error(
      `Refus : le seed ne tourne que sur le projet dev (${DEV_PROJECT_ID}). ` +
        `Usage : npm run seed -- --project ${DEV_PROJECT_ID}` +
        (projectId ? ` (reçu : ${projectId})` : ''),
    );
    process.exit(1);
  }

  initializeApp({ projectId });
  const db = getFirestore();
  const bucketName = `${projectId}.firebasestorage.app`;
  const assets = [
    ...new Set(spots.flatMap((s) => s.media.flatMap((m) => (m.type === 'video' ? [m.thumbnailAsset] : [])))),
  ];
  const thumbnails = new Map<string, string>();
  for (const asset of assets) {
    thumbnails.set(asset, await uploadThumbnail(bucketName, asset));
  }
  const userIds = users.map((u) => u.id);

  const writer = db.bulkWriter();

  users.forEach((u, i) => {
    void writer.set(db.doc(`users/${u.id}`), {
      displayName: u.displayName,
      bio: u.bio,
      avatarUrl: null,
      updatedAt: Timestamp.fromMillis(BASE_DATE + i * HOUR_MS),
    });
  });

  spots.forEach((spot, s) => {
    const spotTime = BASE_DATE + s * 24 * HOUR_MS;
    const { reviews, replies } = buildSeedReviews(spot, s, userIds);
    const favorites = buildSeedFavorites(spot, userIds);

    favorites.forEach((uid, f) => {
      void writer.set(db.doc(`spots/${spot.id}/favorites/${uid}`), {
        createdAt: Timestamp.fromMillis(spotTime + (f + 1) * HOUR_MS),
        uid,
      });
    });

    reviews.forEach((review, r) => {
      const createdAt = Timestamp.fromMillis(spotTime + (r + 1) * HOUR_MS);
      const replyCount = replies.filter((x) => x.reviewUid === review.uid).length;
      void writer.set(db.doc(`spots/${spot.id}/reviews/${review.uid}`), {
        rating: review.rating,
        text: review.text,
        createdAt,
        updatedAt: createdAt,
        replyCount,
      });
    });

    replies.forEach((reply, n) => {
      void writer.set(db.doc(`spots/${spot.id}/reviews/${reply.reviewUid}/replies/${reply.id}`), {
        authorId: reply.authorId,
        text: reply.text,
        createdAt: Timestamp.fromMillis(spotTime + (reviews.length + n + 2) * HOUR_MS),
      });
    });

    // Mêmes compteurs que ceux écrits par les Cloud Functions.
    const values = reviews.map((r) => r.rating);
    const average = values.length === 0 ? null : values.reduce((sum, v) => sum + v, 0) / values.length;
    void writer.set(db.doc(`spots/${spot.id}`), {
      title: spot.title,
      description: spot.description,
      category: spot.category,
      address: spot.address,
      location: new GeoPoint(spot.lat, spot.lng),
      media: spot.media.map((m) => storedMedia(m, thumbnails)),
      tags: spot.tags,
      authorId: spot.authorId,
      createdAt: Timestamp.fromMillis(spotTime),
      ...ratingStatsFrom(values.length, average),
      ratingDistribution: ratingDistributionFrom(STARS.map((stars) => values.filter((v) => v === stars).length)),
      favoriteCount: favorites.length,
      geohash: geohashFor(spot.lat, spot.lng),
    });
  });

  await writer.close();
  console.log(`Seed terminé sur ${projectId} : ${spots.length} spots, ${users.length} profils.`);
}

main().catch((err) => {
  console.error(err);
  process.exit(1);
});
