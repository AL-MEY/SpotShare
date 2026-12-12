import { readFileSync } from 'node:fs';
import { resolve } from 'node:path';
import { after, before, beforeEach, describe, it } from 'node:test';
import {
  assertFails,
  assertSucceeds,
  initializeTestEnvironment,
  type RulesTestEnvironment,
} from '@firebase/rules-unit-testing';
import {
  addDoc,
  collection,
  collectionGroup,
  deleteDoc,
  doc,
  GeoPoint,
  getDoc,
  getDocs,
  orderBy,
  query,
  serverTimestamp,
  setDoc,
  setLogLevel,
  updateDoc,
  where,
  writeBatch,
} from 'firebase/firestore';
import { deleteObject, getMetadata, ref, uploadBytes } from 'firebase/storage';

setLogLevel('error');

const AUTHOR = 'author';
const ME = 'me';
const NEWBIE = 'newbie';
const OTHER = 'other';
const ADMIN = 'admin';
const SPOT = 'spot1';

const photoUrl = (uid: string, spotId: string, file = 'photo_0.jpg') =>
  `https://firebasestorage.googleapis.com/v0/b/demo-spotshare.appspot.com/o/spots%2F${uid}%2F${spotId}%2F${file}?alt=media&token=t`;
const photo = (uid: string, spotId: string, file?: string) => ({
  type: 'photo',
  url: photoUrl(uid, spotId, file),
});
const EXTERNAL_PHOTO = { type: 'photo', url: 'https://example.com/p.jpg' };
const VIDEO = {
  type: 'video',
  url: 'https://example.com/v.mp4',
  thumbnailUrl: 'https://example.com/t.jpg',
  durationMs: 8000,
};

// Ce que le formulaire envoie : le contenu et updatedAt, jamais un champ serveur.
const content = (uid: string, spotId: string, extra: object = {}) => ({
  title: 'Café du coin',
  description: 'Un café tranquille',
  category: 'cafe',
  address: '1 rue de Rivoli, Paris',
  location: new GeoPoint(48.8566, 2.3522),
  media: [photo(uid, spotId)],
  tags: ['calme'],
  updatedAt: serverTimestamp(),
  ...extra,
});
const newSpot = (uid: string, spotId: string, extra: object = {}) => ({
  ...content(uid, spotId),
  authorId: uid,
  createdAt: serverTimestamp(),
  ...extra,
});

let env: RulesTestEnvironment;

before(async () => {
  env = await initializeTestEnvironment({
    projectId: 'demo-spotshare',
    firestore: {
      rules: readFileSync(resolve(__dirname, '../../../firestore.rules'), 'utf8'),
    },
    storage: {
      rules: readFileSync(resolve(__dirname, '../../../storage.rules'), 'utf8'),
    },
  });
});

after(async () => {
  await env.cleanup();
});

beforeEach(async () => {
  await env.clearFirestore();
  await env.withSecurityRulesDisabled(async (ctx) => {
    const db = ctx.firestore();
    // Un spot publié : son contenu, une vidéo du seed et les champs posés par les Cloud Functions
    await setDoc(doc(db, 'spots', SPOT), {
      ...content(AUTHOR, SPOT),
      media: [photo(AUTHOR, SPOT), VIDEO],
      authorId: AUTHOR,
      createdAt: new Date(2026, 0, 1),
      updatedAt: new Date(2026, 0, 1),
      geohash: 'u09tvw0f6',
      averageRating: 4,
      ratingCount: 1,
      favoriteCount: 0,
    });
    await setDoc(doc(db, 'spots', SPOT, 'reviews', ME), {
      rating: 4,
      text: 'Super',
      createdAt: new Date(),
      updatedAt: new Date(),
    });
    await setDoc(doc(db, 'spots', SPOT, 'reviews', OTHER), {
      rating: 3,
      text: '',
      createdAt: new Date(),
      updatedAt: new Date(),
    });
    await setDoc(doc(db, 'spots', SPOT, 'reviews', ME, 'replies', 'r1'), {
      authorId: OTHER,
      text: 'Merci',
      createdAt: new Date(),
    });
  });
});

const asMe = () => env.authenticatedContext(ME).firestore();
const asAuthor = () => env.authenticatedContext(AUTHOR).firestore();
const asAdmin = (admin: unknown = true) =>
  env.authenticatedContext(ADMIN, { admin }).firestore();

