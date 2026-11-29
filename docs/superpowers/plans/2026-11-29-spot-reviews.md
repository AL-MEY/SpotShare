# Avis (note + message) et réponses — plan d'implémentation

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal :** remplacer les notes et commentaires séparés de la fiche Spot par des **avis** (note obligatoire + message facultatif, un par personne) avec un fil de **réponses** d'un niveau, côté app, règles, Functions et seed.

**Architecture :** la nouvelle pile (domaine → data → providers → widgets) est construite **à côté** de l'ancienne (`ratings` / `comments`), puis la fiche bascule dessus, puis l'ancien code est supprimé. Chaque commit compile et passe les tests. Les compteurs (`averageRating`, `ratingCount`, `replyCount`) ne sont écrits que par des Cloud Functions ; la cascade de suppression des réponses aussi.

**Tech Stack :** Flutter 3.47.9 (`fvm`), Riverpod 3 sans codegen, slang, theme_tailor, cloud_firestore, fake_cloud_firestore, mocktail. Functions : Node 22, TypeScript, firebase-functions v2, firebase-admin. Aucun nouveau package.

**Spec :** [docs/superpowers/specs/2026-11-29-spot-reviews-design.md](../specs/2026-11-29-spot-reviews-design.md), à lire avant de commencer ; ce plan s'appuie dessus et ne la recopie pas.

## Global Constraints

- Branche `feat/spot-detail` (PR #3 ouverte). Commandes Flutter/Dart via `fvm`.
- Chaque commit : `fvm flutter analyze` → « No issues found! », `fvm flutter test` vert, `fvm dart format` propre ; pour `functions/` : `npm run build && npm test` vert. Conventional Commits en anglais, sans co-auteur IA.
- **Commits séparés** (exigence de Mathis) : chaque étape « Commit » est un commit distinct, une couche ou une préoccupation par commit ; ne jamais en fusionner deux.
- Domaine en Dart pur (aucun import Flutter, Firebase ni `data/`). La feature `spot` ne lit que `currentUserIdProvider` dans `auth_providers.dart`.
- Aucun texte visible en dur : clés slang dans `lib/i18n/fr.i18n.yaml` **et** `en.i18n.yaml`, puis `./scripts/generate_theme_and_i18n.sh`. Aucun style en dur : `context.appTheme`.
- `build()` ≤ 80 lignes, un widget par fichier, `const` partout, pas de `setState` pour l'état métier (déplier un fil ou passer en mode édition = état d'affichage local, toléré).
- Commentaires de code : uniquement là où c'est essentiel, une ligne, en français.
- Erreur d'action : `showErrorBottomSheet` depuis un `ref.listen` ; erreur de chargement : dans la page (`failure.message(t)`).
- Valeurs de la spec : note entière 1–5 obligatoire ; message d'avis 0–500 après trim ; réponse 1–500 après trim ; un avis par uid ; pages de 20 avis et de 20 réponses ; avis du plus récent au plus ancien (`createdAt`), réponses du plus ancien au plus récent.
- Tests : jamais de vrai Firebase ; noms en français ; `test/` reproduit `lib/`.
- Doc alignée : chaque tâche qui rend une doc inexacte a son commit `docs(...)` (au plus tard à la tâche 16).

## Review Focus

