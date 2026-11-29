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
  deleteDoc,
  doc,
  getDoc,
  serverTimestamp,
  setDoc,
  setLogLevel,
  updateDoc,
} from 'firebase/firestore';

setLogLevel('error');

const AUTHOR = 'author';
const ME = 'me';
const NEWBIE = 'newbie';
const OTHER = 'other';
const SPOT = 'spot1';

let env: RulesTestEnvironment;

before(async () => {
  env = await initializeTestEnvironment({
    projectId: 'demo-spotshare',
    firestore: {
      rules: readFileSync(resolve(__dirname, '../../../firestore.rules'), 'utf8'),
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
    await setDoc(doc(db, 'spots', SPOT), { title: 'Café', authorId: AUTHOR });
    await setDoc(doc(db, 'spots', SPOT, 'comments', 'mine'), {
      authorId: ME,
      text: 'Super',
      createdAt: new Date(),
    });
    await setDoc(doc(db, 'spots', SPOT, 'comments', 'theirs'), {
      authorId: OTHER,
      text: 'Bof',
      createdAt: new Date(),
    });
    await setDoc(doc(db, 'spots', SPOT, 'ratings', ME), {
      value: 4,
      updatedAt: new Date(),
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
const ratingRef = (db: ReturnType<typeof asMe>, uid: string) =>
  doc(db, 'spots', SPOT, 'ratings', uid);
const comments = (db: ReturnType<typeof asMe>) =>
  collection(db, 'spots', SPOT, 'comments');
const comment = (text: string, authorId = ME) => ({
  authorId,
  text,
  createdAt: serverTimestamp(),
});

describe('spots', () => {
  it('autorise la lecture à un utilisateur connecté', async () => {
    await assertSucceeds(getDoc(doc(asMe(), 'spots', SPOT)));
  });

  it('refuse la lecture à un visiteur', async () => {
    const db = env.unauthenticatedContext().firestore();
    await assertFails(getDoc(doc(db, 'spots', SPOT)));
  });

  it('refuse toute écriture, même par son auteur', async () => {
    const db = env.authenticatedContext(AUTHOR).firestore();
    await assertFails(setDoc(doc(db, 'spots', 'new'), { title: 'X' }));
    await assertFails(updateDoc(doc(db, 'spots', SPOT), { title: 'Y' }));
    await assertFails(deleteDoc(doc(db, 'spots', SPOT)));
  });
});

describe('ratings', () => {
  const rating = (value: number, extra: object = {}) => ({
    value,
    updatedAt: serverTimestamp(),
    ...extra,
  });

  const asNewbie = () => env.authenticatedContext(NEWBIE).firestore();

  it('autorise une première note de 5', async () => {
    await assertSucceeds(setDoc(ratingRef(asNewbie(), NEWBIE), rating(5)));
  });

  it('autorise à modifier sa note existante', async () => {
    await assertSucceeds(setDoc(ratingRef(asMe(), ME), rating(2)));
  });

  it('refuse une note de 0 ou de 6 (création et modification)', async () => {
    for (const v of [0, 6]) {
      await assertFails(setDoc(ratingRef(asNewbie(), NEWBIE), rating(v)));
      await assertFails(setDoc(ratingRef(asMe(), ME), rating(v)));
    }
  });

  it('refuse une note non entière (création et modification)', async () => {
    await assertFails(setDoc(ratingRef(asNewbie(), NEWBIE), rating(3.5)));
    await assertFails(setDoc(ratingRef(asMe(), ME), rating(3.5)));
  });

  it('refuse une clé en trop (création et modification)', async () => {
    const extra = rating(5, { extra: 1 });
    await assertFails(setDoc(ratingRef(asNewbie(), NEWBIE), extra));
    await assertFails(setDoc(ratingRef(asMe(), ME), extra));
  });

  it('refuse de noter un spot inexistant', async () => {
    const ref = doc(asNewbie(), 'spots', 'ghost', 'ratings', NEWBIE);
    await assertFails(setDoc(ref, rating(5)));
  });

  it('refuse de noter sous le document d\'un autre utilisateur', async () => {
    await assertFails(setDoc(ratingRef(asMe(), OTHER), rating(5)));
  });

  it('refuse un updatedAt qui n\'est pas l\'heure serveur', async () => {
    await assertFails(
      setDoc(ratingRef(asMe(), ME), { value: 5, updatedAt: new Date(0) }),
    );
  });

  it('refuse à l\'auteur de noter son propre spot', async () => {
    const db = env.authenticatedContext(AUTHOR).firestore();
    await assertFails(setDoc(ratingRef(db, AUTHOR), rating(5)));
  });

  it('refuse la suppression d\'une note', async () => {
    await assertFails(deleteDoc(ratingRef(asMe(), ME)));
  });
});

describe('comments', () => {
  it('autorise un commentaire valide', async () => {
    await assertSucceeds(addDoc(comments(asMe()), comment('Génial !')));
  });

  it('autorise un commentaire de 500 caractères', async () => {
    await assertSucceeds(addDoc(comments(asMe()), comment('a'.repeat(500))));
  });

  it('refuse un commentaire sur un spot inexistant', async () => {
    const ref = collection(asMe(), 'spots', 'ghost', 'comments');
    await assertFails(addDoc(ref, comment('Hello')));
  });

  it('refuse un authorId qui est celui d\'un autre', async () => {
    await assertFails(addDoc(comments(asMe()), comment('Hello', OTHER)));
  });

  it('refuse un texte vide ou fait seulement d\'espaces', async () => {
    await assertFails(addDoc(comments(asMe()), comment('')));
    await assertFails(addDoc(comments(asMe()), comment('   \n ')));
  });

  it('refuse un texte de 501 caractères', async () => {
    await assertFails(addDoc(comments(asMe()), comment('a'.repeat(501))));
  });

  it('refuse une clé en trop ou un createdAt falsifié', async () => {
    await assertFails(
      addDoc(comments(asMe()), { ...comment('Hello'), extra: 1 }),
    );
    await assertFails(
      addDoc(comments(asMe()), {
        authorId: ME,
        text: 'Hello',
        createdAt: new Date(0),
      }),
    );
  });

  it('refuse toute modification', async () => {
    await assertFails(
      updateDoc(doc(asMe(), 'spots', SPOT, 'comments', 'mine'), { text: 'Edit' }),
    );
  });

  it('autorise à supprimer son commentaire', async () => {
    await assertSucceeds(deleteDoc(doc(asMe(), 'spots', SPOT, 'comments', 'mine')));
  });

  it('refuse de supprimer le commentaire d\'un autre', async () => {
    await assertFails(
      deleteDoc(doc(asMe(), 'spots', SPOT, 'comments', 'theirs')),
    );
  });

  it('autorise la lecture à un connecté et la refuse à un visiteur', async () => {
    await assertSucceeds(getDoc(doc(asMe(), 'spots', SPOT, 'comments', 'mine')));
    const db = env.unauthenticatedContext().firestore();
    await assertFails(getDoc(doc(db, 'spots', SPOT, 'comments', 'mine')));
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
  it('refuse lecture et écriture tant que leurs règles ne sont pas écrites', async () => {
    const ref = doc(asMe(), 'spots', SPOT, 'favorites', ME);
    await assertFails(getDoc(ref));
    await assertFails(setDoc(ref, { createdAt: serverTimestamp() }));
  });
});