describe('spots', () => {
  it('autorise la lecture à un utilisateur connecté', async () => {
    await assertSucceeds(getDoc(doc(asMe(), 'spots', SPOT)));
  });

  it('refuse la lecture à un visiteur', async () => {
    const db = env.unauthenticatedContext().firestore();
    await assertFails(getDoc(doc(db, 'spots', SPOT)));
  });
});

describe('spots : création', () => {
  const NEW = 'new';
  const create = (data: object, spotId = NEW) =>
    setDoc(doc(asMe(), 'spots', spotId), data);
  const photos = (count: number, spotId = NEW) =>
    Array.from({ length: count }, (_, i) => photo(ME, spotId, `photo_${i}.jpg`));
  const tags = (count: number) =>
    Array.from({ length: count }, (_, i) => `tag${i}`);

  it('autorise un spot valide', async () => {
    await assertSucceeds(create(newSpot(ME, NEW)));
  });

  it('autorise les bornes : titre de 3 ou 80, description vide, 10 photos, 10 tags', async () => {
    await assertSucceeds(create(newSpot(ME, NEW, { title: 'abc' })));
    const full = newSpot(ME, 'new2', {
      title: 'a'.repeat(80),
      description: '',
      media: photos(10, 'new2'),
      tags: [...tags(9), 'a'.repeat(24)],
    });
    await assertSucceeds(create(full, 'new2'));
  });

  it('refuse un visiteur', async () => {
    const db = env.unauthenticatedContext().firestore();
    await assertFails(setDoc(doc(db, 'spots', NEW), newSpot(ME, NEW)));
  });

  it('refuse un authorId qui est celui d\'un autre', async () => {
    await assertFails(create(newSpot(OTHER, NEW)));
    await assertFails(create(newSpot(ME, NEW, { authorId: OTHER })));
  });

  it('refuse un champ réservé aux Cloud Functions', async () => {
    for (const field of [
      'geohash',
      'averageRating',
      'ratingCount',
      'favoriteCount',
    ]) {
      await assertFails(create(newSpot(ME, NEW, { [field]: 0 })));
    }
  });

  it('refuse un champ manquant', async () => {
    for (const field of ['tags', 'address', 'media', 'updatedAt']) {
      const spot: Record<string, unknown> = newSpot(ME, NEW);
      delete spot[field];
      await assertFails(create(spot));
    }
  });

  it('refuse un titre de 2 ou 81 caractères, ou fait d\'espaces', async () => {
    for (const title of ['ab', 'a'.repeat(81), '      ']) {
      await assertFails(create(newSpot(ME, NEW, { title })));
    }
  });

  it('refuse une description de 2001 caractères', async () => {
    const description = 'a'.repeat(2001);
    await assertFails(create(newSpot(ME, NEW, { description })));
  });

  it('refuse une catégorie inconnue', async () => {
    await assertFails(create(newSpot(ME, NEW, { category: 'bar' })));
  });

  it('refuse une adresse vide ou de 201 caractères', async () => {
    for (const address of ['', '   ', 'a'.repeat(201)]) {
      await assertFails(create(newSpot(ME, NEW, { address })));
    }
  });

  it('refuse une position qui n\'est pas un geopoint', async () => {
    const location = { latitude: 48, longitude: 2 };
    await assertFails(create(newSpot(ME, NEW, { location })));
  });

  it('refuse 0 ou 11 médias', async () => {
    await assertFails(create(newSpot(ME, NEW, { media: [] })));
    await assertFails(create(newSpot(ME, NEW, { media: photos(11) })));
  });

  it('refuse un média qui n\'est pas une photo du dossier Storage de ce spot', async () => {
    for (const intruder of [
      EXTERNAL_PHOTO,
      photo(OTHER, NEW),
      photo(ME, 'another-spot'),
      photo(ME, NEW, 'avatar.jpg'),
      VIDEO,
      { ...photo(ME, NEW), extra: 1 },
    ]) {
      await assertFails(create(newSpot(ME, NEW, { media: [intruder] })));
    }
  });

  it('vérifie aussi le dixième média', async () => {
    const media = [...photos(9), EXTERNAL_PHOTO];
    await assertFails(create(newSpot(ME, NEW, { media })));
  });

  it('refuse 11 tags, un tag vide, trop long, en double, non textuel ou avec virgule', async () => {
    for (const bad of [
      tags(11),
      [''],
      ['a'.repeat(25)],
      ['calme', 'calme'],
      [42],
      [...tags(9), ''],
      ['calme,vue'],
      'calme',
    ]) {
      await assertFails(create(newSpot(ME, NEW, { tags: bad })));
    }
  });

  it('refuse un createdAt ou un updatedAt qui n\'est pas l\'heure serveur', async () => {
    await assertFails(create(newSpot(ME, NEW, { createdAt: new Date(0) })));
    await assertFails(create(newSpot(ME, NEW, { updatedAt: new Date(0) })));
  });

  it('refuse un id de spot qui détournerait le contrôle des URL', async () => {
    const id = 'a.*';
    const media = [photo(ME, 'another-spot')];
    await assertFails(create(newSpot(ME, id, { media }), id));
  });
});