1. **Message très long sans espaces** (avis ou réponse de 500 caractères d'un seul mot, écran de 320 px) : retour à la ligne, jamais d'overflow. Testé aux tâches 9 et 10.
2. **Auteur d'avis ou de réponse sans profil** (`users/{uid}` absent) : « Auteur inconnu » et avatar générique. Testé aux tâches 9 et 10.
3. **Double tap rapide sur Publier ou Envoyer** : une seule écriture, le bouton est désactivé pendant l'envoi. Testé aux tâches 8 et 10.
4. **Avis supprimé depuis un autre appareil pendant que son fil est ouvert** (la liste émet sans lui) : la tuile disparaît, aucun crash ni fil orphelin affiché. Testé à la tâche 9.
5. **Étoiles changées plusieurs fois avant Publier** (3 puis 5) : la note envoyée est la dernière choisie (5). Testé à la tâche 8.

---

## Structure des fichiers

```
lib/features/spot/
  domain/entities/        spot_review.dart, review_reply.dart            (tâche 1)
  domain/repositories/    review_repository.dart                          (tâche 1)
  domain/usecases/        save_review, delete_review, add_reply, delete_reply (tâche 1)
  data/models/            review_dto.dart, review_reply_dto.dart          (tâche 2)
  data/mappers/           review_mapper.dart, review_reply_mapper.dart    (tâche 2)
  data/datasources/       review_remote_data_source.dart                  (tâche 2)
  data/repositories/      firebase_review_repository.dart                 (tâche 2)
  presentation/providers/ spot_providers.dart (ajouts), review_page.dart  (tâche 7)
  presentation/widgets/   review_editor, review_body, my_review_card,
                          review_tile, review_list, reviews_title,
                          reply_thread, reply_tile, reply_composer,
                          delete_review_dialog, delete_reply_dialog       (tâches 8 à 11)
functions/src/            aggregates.ts, replies.ts, index.ts             (tâches 4 et 5)
functions/scripts/        seed.ts, seed_data.ts                           (tâche 6)
firestore.rules, functions/test/rules.test.ts                            (tâches 3 et 13)
test/helpers/             fake_review_repository.dart, spot_fixtures.dart (tâche 1)
```

---

### Task 1 : Domaine des avis et fake de test

**Files :**
- Create : `lib/features/spot/domain/entities/{spot_review,review_reply}.dart`, `lib/features/spot/domain/repositories/review_repository.dart`, `lib/features/spot/domain/usecases/{save_review,delete_review,add_reply,delete_reply}.dart`, `test/helpers/fake_review_repository.dart`
- Modify : `test/helpers/spot_fixtures.dart` (ajout de `buildReview`, `buildReply`)
- Test : `test/features/spot/domain/entities/spot_review_test.dart`, `test/features/spot/domain/usecases/{save_review,add_reply,delete_review,delete_reply}_test.dart`

**Interfaces :**
- Consumes : `Rating` (`domain/entities/rating.dart`, inchangé).
- Produces :
  - `class SpotReview { const SpotReview({required String authorId, required Rating rating, required String text, required DateTime createdAt, required DateTime updatedAt, int replyCount = 0}); static const maxLength = 500; bool get hasText; bool get isEdited; }` avec `==`/`hashCode` sur tous les champs. `hasText` = `text.isNotEmpty` ; `isEdited` = `updatedAt.isAfter(createdAt)`.
  - `class ReviewReply { const ReviewReply({required String id, required String authorId, required String text, required DateTime createdAt}); static const maxLength = 500; }` avec `==`/`hashCode`.
  - `abstract interface class ReviewRepository` :
    - `Stream<List<SpotReview>> watchReviews(String spotId, {required int limit})`
    - `Stream<SpotReview?> watchMyReview({required String spotId, required String userId})`
    - `Future<void> saveReview({required String spotId, required String userId, required Rating rating, required String text, required bool isNew})`
    - `Future<void> deleteReview({required String spotId, required String userId})`
    - `Stream<List<ReviewReply>> watchReplies({required String spotId, required String reviewId, required int limit})`
    - `Future<void> addReply({required String spotId, required String reviewId, required String authorId, required String text})`
    - `Future<void> deleteReply({required String spotId, required String reviewId, required String replyId})`
  - Use cases appelables (`call`), mêmes paramètres nommés que la méthode du repository : `SaveReview` (trime `text`), `DeleteReview`, `AddReply` (trime `text`), `DeleteReply`.
  - `FakeReviewRepository implements ReviewRepository` : calqué sur `FakeCommentRepository` (`failure`, `requestedLimits`, émission tronquée à la limite, `emit(List<SpotReview>)`, `emitMyReview(SpotReview?)`, `emitReplies(String reviewId, List<ReviewReply>)`, journaux `saved` (liste de records `({int rating, String text, bool isNew})`, `rating` = `Rating.value`), `deletedReviews`, `addedReplies` (records `({String reviewId, String text})`), `deletedReplies`), `Completer<void>? gate` (si non nul, chaque écriture l'attend avant de journaliser : sert aux tests de double tap), `dispose()`.
  - `buildReview({String authorId = 'other', int rating = 4, String text = 'Super endroit', DateTime? createdAt, DateTime? updatedAt, int replyCount = 0})` (dates par défaut identiques : `DateTime(2026, 11, 1)`) et `buildReply({String id = 'r1', String authorId = 'other', String text = 'Merci !', DateTime? createdAt})`.

- [ ] **Step 1 : tests qui échouent**
  - `spot_review_test.dart` : `isEdited` faux si `updatedAt == createdAt`, vrai si `updatedAt` est après ; `hasText` faux pour `''`.
  - `save_review_test.dart` : `'  Top  '` est transmis `'Top'` avec `rating` et `isNew` inchangés ; `'   '` est transmis `''` (avis sans message accepté).
  - `add_reply_test.dart` : `'  Oui  '` est transmis `'Oui'`.
  - `delete_review_test.dart` / `delete_reply_test.dart` : délèguent avec les bons ids.
- [ ] **Step 2 :** `fvm flutter test test/features/spot/domain` → échec de compilation (types absents).
- [ ] **Step 3 :** implémenter entités, contrat, use cases, fake et fixtures.
- [ ] **Step 4 :** `fvm flutter test test/features/spot/domain` → PASS ; `fvm flutter analyze` propre.
- [ ] **Step 5 : Commits**
  - `git commit -m "feat(spot): add review and reply domain"` (entités, contrat, use cases, leurs tests)
  - `git commit -m "test(spot): add review repository fake and fixtures"` (fake + fixtures)

### Task 2 : Data — avis et réponses dans Firestore

**Files :**
- Create : `lib/features/spot/data/models/{review_dto,review_reply_dto}.dart`, `lib/features/spot/data/mappers/{review_mapper,review_reply_mapper}.dart`, `lib/features/spot/data/datasources/review_remote_data_source.dart`, `lib/features/spot/data/repositories/firebase_review_repository.dart`
- Test : miroirs sous `test/features/spot/data/…` (`review_dto_test`, `review_mapper_test`, `review_reply_mapper_test`, `review_remote_data_source_test`, `firebase_review_repository_test`)

**Interfaces :**
- Consumes : tâche 1 ; `failureFrom` (`core/error/firebase_failure.dart`).
- Produces :
  - `ReviewDto.fromFirestore(DocumentSnapshot<Map<String, dynamic>>)` : `authorId` = id du document, `int? rating`, `String text` (`''` si absent), `createdAt`, `updatedAt`, `int replyCount` (0 si absent). Écriture locale pas encore confirmée : un **même** `DateTime.now()` pour les timestamps absents, sinon l'avis clignoterait en « modifié ».
  - `ReviewReplyDto.fromFirestore(...)` : `id`, `String? authorId`, `String? text`, `createdAt` (même repli).
  - `extension … on ReviewDto { SpotReview? toEntity(); }` : `null` si `rating` absent ou hors 1–5. `extension … on ReviewReplyDto { ReviewReply? toEntity(); }` : `null` si `authorId` ou `text` absent ou vide.
  - `ReviewRemoteDataSource(FirebaseFirestore)` :
    - `watchReviews(spotId, limit)` : `spots/$spotId/reviews` trié par `createdAt` décroissant, limité ;
    - `watchReview(spotId, userId)` ;
    - `createReview(spotId, userId, rating, text)` : `set` de `rating`, `text`, `createdAt` et `updatedAt` en `serverTimestamp` ;
    - `updateReview(spotId, userId, rating, text)` : `update` de `rating`, `text` et `updatedAt` seulement ;
    - `deleteReview` ;
    - `watchReplies(spotId, reviewId, limit)` : trié par `createdAt` croissant, limité ;
    - `addReply` : `add` de `authorId`, `text`, `createdAt` ;
    - `deleteReply`.
  - `FirebaseReviewRepository(ReviewRemoteDataSource) implements ReviewRepository` : convertit en entités (en **écartant** les `null`) et chaque erreur via `failureFrom`. `saveReview` appelle `createReview` si `isNew`, sinon `updateReview`.

- [ ] **Step 1 : tests qui échouent**
  - DTO : un document sans `text` donne `''`, sans `replyCount` donne 0, sans timestamps donne `createdAt == updatedAt`.
  - Mapper : `rating` 0, 6 ou absent → `null` ; réponse sans texte → `null`.
  - Datasource (fake_cloud_firestore) :
    - `createReview` puis `updateReview` : `createdAt` est conservé, `rating` et `text` sont changés ;
    - `watchReviews` est trié par date décroissante et limité ;
    - `watchReplies` est trié par date croissante ;
    - `addReply` puis `deleteReply` fonctionnent.
  - Repository :
    - un avis mal formé dans le flux est ignoré, sans erreur ;
    - `saveReview(isNew: false)` n'écrit pas `createdAt` ;
    - une exception Firestore devient une `Failure`.
- [ ] **Step 2 :** `fvm flutter test test/features/spot/data` → échec.
- [ ] **Step 3 :** implémenter (calqué sur les fichiers `comment_*` existants).
- [ ] **Step 4 :** tests → PASS ; analyze propre.
- [ ] **Step 5 : Commit** `git commit -m "feat(spot): read and write reviews and replies in firestore"`

### Task 3 : Règles Firestore des avis et réponses

**Files :**
- Modify : `firestore.rules` (ajout des blocs `reviews` et `replies` ; `ratings` et `comments` **restent** jusqu'à la tâche 13)
- Test : `functions/test/rules.test.ts` (nouveaux `describe('reviews')` et `describe('replies')`, fixtures ajoutées dans `beforeEach` : un avis `ME` avec message, un avis `OTHER` sans message, une réponse de `OTHER` sous l'avis de `ME`)

**Interfaces :** règles exactement comme la spec §5 « Règles Firestore ».

- [ ] **Step 1 : tests qui échouent** (chaque `it` en français) :
  - `reviews` :
    - autorise un premier avis 5★ sans message ;
    - autorise un avis 4★ avec un message de 500 caractères ;
    - refuse un message de 501 caractères ;
    - refuse une note de 0, de 6 ou non entière ;
    - refuse un avis sous l'uid d'un autre ;
    - refuse à l'auteur du spot un avis sur son propre spot ;
    - refuse un avis sur un spot inexistant ;
    - refuse une clé en trop ou un `replyCount` à la création ;
    - autorise à modifier sa note et son message (`createdAt` inchangé, y compris vider le message) ;
    - refuse de modifier `createdAt` ;
    - refuse de modifier `replyCount` ;
    - autorise à supprimer son avis ;
    - refuse de supprimer l'avis d'un autre.
  - `replies` :
    - autorise une réponse valide sous un avis avec message, y compris de la part de l'auteur du spot ;
    - refuse une réponse sous un avis sans message ;
    - refuse une réponse sous un avis inexistant ;
    - refuse un texte vide ou fait d'espaces, ou de 501 caractères ;
    - refuse un `authorId` d'un autre ;
    - refuse toute modification ;
    - autorise à supprimer sa réponse ;
    - refuse de supprimer celle d'un autre.
- [ ] **Step 2 :** `cd functions && npm run build && npm run test:rules` (JDK 21 dans le `PATH`, voir `docs/backend-firebase.md`) → échecs sur les nouveaux tests.
- [ ] **Step 3 :** écrire les règles.
- [ ] **Step 4 :** `npm run test:rules` → tout PASS (anciens tests `ratings`/`comments` compris).
- [ ] **Step 5 : Commit** `git commit -m "feat(rules): secure reviews and replies"`

### Task 4 : Function — note moyenne calculée sur les avis

**Files :**
- Modify : `functions/src/aggregates.ts`, `functions/src/index.ts`
- Test : `functions/test/aggregates.test.ts`

**Interfaces :**
- Produces (dans `aggregates.ts`) :
  - `updateIfExists(db: Firestore, path: string, data: Record<string, unknown>): Promise<void>` : remplace `updateSpot`, en ignorant toujours `NOT_FOUND`. Tous les appels sont mis à jour, dont `onSpotWritten`.
  - `ratingChanged(before: { rating?: unknown } | undefined, after: { rating?: unknown } | undefined): boolean` : vrai si l'avis apparaît, disparaît, ou si sa note change.
  - `recomputeRatingStats(db, spotId)` : agrège désormais `spots/{spotId}/reviews` avec `average('rating')`.
- `index.ts` : `onRatingWritten` est remplacée par `onReviewWritten = onDocumentWritten('spots/{spotId}/reviews/{uid}', …)`, qui ne recalcule que si `ratingChanged(before, after)`.

- [ ] **Step 1 : tests qui échouent** : `ratingChanged` vaut faux pour `{rating: 4}` → `{rating: 4}` (message modifié ou `replyCount` écrit) ; vrai pour `undefined` → `{rating: 4}`, `{rating: 4}` → `undefined` et `{rating: 4}` → `{rating: 2}`. `updateIfExists` ignore une erreur de code 5 et relance les autres.
- [ ] **Step 2 :** `cd functions && npm run build && npm test` → échec.
- [ ] **Step 3 :** implémenter.
- [ ] **Step 4 :** `npm test` → PASS.
- [ ] **Step 5 : Commit** `git commit -m "feat(functions): compute rating stats from reviews"`

### Task 5 : Functions — réponses (cascade et `replyCount`)

**Files :**
- Create : `functions/src/replies.ts`
- Modify : `functions/src/index.ts`
- Test : `functions/test/replies.test.ts`

**Interfaces :**
- Produces :
  - `deleteRepliesBefore(db: Firestore, spotId: string, reviewId: string, deletedAt: Date): Promise<number>` : supprime les réponses dont `createdAt <= deletedAt` (requête `where('createdAt', '<=', deletedAt)`, suppression par `BulkWriter`) et renvoie leur nombre.
  - `recomputeReplyCount(db, spotId, reviewId): Promise<void>` : fait un `count()` sur `replies`, puis `updateIfExists` sur `spots/{spotId}/reviews/{reviewId}` avec `{ replyCount }`.
  - `index.ts` :
    - `onReviewDeleted = onDocumentDeleted('spots/{spotId}/reviews/{uid}', e => deleteRepliesBefore(db, spotId, uid, new Date(e.time)))` ;
    - `onReplyCreated` et `onReplyDeleted` sur `spots/{spotId}/reviews/{reviewId}/replies/{replyId}`, qui appellent `recomputeReplyCount`.

- [ ] **Step 1 : tests qui échouent** (faux `db` comme dans `aggregates.test.ts`) :
  - `deleteRepliesBefore` filtre sur `createdAt <= deletedAt` (vérifier les arguments du `where`) et supprime chaque document renvoyé ;
  - `recomputeReplyCount` écrit `{replyCount: 3}` sur le bon chemin d'avis ;
  - un avis disparu (code 5) est ignoré.
- [ ] **Step 2 :** `npm run build && npm test` → échec.
- [ ] **Step 3 :** implémenter.
- [ ] **Step 4 :** `npm test` → PASS.
- [ ] **Step 5 : Commits**
  - `git commit -m "feat(functions): delete replies of a deleted review"` (`deleteRepliesBefore` + `onReviewDeleted` + son test)
  - `git commit -m "feat(functions): count replies on each review"` (`recomputeReplyCount` + triggers + test)

### Task 6 : Seed — profils, avis et réponses

**Files :**
- Modify : `functions/scripts/seed_data.ts`, `functions/scripts/seed.ts`
- Test : `functions/test/seed.test.ts`

**Interfaces :**
- `seed_data.ts` :
  - `users` : les 3 profils actuels, puis des profils générés `seed-user-4` à `seed-user-24` (prénom et nom tirés de listes fixes, bio courte) ;
  - `SeedSpot.commentCount` est remplacé par `reviewers: number` (nombre d'utilisateurs qui donnent un avis) ; `seed-spot-1` vaut **23**, les autres entre 2 et 8 ;
  - `buildSeedReviews(spot: SeedSpot, spotIndex: number, userIds: string[]): { reviews: SeedReview[]; replies: SeedReply[] }`, pure et déterministe :
    - avis `{ uid, rating, text }` : jamais de l'auteur du spot, note `3 + ((spotIndex + r) % 3)`, un avis sur 3 sans message (`''`) ;
    - réponses `{ id: 'seed-reply-<spot>-<n>', reviewUid, authorId, text }` : 1 ou 2 réponses sous les 2 premiers avis **avec message**, dont une de l'auteur du spot.
- `seed.ts` :
  - écrit avec `db.bulkWriter()` ;
  - commence par `db.recursiveDelete` des collections `ratings` et `comments` de **chaque** document de `spots` ;
  - écrit les avis (`createdAt == updatedAt`), les réponses, et `replyCount` et `ratingStatsFrom(...)` cohérents ;
  - n'écrit plus `commentCount`.

- [ ] **Step 1 : tests qui échouent** :
  - `seed-spot-1` a au moins 21 avis ;
  - aucun avis n'est écrit par l'auteur de son spot ;
  - chaque réponse vise un avis qui a un message ;
  - au moins un avis sans message existe ;
  - `buildSeedReviews` est déterministe (deux appels donnent le même résultat).
- [ ] **Step 2 :** `npm run build && npm test` → échec.
- [ ] **Step 3 :** implémenter.
- [ ] **Step 4 :** `npm test` → PASS.
- [ ] **Step 5 : Commit** `git commit -m "feat(functions): seed reviews and replies"`

### Task 7 : Providers des avis

**Files :**
- Create : `lib/features/spot/presentation/providers/review_page.dart`
- Modify : `lib/features/spot/presentation/providers/spot_providers.dart` (ajouts ; rien de l'ancien n'est retiré)
- Test : `test/features/spot/presentation/providers/review_providers_test.dart`

**Interfaces :**
- Produces :
  - `reviewRepositoryProvider` ; `saveReviewProvider`, `deleteReviewProvider`, `addReplyProvider`, `deleteReplyProvider`.
  - `myReviewProvider` : `StreamProvider.autoDispose.family<SpotReview?, String>` (spotId), `retry: (_, _) => null`, `Stream.value(null)` sans utilisateur.
  - `reviewsLimitProvider` : `NotifierProvider.autoDispose.family<ReviewsLimit, int, String>`, avec `ReviewsLimit.pageSize = 20` et `showMore()`. `reviewsProvider` : `StreamProvider.autoDispose.family<List<SpotReview>, String>` (page brute).
  - `class ReviewPage { const ReviewPage({required List<String> ids, required bool hasMore}); }`, avec `==` via `listEquals` (dans `review_page.dart`).
  - `reviewPageProvider` : `Provider.autoDispose.family<AsyncValue<ReviewPage>, String>`. `ids` = la page brute **sans** l'avis de l'utilisateur courant ; `hasMore` = `page brute.length >= limite`.
  - `typedef ReviewKey = ({String spotId, String reviewId});`
  - `reviewProvider` : `Provider.autoDispose.family<SpotReview?, ReviewKey>`, l'avis pris dans `reviewsProvider(spotId)`.
  - `repliesLimitProvider` : `NotifierProvider.autoDispose.family<RepliesLimit, int, ReviewKey>`, avec `pageSize = 20`. `repliesProvider` : `StreamProvider.autoDispose.family<List<ReviewReply>, ReviewKey>`.
  - Contrôleurs :
    - `saveReviewControllerProvider`, `deleteReviewControllerProvider` et `deleteReplyControllerProvider` : `AsyncNotifierProvider.autoDispose<SubmitController, void>` ;
    - `replyControllerProvider` : `AsyncNotifierProvider.autoDispose.family<ReplyController, void, String>` (reviewId), où `class ReplyController extends SubmitController { ReplyController(this.reviewId); final String reviewId; }`.

- [ ] **Step 1 : tests qui échouent** (`ProviderContainer` + `FakeReviewRepository`) :
  - `reviewPageProvider` exclut mon avis ;
  - `hasMore` reste vrai quand la page brute fait 20 avis dont le mien ;
  - `showMore` demande une limite de 40 ;
  - `reviewPageProvider` ne notifie pas ses écouteurs quand seul le `replyCount` d'un avis change (écouteur compté) ;
  - `reviewProvider` renvoie le nouvel avis après ce changement ;
  - `repliesProvider` demande une limite de 20 ;
  - deux `replyControllerProvider` d'avis différents ont des états indépendants.
- [ ] **Step 2 :** `fvm flutter test test/features/spot/presentation/providers` → échec.
- [ ] **Step 3 :** implémenter.
- [ ] **Step 4 :** tests → PASS.
- [ ] **Step 5 : Commit** `git commit -m "feat(spot): add review providers"`

### Task 8 : Ton avis — éditeur et carte

**Files :**
- Create : `lib/features/spot/presentation/widgets/{review_editor,review_body,my_review_card,delete_review_dialog}.dart`
- Modify : `lib/i18n/fr.i18n.yaml`, `lib/i18n/en.i18n.yaml` (clés `spot.reviews.*` ci-dessous), puis `./scripts/generate_theme_and_i18n.sh`
- Test : `test/features/spot/presentation/widgets/{review_editor,my_review_card}_test.dart`

**Textes** (FR / EN) sous `spot.reviews` :

| Clé | FR | EN |
|---|---|---|
| `title` (pluriel n) | `Avis (${n})` | `Reviews (${n})` |
| `yourReview` | `Ton avis` | `Your review` |
| `messageHint` | `Ajoute un message (facultatif)` | `Add a message (optional)` |
| `publish` | `Publier` | `Post` |
| `update` | `Mettre à jour` | `Update` |
| `edit` | `Modifier` | `Edit` |
| `cancel` | `Annuler` | `Cancel` |
| `delete` | `Supprimer` | `Delete` |
| `deleteTitle` | `Supprimer ton avis ?` | `Delete your review?` |
| `deleteMessage` | `Les réponses à ton avis seront aussi supprimées.` | `Replies to your review will be deleted too.` |
| `edited` | `(modifié)` | `(edited)` |
| `tooLong` | `${max} caractères maximum.` | `${max} characters max.` |
| `ownSpot` | `C'est ton spot : tu ne peux pas lui donner d'avis, mais tu peux répondre aux avis.` | `This is your spot: you can't review it, but you can reply to reviews.` |

**Interfaces :**
- Consumes : tâche 7 ; `RatingStars` (`core/widgets/rating_stars.dart`), `LoadingButton`, `isOnlineProvider`, `AuthorAvatar`, `AuthorName`/`authorNameOf`, `formatRelativeTime`.
- Produces :
  - `ReviewEditor({required String spotId, SpotReview? initial, VoidCallback? onDone})` : `ConsumerStatefulWidget`. Étoiles sélectionnables (note locale initialisée par `initial`), champ facultatif ≤ 500, bouton `publish` ou `update` actif seulement si une note est choisie et qu'on est en ligne, et `cancel` si `initial != null`. L'envoi passe par `saveReviewControllerProvider` avec `isNew: initial == null` ; `onDone` est appelé quand l'envoi réussit.
  - `ReviewBody({required SpotReview review})` : étoiles en lecture, nom et avatar de l'auteur, date relative, `edited` si `isEdited`, et le message s'il y en a un. Partagé par la carte et la tuile.
  - `MyReviewCard({required Spot spot})` : `ConsumerStatefulWidget` (`_editing` local).
    - Sans utilisateur : `SizedBox.shrink`.
    - Auteur du spot : texte `ownSpot`.
    - Pas encore d'avis : `ReviewEditor`.
    - Sinon : titre `yourReview`, `ReviewBody`, boutons `edit` et `delete`. `delete` demande confirmation (`showDeleteReviewDialog`) et ces deux boutons sont désactivés hors ligne.
  - `Future<bool> showDeleteReviewDialog(BuildContext)`.

- [ ] **Step 1 : tests qui échouent** (`pumpApp` + `FakeReviewRepository`) :
  - Publier est désactivé sans note ; avec 4★ et sans message, `saved` vaut `[(rating: 4, text: '', isNew: true)]`.
  - 3★ puis 5★ puis Publier : la note envoyée est 5 (Review Focus 5).
  - Deux taps rapides sur Publier ne produisent qu'une écriture (`gate` du fake non complété pendant les taps) (Review Focus 3).
  - Un message de 501 caractères affiche `tooLong`.
  - Avec un avis existant, la carte affiche `Ton avis`, puis Modifier pré-remplit les étoiles et le message, et Mettre à jour envoie `isNew: false`.
  - Un avis édité affiche `(modifié)`.
  - Supprimer, puis confirmer, appelle `deletedReviews` ; Annuler n'appelle rien.
  - En tant qu'auteur du spot, le texte `ownSpot` s'affiche, sans étoiles.
  - Hors ligne (`online: false`) : Publier, Modifier et Supprimer sont désactivés.
- [ ] **Step 2 :** `fvm flutter test test/features/spot/presentation/widgets/review_editor_test.dart test/features/spot/presentation/widgets/my_review_card_test.dart` → échec.
- [ ] **Step 3 :** implémenter.
- [ ] **Step 4 :** tests → PASS ; analyze propre.
- [ ] **Step 5 : Commit** `git commit -m "feat(spot): write, edit and delete your review"`

### Task 9 : Liste des avis

**Files :**
- Create : `lib/features/spot/presentation/widgets/{review_tile,review_list,reviews_title}.dart`
- Modify : i18n `spot.reviews` : `none` (`Aucun avis pour le moment. Donne le premier !` / `No reviews yet. Be the first!`), `showMore` (`Voir plus d'avis` / `Show more reviews`), `reply` (`Répondre` / `Reply`), `showReplies` (pluriel : `Voir la réponse` / `Voir les ${n} réponses` ; `Show reply` / `Show ${n} replies`), `hideReplies` (`Masquer les réponses` / `Hide replies`)
- Test : `test/features/spot/presentation/widgets/review_list_test.dart`

**Interfaces :**
- Consumes : tâches 7 et 8.
- Produces :
  - `ReviewsTitle({required String spotId})` : `title(n: ratingCount)` via `.select` sur `spotProvider`.
  - `ReviewList({required String spotId})` : un **sliver**.
    - Il ne `watch` que `reviewPageProvider(spotId)`, puis une `ReviewTile` par id, et `showMore` si `hasMore`.
    - Il affiche `none` si `ids` est vide et que je n'ai pas d'avis.
    - Garde `skipLoadingOnReload: true` et l'animation des nouveaux avis, comme dans `CommentList`.
    - Écoute une seule fois `deleteReviewControllerProvider` et `deleteReplyControllerProvider` (bottom sheet).
  - `ReviewTile({required String spotId, required String reviewId})` : `ConsumerStatefulWidget` (`_expanded` local).
    - Il `watch` `reviewProvider(...)` ; si l'avis est `null`, la tuile devient `SizedBox.shrink`.
    - Affiche `ReviewBody`.
    - `reply` seulement si `hasText` et qu'un utilisateur est connecté.
    - `showReplies(n: replyCount)` ou `hideReplies` dès que `replyCount > 0`, avec ou sans message.
    - Déplier affiche `ReplyThread` (tâche 10). Jusqu'à la tâche 10, `ReplyThread` est une simple `Placeholder`, retirée à la tâche 10.

- [ ] **Step 1 : tests qui échouent** :
  - Trois avis (dont le mien) donnent deux tuiles.
  - 20 avis donnent un bouton « Voir plus d'avis », qui demande une limite de 40.
  - Un avis sans message n'a pas de « Répondre ».
  - Un avis sans message avec `replyCount: 2` affiche « Voir les 2 réponses ».
  - Un message de 500 caractères d'un seul mot, sur un écran de 320 px, ne provoque aucune exception de layout (Review Focus 1).
  - Un auteur sans profil affiche « Auteur inconnu » (Review Focus 2).
  - Un fil déplié dont l'avis disparaît du flux : la tuile disparaît, sans exception (Review Focus 4).
  - Liste vide et pas d'avis : le texte `none` s'affiche.
  - Le titre affiche « Avis (27) ».
- [ ] **Step 2 :** test → échec.
- [ ] **Step 3 :** implémenter.
- [ ] **Step 4 :** tests → PASS.
- [ ] **Step 5 : Commit** `git commit -m "feat(spot): list reviews with pagination"`

### Task 10 : Fil de réponses

**Files :**
- Create : `lib/features/spot/presentation/widgets/{reply_thread,reply_tile,reply_composer,delete_reply_dialog}.dart`
- Modify : `review_tile.dart` (vrai `ReplyThread` à la place de `Placeholder`) ; i18n `spot.reviews` : `replyHint` (`Ta réponse` / `Your reply`), `send` (`Envoyer` / `Send`), `replyEmpty` (`Écris quelque chose avant d'envoyer.` / `Write something before sending.`), `showMoreReplies` (`Voir plus de réponses` / `Show more replies`), `deleteReplyTitle` (`Supprimer la réponse ?` / `Delete this reply?`), `deleteReplyMessage` (`Cette action est définitive.` / `This can't be undone.`)
- Test : `test/features/spot/presentation/widgets/reply_thread_test.dart`

**Interfaces :**
- Consumes : tâche 7 (`repliesProvider`, `repliesLimitProvider`, `replyControllerProvider`, `deleteReplyControllerProvider`, `addReplyProvider`, `deleteReplyProvider`).
- Produces :
  - `ReplyThread({required ReviewKey reviewKey, required bool canReply})` : `ConsumerWidget`. Affiche les réponses dans l'ordre, puis `showMoreReplies` si la longueur atteint la limite, puis un `ReplyComposer` si `canReply`.
  - `ReplyTile({required ReviewKey reviewKey, required ReviewReply reply})` : avatar, nom, date relative et texte, plus une poubelle (avec confirmation) si la réponse est la mienne.
  - `ReplyComposer({required ReviewKey reviewKey})` : champ de 1 à 500 caractères et bouton `send`. Passe par `replyControllerProvider(reviewId)`, se vide en cas de succès, et est désactivé hors ligne ou pendant l'envoi.
  - `Future<bool> showDeleteReplyDialog(BuildContext)`.

- [ ] **Step 1 : tests qui échouent** :
  - Déplier un avis qui a deux réponses les affiche du plus ancien au plus récent.
  - Répondre `'  Oui  '` donne `addedReplies == [(reviewId: …, text: 'Oui')]`, puis le champ se vide.
  - Une réponse vide affiche `replyEmpty`.
  - Deux taps rapides sur Envoyer ne produisent qu'un ajout (Review Focus 3).
  - L'envoi dans un fil ne désactive pas le champ d'un autre fil.
  - La poubelle n'apparaît que sur mes réponses ; une suppression confirmée apparaît dans `deletedReplies`.
  - Hors ligne, le champ est désactivé.
  - Une réponse de 500 caractères d'un seul mot ne provoque pas d'overflow.
  - Une réponse dont l'auteur n'a pas de profil affiche « Auteur inconnu ».
- [ ] **Step 2 :** test → échec.
- [ ] **Step 3 :** implémenter.
- [ ] **Step 4 :** tests → PASS (`review_list_test` compris).
- [ ] **Step 5 : Commit** `git commit -m "feat(spot): reply to reviews"`

### Task 11 : La fiche bascule sur les avis

**Files :**
- Modify : `lib/features/spot/presentation/widgets/spot_detail_content.dart` (remplacer `MyRatingStars`, `CommentsTitle`, `CommentComposer` et `CommentList` par `ReviewsTitle`, `MyReviewCard` et le sliver `ReviewList`)
- Modify : `test/features/spot/presentation/pages/spot_detail_page_test.dart`, `test/features/spot/presentation/widgets/spot_info_section_test.dart` (surcharger `reviewRepositoryProvider` avec `FakeReviewRepository`, et adapter les attentes qui citaient les commentaires)

- [ ] **Step 1 :** adapter les tests de page : la fiche affiche « Avis (N) » et « Ton avis » ; sur écran large (≥ 840), la section avis est dans la colonne de droite. Ils échouent.
- [ ] **Step 2 :** basculer `SpotDetailContent`.
- [ ] **Step 3 :** `fvm flutter test` → tout PASS (les anciens tests de widgets `comment_*` / `my_rating_stars` passent encore, isolément).
- [ ] **Step 4 : Commit** `git commit -m "feat(spot): show reviews on the spot page"`

### Task 12 : Supprimer l'ancien code notes et commentaires (app)

**Files :**
- Delete :
  - domaine : `rating_repository.dart`, `comment_repository.dart`, `spot_comment.dart`, use cases `rate_spot`, `add_comment` et `delete_comment` ;
  - data : `rating_*` et `comment_*` (datasources, DTO, mappers, repositories) ;
  - widgets : `my_rating_stars`, `comments_title`, `comment_composer`, `comment_list`, `comment_tile`, `delete_comment_dialog` ;
  - fakes : `fake_rating_repository.dart`, `fake_comment_repository.dart` ;
  - tous leurs tests.
- Modify :
  - `spot_providers.dart` : retirer `ratingRepositoryProvider`, `commentRepositoryProvider`, `rateSpotProvider`, `addCommentProvider`, `deleteCommentProvider`, `myRatingProvider`, `commentsLimitProvider`, `commentsProvider` et les trois anciens contrôleurs ;
  - les tests qui surchargeaient ces providers ;
  - i18n : supprimer `spot.yourRating`, `spot.ownSpot` et `spot.comments.*`, et **déplacer** les dates relatives (`justNow`, `minutesAgo`, `hoursAgo`, `daysAgo`) sous `spot.relativeTime.*` ;
  - `relative_time.dart` et son test.
- `Rating` et `rateTooltip` restent : ils servent à l'éditeur d'avis.

- [ ] **Step 1 :** supprimer et adapter. Vérifier avec `rtk proxy git grep -n -e "Comment" -e "myRating" -e "RatingRepository" -- lib test` qu'il ne reste que des mots sans rapport.
- [ ] **Step 2 :** `fvm flutter analyze` → « No issues found! » ; `fvm flutter test` → PASS.
- [ ] **Step 3 : Commit** `git commit -m "refactor(spot): remove separate ratings and comments"`

### Task 13 : Fermer `ratings` et `comments` (règles et Functions)

**Files :**
- Modify : `firestore.rules` (retirer les blocs `ratings` et `comments`), `functions/test/rules.test.ts` (supprimer leurs `describe`, ajouter `it('refuse toute lecture et écriture sur ratings et comments')`), `functions/src/index.ts` et `functions/src/aggregates.ts` (retirer `onCommentCreated`, `onCommentDeleted` et la variante `comments` de `CountTarget`), `functions/test/aggregates.test.ts`

- [ ] **Step 1 :** test des collections fermées → échec ; `npm run test:rules`.
- [ ] **Step 2 :** retirer les règles → `npm run test:rules` PASS.
- [ ] **Step 3 : Commit** `git commit -m "feat(rules): close legacy ratings and comments"`
- [ ] **Step 4 :** retirer les Functions de commentaires → `npm run build && npm test` PASS.
- [ ] **Step 5 : Commit** `git commit -m "refactor(functions): remove comment counters"`

### Task 14 : Retirer `commentCount`

**Files :**
- Modify :
  - `lib/features/spot/domain/entities/spot.dart` (champ, `copyWith`, `==`, `hashCode`) ;
  - `lib/features/spot/data/models/spot_dto.dart` et `lib/features/spot/data/mappers/spot_mapper.dart` ;
  - `withoutServerFields` dans `spot_providers.dart` ;
  - `test/helpers/spot_fixtures.dart` ;
  - les tests qui le citent (`spot_test`, `spot_dto_test`, `spot_mapper_test`, `firebase_spot_repository_test`, `spot_providers_test`, `spot_detail_page_test`, `spot_info_section_test`).

- [ ] **Step 1 :** supprimer le champ partout ; `rtk proxy git grep -n commentCount -- lib test functions/src functions/scripts` ne renvoie plus rien.
- [ ] **Step 2 :** analyze et tests → PASS.
- [ ] **Step 3 : Commit** `git commit -m "refactor(spot): drop commentCount"`

### Task 15 : Documentation

**Files :**
- `docs/backend-firebase.md` : modèle de données (avis, réponses, plus de `commentCount`), règles, tableau des Functions (`onReviewWritten`, `onReviewDeleted`, `onReplyCreated`/`onReplyDeleted`), procédure de vérification manuelle (noter, répondre, supprimer un avis puis vérifier que ses réponses disparaissent), seed (profils `seed-user-1` à `seed-user-24`, avis, réponses, nettoyage des anciennes collections, `BulkWriter`) et **ordre de déploiement** (règles → Functions, en confirmant la suppression de `onRatingWritten`, `onCommentCreated` et `onCommentDeleted` → seed).
- `docs/architecture.md` : section Spot (entités, repository, providers d'infrastructure lisibles par les autres features : `reviewRepositoryProvider` et les use cases).
- `docs/testing.md` : `FakeReviewRepository` à la place des deux anciens fakes.
- `README.md` : contenu du seed.
- `docs/superpowers/specs/2026-11-23-spot-detail-design.md` : une ligne en tête qui renvoie vers le design des avis pour §4–§6.

- [ ] **Step 1 :** mettre à jour, puis relire chaque doc contre le code.
- [ ] **Step 2 : Commits**
  - `git commit -m "docs(backend): document reviews, replies and deploy order"`
  - `git commit -m "docs(spot): update architecture, testing and readme for reviews"`

### Task 16 : Vérification finale

- [ ] `fvm flutter analyze` → « No issues found! » ; `fvm flutter test` → PASS ; `fvm dart format --set-exit-if-changed lib test` → 0.
- [ ] `cd functions && npm run build && npm test && npm run test:rules` → PASS.
- [ ] `rtk proxy git log --oneline <base>..HEAD` : un commit par étape « Commit », messages conformes.
- [ ] **Ne pas déployer** : donner à Mathis l'ordre `./scripts/deploy-rules.sh dev`, puis `./scripts/deploy-functions.sh dev` (confirmer la suppression des 3 anciennes Functions), puis `npm --prefix functions run seed -- --project spotshare-dev-b6185`, puis le test sur téléphone.