describe('spots : édition', () => {
  const edit = (db: ReturnType<typeof asMe>, data: object) =>
    updateDoc(doc(db, 'spots', SPOT), data);
  const kept = [photo(AUTHOR, SPOT), VIDEO];
  const edited = (extra: object = {}) =>
    content(AUTHOR, SPOT, { media: kept, ...extra });

  it('autorise l\'auteur à modifier le contenu', async () => {
    const changes = { title: 'Nouveau titre', category: 'park', tags: [] };
    await assertSucceeds(edit(asAuthor(), edited(changes)));
  });

  it('garde un média déjà en ligne et accepte une nouvelle photo', async () => {
    const media = [VIDEO, photo(AUTHOR, SPOT, 'photo_1700_2.jpg')];
    await assertSucceeds(edit(asAuthor(), edited({ media })));
  });

  // Cas le plus coûteux à évaluer : il doit rester sous le plafond de 1000 expressions par requête.
  it('autorise 10 nouvelles photos et 10 tags', async () => {
    const media = Array.from({ length: 10 }, (_, i) =>
      photo(AUTHOR, SPOT, `photo_1700_${i}.jpg`),
    );
    const tags = Array.from({ length: 10 }, (_, i) => `tag${i}`);
    await assertSucceeds(edit(asAuthor(), edited({ media, tags })));
  });

  it('refuse un autre utilisateur, même administrateur', async () => {
    await assertFails(edit(asMe(), edited()));
    await assertFails(edit(asAdmin(), edited()));
  });

  it('refuse de changer l\'auteur, la date de création ou un champ serveur', async () => {
    for (const forged of [
      { authorId: ME },
      { createdAt: serverTimestamp() },
      { geohash: 'xxxxxxxxx' },
      { averageRating: 5 },
      { ratingCount: 100 },
      { favoriteCount: 100 },
    ]) {
      await assertFails(edit(asAuthor(), edited(forged)));
    }
  });

  it('refuse un contenu invalide', async () => {
    await assertFails(edit(asAuthor(), edited({ title: 'ab' })));
    await assertFails(edit(asAuthor(), edited({ media: [] })));
  });

  it('refuse d\'ajouter un média ni déjà en ligne ni photo du dossier', async () => {
    for (const intruder of [
      EXTERNAL_PHOTO,
      { ...VIDEO, url: 'https://example.com/other.mp4' },
      photo(ME, SPOT),
    ]) {
      const media = [...kept, intruder];
      await assertFails(edit(asAuthor(), edited({ media })));
    }
  });

  it('refuse une édition qui ne met pas updatedAt à l\'heure serveur', async () => {
    await assertFails(edit(asAuthor(), { title: 'Nouveau titre' }));
  });
});

describe('spots : suppression', () => {
  const remove = (db: ReturnType<typeof asMe>) =>
    deleteDoc(doc(db, 'spots', SPOT));

  it('autorise l\'auteur', async () => {
    await assertSucceeds(remove(asAuthor()));
  });

  it('autorise un administrateur', async () => {
    await assertSucceeds(remove(asAdmin()));
  });

  it('refuse un autre utilisateur ou un visiteur', async () => {
    await assertFails(remove(asMe()));
    await assertFails(remove(env.unauthenticatedContext().firestore()));
  });

  it('refuse un claim admin qui ne vaut pas true', async () => {
    for (const claim of [false, 'true', 1]) {
      await assertFails(remove(asAdmin(claim)));
    }
  });
});

describe('reviews', () => {
  const asNewbie = () => env.authenticatedContext(NEWBIE).firestore();
  const reviewRef = (db: ReturnType<typeof asMe>, uid: string) =>
    doc(db, 'spots', SPOT, 'reviews', uid);
  const review = (rating: number, text = '', extra: object = {}) => ({
    rating,
    text,
    createdAt: serverTimestamp(),
    updatedAt: serverTimestamp(),
    ...extra,
  });
  const edit = (rating: number, text: string, extra: object = {}) => ({
    rating,
    text,
    updatedAt: serverTimestamp(),
    ...extra,
  });

  it('autorise un premier avis 5★ sans message', async () => {
    await assertSucceeds(setDoc(reviewRef(asNewbie(), NEWBIE), review(5)));
  });

  it('autorise un avis 4★ avec un message de 500 caractères', async () => {
    await assertSucceeds(
      setDoc(reviewRef(asNewbie(), NEWBIE), review(4, 'a'.repeat(500))),
    );
  });

  it('refuse un message de 501 caractères', async () => {
    await assertFails(
      setDoc(reviewRef(asNewbie(), NEWBIE), review(4, 'a'.repeat(501))),
    );
  });

  it('refuse une note de 0, de 6 ou non entière', async () => {
    for (const v of [0, 6, 3.5]) {
      await assertFails(setDoc(reviewRef(asNewbie(), NEWBIE), review(v)));
    }
  });

  it('refuse un avis sous l\'uid d\'un autre', async () => {
    await assertFails(setDoc(reviewRef(asNewbie(), 'someone'), review(5)));
  });

  it('refuse à l\'auteur du spot un avis sur son propre spot', async () => {
    const db = env.authenticatedContext(AUTHOR).firestore();
    await assertFails(setDoc(reviewRef(db, AUTHOR), review(5)));
  });

  it('refuse un avis sur un spot inexistant', async () => {
    const ref = doc(asNewbie(), 'spots', 'ghost', 'reviews', NEWBIE);
    await assertFails(setDoc(ref, review(5)));
  });

  it('refuse une clé en trop ou un replyCount à la création', async () => {
    await assertFails(
      setDoc(reviewRef(asNewbie(), NEWBIE), review(5, '', { extra: 1 })),
    );
    await assertFails(
      setDoc(reviewRef(asNewbie(), NEWBIE), review(5, '', { replyCount: 0 })),
    );
  });

  it('autorise à modifier sa note et son message, y compris le vider', async () => {
    await assertSucceeds(updateDoc(reviewRef(asMe(), ME), edit(2, 'Bof')));
    await assertSucceeds(updateDoc(reviewRef(asMe(), ME), edit(2, '')));
  });

  it('autorise à modifier son avis quand replyCount existe déjà', async () => {
    await env.withSecurityRulesDisabled(async (ctx) => {
      await updateDoc(reviewRef(ctx.firestore(), ME), { replyCount: 2 });
    });
    await assertSucceeds(updateDoc(reviewRef(asMe(), ME), edit(1, 'Nul')));
  });

  it('refuse de modifier createdAt', async () => {
    await assertFails(
      updateDoc(reviewRef(asMe(), ME), edit(4, 'Super', { createdAt: serverTimestamp() })),
    );
  });

  it('refuse de modifier replyCount', async () => {
    await assertFails(updateDoc(reviewRef(asMe(), ME), edit(4, 'Super', { replyCount: 5 })));
    await env.withSecurityRulesDisabled(async (ctx) => {
      await updateDoc(reviewRef(ctx.firestore(), ME), { replyCount: 2 });
    });
    await assertFails(updateDoc(reviewRef(asMe(), ME), edit(4, 'Super', { replyCount: 9 })));
  });

  it('refuse un createdAt ou un updatedAt falsifié à la création', async () => {
    await assertFails(
      setDoc(reviewRef(asNewbie(), NEWBIE), { ...review(5), createdAt: new Date(0) }),
    );
    await assertFails(
      setDoc(reviewRef(asNewbie(), NEWBIE), { ...review(5), updatedAt: new Date(0) }),
    );
  });

  it('refuse un updatedAt falsifié à la modification', async () => {
    await assertFails(
      updateDoc(reviewRef(asMe(), ME), { ...edit(2, 'Bof'), updatedAt: new Date(0) }),
    );
  });

  it('refuse une note ou un message invalide à la modification', async () => {
    await assertFails(updateDoc(reviewRef(asMe(), ME), edit(6, 'x')));
    await assertFails(updateDoc(reviewRef(asMe(), ME), edit(3.5, 'x')));
    await assertFails(updateDoc(reviewRef(asMe(), ME), edit(4, 'a'.repeat(501))));
  });

  it('refuse une clé en trop à la modification', async () => {
    await assertFails(updateDoc(reviewRef(asMe(), ME), edit(4, 'Super', { extra: 1 })));
  });

  it('autorise la lecture à un connecté et la refuse à un visiteur', async () => {
    await assertSucceeds(getDoc(reviewRef(asMe(), ME)));
    const db = env.unauthenticatedContext().firestore();
    await assertFails(getDoc(reviewRef(db, ME)));
  });

  it('refuse de modifier l\'avis d\'un autre', async () => {
    await assertFails(updateDoc(reviewRef(asMe(), OTHER), edit(1, 'Nul')));
  });

  it('autorise à supprimer son avis', async () => {
    await assertSucceeds(deleteDoc(reviewRef(asMe(), ME)));
  });

  it('refuse de supprimer l\'avis d\'un autre', async () => {
    await assertFails(deleteDoc(reviewRef(asMe(), OTHER)));
  });
});

describe('replies', () => {
  const replies = (db: ReturnType<typeof asMe>, reviewId = ME, spotId = SPOT) =>
    collection(db, 'spots', spotId, 'reviews', reviewId, 'replies');
  const reply = (text: string, authorId = OTHER) => ({
    authorId,
    text,
    createdAt: serverTimestamp(),
  });
  const asOther = () => env.authenticatedContext(OTHER).firestore();
  const replyRef = (db: ReturnType<typeof asMe>, id: string) =>
    doc(db, 'spots', SPOT, 'reviews', ME, 'replies', id);

  it('autorise une réponse valide sous un avis avec message', async () => {
    await assertSucceeds(addDoc(replies(asOther()), reply('Merci')));
  });

  it('autorise la réponse de l\'auteur du spot', async () => {
    const db = env.authenticatedContext(AUTHOR).firestore();
    await assertSucceeds(addDoc(replies(db), reply('Content !', AUTHOR)));
  });

  it('refuse une réponse sous un avis sans message', async () => {
    await assertFails(addDoc(replies(asMe(), OTHER), reply('Hello', ME)));
  });

  it('refuse une réponse sous un avis inexistant', async () => {
    await assertFails(addDoc(replies(asOther(), 'ghost'), reply('Hello')));
  });

  it('refuse un texte vide, fait d\'espaces ou de 501 caractères', async () => {
    for (const t of ['', '   \n ', 'a'.repeat(501)]) {
      await assertFails(addDoc(replies(asOther()), reply(t)));
    }
  });

  it('refuse un authorId qui est celui d\'un autre', async () => {
    await assertFails(addDoc(replies(asOther()), reply('Hello', ME)));
  });

  it('refuse une clé en trop ou un createdAt falsifié', async () => {
    await assertFails(addDoc(replies(asOther()), { ...reply('Hi'), extra: 1 }));
    await assertFails(
      addDoc(replies(asOther()), { ...reply('Hi'), createdAt: new Date(0) }),
    );
  });

  it('autorise la lecture à un connecté et la refuse à un visiteur', async () => {
    await assertSucceeds(getDoc(replyRef(asMe(), 'r1')));
    const db = env.unauthenticatedContext().firestore();
    await assertFails(getDoc(replyRef(db, 'r1')));
  });

  it('refuse toute modification', async () => {
    await assertFails(updateDoc(replyRef(asOther(), 'r1'), { text: 'Edit' }));
  });

  it('autorise à supprimer sa réponse', async () => {
    await assertSucceeds(deleteDoc(replyRef(asOther(), 'r1')));
  });

  it('refuse de supprimer la réponse d\'un autre', async () => {
    await assertFails(deleteDoc(replyRef(asMe(), 'r1')));
  });
});

describe('favorites', () => {
  const favoriteRef = (db: ReturnType<typeof asMe>, uid: string, spotId = SPOT) =>
    doc(db, 'spots', spotId, 'favorites', uid);
  const favorite = (extra: object = {}, uid = ME) => ({ createdAt: serverTimestamp(), uid, ...extra });
  const myFavorites = (db: ReturnType<typeof asMe>, uid = ME) =>
    query(collectionGroup(db, 'favorites'), where('uid', '==', uid), orderBy('createdAt', 'desc'));

  it('autorise à mettre un spot en favori, à le relire et à le retirer', async () => {
    await assertSucceeds(setDoc(favoriteRef(asMe(), ME), favorite()));
    await assertSucceeds(getDoc(favoriteRef(asMe(), ME)));
    await assertSucceeds(deleteDoc(favoriteRef(asMe(), ME)));
  });

  it('refuse le favori d\'un autre, en lecture comme en écriture', async () => {
    await assertFails(setDoc(favoriteRef(asMe(), OTHER), favorite({}, OTHER)));
    await assertFails(getDoc(favoriteRef(asMe(), OTHER)));
    await assertFails(deleteDoc(favoriteRef(asMe(), OTHER)));
  });

  it('refuse un visiteur, un spot inexistant, une clé en trop ou une date falsifiée', async () => {
    const visitor = env.unauthenticatedContext().firestore();
    await assertFails(setDoc(favoriteRef(visitor, ME), favorite()));
    await assertFails(setDoc(favoriteRef(asMe(), ME, 'ghost'), favorite()));
    await assertFails(setDoc(favoriteRef(asMe(), ME), favorite({ extra: 1 })));
    await assertFails(setDoc(favoriteRef(asMe(), ME), { createdAt: new Date(0), uid: ME }));
  });

  it('refuse un favori sans uid ou dont le uid n\'est pas le mien', async () => {
    await assertFails(setDoc(favoriteRef(asMe(), ME), { createdAt: serverTimestamp() }));
    await assertFails(setDoc(favoriteRef(asMe(), ME), favorite({}, OTHER)));
  });

  it('autorise à lister mes favoris, tous spots confondus, et pas ceux des autres', async () => {
    await assertSucceeds(setDoc(favoriteRef(asMe(), ME), favorite()));
    await assertSucceeds(getDocs(myFavorites(asMe())));
    await assertFails(getDocs(myFavorites(asMe(), OTHER)));
    await assertFails(getDocs(collectionGroup(asMe(), 'favorites')));
  });
});

describe('reviews : points forts et photos', () => {
  const asNewbie = () => env.authenticatedContext(NEWBIE).firestore();
  const reviewRef = (db: ReturnType<typeof asMe>, uid: string) =>
    doc(db, 'spots', SPOT, 'reviews', uid);
  const reviewPhoto = (uid: string, file = 'photo_1700_0.jpg', spotId = SPOT) => ({
    url: `https://firebasestorage.googleapis.com/v0/b/demo-spotshare.appspot.com/o/review_photos%2F${spotId}%2F${uid}%2F${file}?alt=media&token=t`,
  });
  const review = (extra: object) => ({
    rating: 5,
    text: '',
    createdAt: serverTimestamp(),
    updatedAt: serverTimestamp(),
    ...extra,
  });

  it('autorise 6 points forts connus et 4 photos de son dossier', async () => {
    const photos = [0, 1, 2, 3].map((n) => reviewPhoto(NEWBIE, `photo_1700_${n}.jpg`));
    const highlights = ['calm', 'welcome', 'goodValue', 'terrace', 'goodCoffee', 'workFriendly'];
    await assertSucceeds(setDoc(reviewRef(asNewbie(), NEWBIE), review({ highlights, photos })));
  });

  it('refuse un point fort inconnu, en double, ou plus de 6', async () => {
    for (const highlights of [
      ['calm', 'nope'],
      ['calm', 'calm'],
      ['calm', 'welcome', 'goodValue', 'terrace', 'goodCoffee', 'workFriendly', 'view'],
      'calm',
    ]) {
      await assertFails(setDoc(reviewRef(asNewbie(), NEWBIE), review({ highlights })));
    }
  });

  it('refuse 5 photos, une photo externe, d\'un autre auteur ou d\'un autre spot', async () => {
    const five = [0, 1, 2, 3, 4].map((n) => reviewPhoto(NEWBIE, `photo_1700_${n}.jpg`));
    for (const photos of [
      five,
      [{ url: 'https://example.com/p.jpg' }],
      [reviewPhoto(OTHER)],
      [reviewPhoto(NEWBIE, 'photo_0.jpg', 'other-spot')],
      [{ ...reviewPhoto(NEWBIE), extra: 1 }],
    ]) {
      await assertFails(setDoc(reviewRef(asNewbie(), NEWBIE), review({ photos })));
    }
  });

  it('autorise à ajouter points forts et photos en modifiant son avis', async () => {
    await assertSucceeds(
      updateDoc(reviewRef(asMe(), ME), {
        rating: 5,
        text: 'Encore mieux',
        highlights: ['view'],
        photos: [reviewPhoto(ME)],
        updatedAt: serverTimestamp(),
      }),
    );
  });
});

describe('storage : photos des avis', () => {
  const JPEG = { contentType: 'image/jpeg' };
  const MINE = `review_photos/${SPOT}/${ME}/photo_1700_0.jpg`;
  const bytes = (size = 8) => new Uint8Array(size);
  const mine = (path = MINE) => ref(env.authenticatedContext(ME).storage(), path);

  beforeEach(async () => {
    await env.clearStorage();
  });

  it('autorise l\'auteur à envoyer une photo dans son dossier', async () => {
    await assertSucceeds(uploadBytes(mine(), bytes(), JPEG));
  });

  it('refuse le dossier d\'un autre, un nom non conforme, un autre type, 10 Mo', async () => {
    await assertFails(uploadBytes(mine(`review_photos/${SPOT}/${OTHER}/photo_0.jpg`), bytes(), JPEG));
    await assertFails(uploadBytes(mine(`review_photos/${SPOT}/${ME}/avatar.jpg`), bytes(), JPEG));
    await assertFails(uploadBytes(mine(), bytes(), { contentType: 'application/pdf' }));
    await assertFails(uploadBytes(mine(), bytes(10 * 1024 * 1024), JPEG));
  });

  it('autorise la lecture à un connecté, refuse la suppression', async () => {
    await env.withSecurityRulesDisabled(async (ctx) => {
      await uploadBytes(ref(ctx.storage(), MINE), bytes(), JPEG);
    });
    await assertSucceeds(getMetadata(ref(env.authenticatedContext(OTHER).storage(), MINE)));
    await assertFails(deleteObject(mine()));
  });
});

describe('users : profil et nom d\'utilisateur', () => {
  const profile = (extra: object = {}) => ({
    displayName: 'Camille',
    bio: '',
    username: 'camille.spots',
    avatarUrl: null,
    favoriteCategories: ['cafe', 'park'],
    updatedAt: serverTimestamp(),
    ...extra,
  });
  // Ce que fait l'app : réservation du nom et profil dans la même écriture.
  const create = (db: ReturnType<typeof asMe>, uid: string, data = profile()) => {
    const batch = writeBatch(db);
    batch.set(doc(db, 'usernames', data.username as string), { uid });
    batch.set(doc(db, 'users', uid), data);
    return batch.commit();
  };

  it('crée le profil et réserve le nom d\'utilisateur ensemble', async () => {
    await assertSucceeds(create(asMe(), ME));
  });

  it('refuse un profil sans réservation, ou une réservation sans profil', async () => {
    await assertFails(setDoc(doc(asMe(), 'users', ME), profile()));
    await assertFails(setDoc(doc(asMe(), 'usernames', 'camille.spots'), { uid: ME }));
  });

  it('refuse un nom déjà pris', async () => {
    await create(env.authenticatedContext(OTHER).firestore(), OTHER);
    await assertFails(create(asMe(), ME));
  });

  it('refuse un nom mal formé ou une réservation au nom d\'un autre', async () => {
    await assertFails(create(asMe(), ME, profile({ username: 'Camille' })));
    await assertFails(create(asMe(), ME, profile({ username: 'ab' })));
    const db = asMe();
    const batch = writeBatch(db);
    batch.set(doc(db, 'usernames', 'camille.spots'), { uid: OTHER });
    batch.set(doc(db, 'users', ME), profile());
    await assertFails(batch.commit());
  });

  it('refuse un goût inconnu ou plus de 6 goûts', async () => {
    await assertFails(create(asMe(), ME, profile({ favoriteCategories: ['bar'] })));
    await assertFails(
      create(asMe(), ME, profile({ favoriteCategories: Array(7).fill('cafe') })),
    );
  });

  it('met à jour les goûts mais jamais le nom d\'utilisateur', async () => {
    await create(asMe(), ME);
    await assertSucceeds(
      updateDoc(doc(asMe(), 'users', ME), {
        favoriteCategories: ['viewpoint'],
        updatedAt: serverTimestamp(),
      }),
    );
    await assertFails(
      updateDoc(doc(asMe(), 'users', ME), {
        username: 'autre.nom',
        updatedAt: serverTimestamp(),
      }),
    );
  });

  it('ne permet ni de modifier ni de libérer une réservation', async () => {
    await create(asMe(), ME);
    await assertFails(setDoc(doc(asMe(), 'usernames', 'camille.spots'), { uid: ME }));
    await assertFails(deleteDoc(doc(asMe(), 'usernames', 'camille.spots')));
  });

  it('laisse un connecté vérifier qu\'un nom est pris, pas un visiteur', async () => {
    await assertSucceeds(getDoc(doc(asMe(), 'usernames', 'camille.spots')));
    await assertFails(
      getDoc(doc(env.unauthenticatedContext().firestore(), 'usernames', 'camille.spots')),
    );
  });
});

describe('storage : photos des spots', () => {
  const JPEG = { contentType: 'image/jpeg' };
  const MINE = `spots/${ME}/${SPOT}/photo_0.jpg`;
  const bytes = (size = 8) => new Uint8Array(size);
  const mine = (path = MINE) => ref(env.authenticatedContext(ME).storage(), path);

  beforeEach(async () => {
    await env.clearStorage();
  });

  it('autorise l\'auteur à envoyer une photo dans son dossier, puis à la remplacer', async () => {
    await assertSucceeds(uploadBytes(mine(), bytes(), JPEG));
    await assertSucceeds(uploadBytes(mine(), bytes(16), JPEG));
  });

  it('autorise le nom horodaté d\'une photo ajoutée à l\'édition', async () => {
    const added = mine(`spots/${ME}/${SPOT}/photo_1700_1.png`);
    await assertSucceeds(uploadBytes(added, bytes(), { contentType: 'image/png' }));
  });

  it('refuse le dossier d\'un autre et un visiteur', async () => {
    const theirs = mine(`spots/${OTHER}/${SPOT}/photo_0.jpg`);
    await assertFails(uploadBytes(theirs, bytes(), JPEG));
    const visitor = ref(env.unauthenticatedContext().storage(), MINE);
    await assertFails(uploadBytes(visitor, bytes(), JPEG));
  });

  it('refuse un nom de fichier non conforme', async () => {
    for (const name of ['avatar.jpg', 'photo_0.gif', 'photo_.jpg', 'photo_0.jpg.exe']) {
      const file = mine(`spots/${ME}/${SPOT}/${name}`);
      await assertFails(uploadBytes(file, bytes(), JPEG));
    }
  });

  it('refuse un fichier qui n\'est pas une image', async () => {
    const pdf = { contentType: 'application/pdf' };
    await assertFails(uploadBytes(mine(), bytes(), pdf));
  });

  it('refuse un fichier de 10 Mo', async () => {
    await assertFails(uploadBytes(mine(), bytes(10 * 1024 * 1024), JPEG));
  });

  it('autorise la lecture à un connecté, la refuse à un visiteur, refuse la suppression', async () => {
    await env.withSecurityRulesDisabled(async (ctx) => {
      await uploadBytes(ref(ctx.storage(), MINE), bytes(), JPEG);
    });
    const other = ref(env.authenticatedContext(OTHER).storage(), MINE);
    await assertSucceeds(getMetadata(other));
    const visitor = ref(env.unauthenticatedContext().storage(), MINE);
    await assertFails(getMetadata(visitor));
    await assertFails(deleteObject(mine()));
  });
});
