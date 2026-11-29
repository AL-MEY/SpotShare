# Avis (note + message) et réponses — design

Date : 2026-11-29 · Branche : `feat/spot-detail` (PR #3 encore ouverte). Remplace le modèle « notes et commentaires séparés » du design [`2026-11-23-spot-detail-design.md`](2026-11-23-spot-detail-design.md) (§4, §5, §6) ; le reste de ce design (fiche, galerie, médias, `geohash`, `favoriteCount`) ne change pas.

## 1. Intention

En utilisant la fiche, Mathis trouve que noter et commenter séparément ne correspond pas à l'usage : **un commentaire, c'est un avis**, une note accompagnée d'un message, et les autres doivent pouvoir **y répondre**, par exemple pour poser une question sur le lieu. C'est aussi plus fidèle aux « commentaires interactifs » de la §2.5 des consignes. Le projet est noté et présenté en soutenance : tout doit rester explicable.

## 2. Objectifs, non-objectifs, anti-objectifs

**Objectifs**
- Un **avis** = une note de 1 à 5 (obligatoire) + un message (facultatif, 0–500 caractères). **Un seul avis par personne et par spot**, modifiable et supprimable par son auteur.
- Les **réponses** : un fil d'un seul niveau sous chaque avis qui a un message. N'importe quel utilisateur connecté répond, y compris l'auteur du spot ; on supprime ses propres réponses.
- Note moyenne, nombre d'avis et nombre de réponses calculés par les Cloud Functions ; règles Firestore strictes.
- Seed de démo réécrit (avis avec et sans message, réponses, assez d'avis pour la pagination).

**Non-objectifs**
- Réponse à une réponse (fil imbriqué), modifier une réponse, liker un avis ou une réponse, signaler un contenu.
- Notifications à l'auteur d'un avis quand on lui répond.
- Tri des avis autre que par date (pertinence, note), histogramme des notes.
- Migration de données réelles : seul le projet dev contient des notes et commentaires, et ce sont des données de démo.
- Écriture hors ligne (§2.6) : comme avant, publier est désactivé hors ligne.

**Anti-objectifs** (échec même si « ça marche »)
- Deux avis du même utilisateur sur un spot, ou un client capable d'écrire `averageRating`, `ratingCount` ou `replyCount`.
- Des réponses orphelines qui restent dans Firestore après la suppression de leur avis.
- Toute la fiche reconstruite quand on déplie un fil ou qu'une réponse arrive.
- Charger toutes les réponses de tous les avis à l'ouverture de la fiche.
- Les règles de `CLAUDE.md` non respectées (`build()` > 80 lignes, texte ou style en dur, `setState` pour de l'état métier).

## 3. Contraintes

Celles de `CLAUDE.md` et `docs/`, comme pour la fiche : Clean Architecture (domaine en Dart pur), Riverpod écrit à la main, `Failure` + `failureFrom`, `showErrorBottomSheet` depuis `ref.listen`, `context.appTheme`, slang FR/EN, un widget par fichier, tests sans vrai Firebase, doc à jour dans le même changement. Pas de nouveau package. Région des Functions : `us-central1` (base `nam5`).

## 4. Approches envisagées

**Forme de l'avis** (décidé par Mathis)
- Un seul avis par personne, modifiable, plutôt que plusieurs : la moyenne compte une voix par personne, et l'unicité est garantie par l'id du document (= uid).
- Note obligatoire, message facultatif : on peut noter d'un geste, mais un avis sans message est affiché en version compacte et n'ouvre pas de fil.
- L'auteur peut **toujours** modifier son avis, même s'il a déjà reçu des réponses ; l'avis affiche alors « (modifié) » à côté du message. S'il vide le message, les réponses existantes restent affichées sous l'avis, mais on ne peut plus en ajouter.

**Stockage des réponses**

| | Approche | Compromis | Décision |
|---|---|---|---|
| A | Sous-collection de l'avis : `reviews/{uid}/replies/{replyId}` | On ne lit le fil que quand on le déplie ; le chemin dit à quel avis la réponse appartient, la règle vérifie que l'avis existe. Supprimer un avis ne supprime pas ses réponses : une Function s'en charge. | **Retenue** (Mathis) |
| B | Collection plate `spots/{id}/replies` avec un champ `reviewId` | Une requête pour tout le spot, mais index composite, règles moins lisibles, aucun gain pour l'affichage. | Écartée |
| C | Tableau de réponses dans le document de l'avis | Écritures concurrentes qui s'écrasent, document sans limite de taille, chaque réponse renvoie tout l'avis aux écrans ouverts. | Écartée |

## 5. Modèle de données (Firestore)

```
spots/{spotId}
  …                 inchangé (titre, médias, geohash, favoriteCount…)
  averageRating     number  ┐ écrits UNIQUEMENT par les Functions,
  ratingCount       int     ┘ calculés sur reviews (= nombre d'avis)
  commentCount      supprimé

spots/{spotId}/reviews/{uid}                 id = uid de l'auteur
  rating            int       1–5, obligatoire
  text              string    0–500 après trim ("" = avis sans message)
  createdAt         timestamp première publication, jamais modifié ensuite
  updatedAt         timestamp dernière modification (> createdAt ⇒ « modifié »)
  replyCount        int       écrit UNIQUEMENT par les Functions (absent tant qu'aucune réponse)

spots/{spotId}/reviews/{uid}/replies/{autoId}
  authorId          string    uid de l'auteur de la réponse
  text              string    1–500 après trim
  createdAt         timestamp
```

- Chaque avis porte une note : **le nombre d'avis est `ratingCount`**, inutile d'ajouter un `reviewCount`. `commentCount` disparaît du modèle, de l'entité `Spot`, du DTO et du seed. Les champs lus par la carte (`averageRating`, `ratingCount`) gardent leur nom.
- Les anciennes sous-collections `ratings` et `comments` ne sont plus lues ni autorisées. Le seed les efface sur dev.

### Règles Firestore

`ratings` et `comments` sont retirées (plus aucun accès). Ajouts :

- `reviews/{uid}` : lecture pour tout connecté.
  - `create` : `uid == request.auth.uid` ; le spot existe et n'a pas été créé par l'utilisateur (`get(spot).data.authorId != request.auth.uid`) ; clés exactement `rating`, `text`, `createdAt`, `updatedAt` ; `rating` entier 1–5 ; `text` chaîne ≤ 500 ; `createdAt == updatedAt == request.time`.
  - `update` : propriétaire ; `rating` et `text` valides comme ci-dessus ; `createdAt` inchangé ; `updatedAt == request.time` ; `replyCount` inchangé ; clés limitées à `rating`, `text`, `createdAt`, `updatedAt`, `replyCount`.
  - `delete` : propriétaire.
- `reviews/{uid}/replies/{replyId}` : lecture pour tout connecté.
  - `create` : l'avis existe et a un message non vide (`get(review).data.text.trim().size() > 0`) ; `authorId == request.auth.uid` ; clés exactes `authorId`, `text`, `createdAt` ; `text` 1–500 et non vide une fois trimé ; `createdAt == request.time`.
  - `delete` : `resource.data.authorId == request.auth.uid`. Pas d'`update`.

Le trim côté règles ne sert qu'à refuser un texte fait d'espaces : le client envoie déjà le texte trimé (use case).

### Cloud Functions

Remplacent `onRatingWritten`, `onCommentCreated` et `onCommentDeleted` (supprimées au déploiement).

- `onReviewWritten` (`spots/{spotId}/reviews/{uid}`) : recalcule `ratingCount` et `averageRating` par agrégation `count()` + `average('rating')` sur `reviews`. **Garde** : si l'avis existe avant et après avec la même note (message modifié, ou `replyCount` écrit par une Function), il ne fait rien.
- `onReviewDeleted` : supprime les réponses de l'avis **créées avant la suppression** (`createdAt` ≤ heure de l'événement), pour ne laisser aucune réponse orpheline. Comme l'id de l'avis est l'uid, un avis republié aussitôt réutilise le même chemin : ce filtre évite que la cascade efface les réponses du nouvel avis. Les anciennes réponses peuvent rester visibles quelques secondes sous le nouvel avis, le temps que la Function passe *(choix de Claude)*.
- `onReplyCreated` / `onReplyDeleted` (`…/reviews/{uid}/replies/{replyId}`) : recalcule `replyCount` de l'avis par `count()`. Si l'avis a été supprimé entre-temps (cas normal pendant la suppression en cascade), l'erreur `NOT_FOUND` est ignorée, comme pour les spots.
- Tout reste en recalcul complet, donc idempotent si Firebase rejoue un événement. Tests unitaires sur les fonctions pures (garde de note inchangée, calcul des stats) ; la cascade est vérifiée par la procédure manuelle de `backend-firebase.md`.

### Données de démo

Le seed (dev uniquement, toujours rejouable ; écrit avec un `BulkWriter`, car un `batch` est limité à 500 opérations) :
- efface `ratings` et `comments` sous **tous** les spots de dev, pas seulement ceux du seed ;
- crée environ 25 profils fictifs (au lieu de 3), pour que `seed-spot-1` ait plus de 20 avis et montre la pagination ;
- écrit des avis avec et sans message, quelques fils de réponses (dont une réponse de l'auteur du spot), et les mêmes compteurs que les Functions (`ratingCount`, `averageRating`, `replyCount`).

### Ordre de déploiement (dev)

Règles, puis Functions (en confirmant la suppression des anciennes), puis seed. Si le seed passait alors que `onRatingWritten` et `onCommentDeleted` sont encore déployées, l'effacement de `ratings` et `comments` les relancerait, et elles réécriraient des compteurs à 0 par-dessus ceux du seed. Cet ordre est documenté dans `backend-firebase.md` *(choix de Claude)*.

## 6. Côté app

### Domaine

- Entités : `SpotReview` (`authorId` qui sert d'id, `rating: Rating`, `text`, `createdAt`, `updatedAt`, `replyCount`, plus `hasText` et `isEdited`) ; `ReviewReply` (`id`, `authorId`, `text`, `createdAt`). `Rating` est conservé tel quel. `SpotComment` est supprimé. `maxLength = 500` en constante statique sur les deux entités.
- Repository unique `ReviewRepository` (les réponses n'existent pas sans leur avis) :
  - `watchReviews(spotId, limit)`, du plus récent au plus ancien (par `createdAt`) ;
  - `watchMyReview(spotId, userId)` ;
  - `saveReview(spotId, userId, rating, text, isNew)` : création ou modification (voir Data) ;
  - `deleteReview(spotId, userId)` ;
  - `watchReplies(spotId, reviewId, limit)`, du plus ancien au plus récent (ordre de la conversation) ;
  - `addReply(spotId, reviewId, authorId, text)` et `deleteReply(spotId, reviewId, replyId)`.
- Use cases : `SaveReview` (trime le texte), `DeleteReview`, `AddReply` (trime), `DeleteReply`. Ils remplacent `RateSpot`, `AddComment` et `DeleteComment`.

### Data

- DTO + mapper pour l'avis et la réponse ; datasource(s) Firestore ; `FirebaseReviewRepository` qui convertit en `Failure`. Les anciens fichiers `rating_*` et `comment_*` sont supprimés.
- `saveReview(…, isNew)` : un `set` avec `createdAt` pour un nouvel avis, un `update` sans `createdAt` sinon. `isNew` vient de `myReviewProvider`, déjà en mémoire. **Pas de transaction** : elle n'aurait pas de compensation de latence (l'avis n'apparaîtrait qu'après la réponse du serveur) et échouerait hors ligne. Si deux appareils se contredisent, les règles refusent l'écriture fautive (`PermissionFailure`) et le flux de `myReviewProvider` remet l'écran d'accord *(choix de Claude)*.
- Un avis ou une réponse mal formé (note hors bornes, texte manquant) est ignoré par le mapper, comme les médias.

### Présentation

**Fiche** : la section « Ta note » + « Commentaires » devient une section **Avis**.

```
┌──────────────────────────────┐
│ Avis · ★ 4,3 (27)             │
│ ┌ Ton avis ─────────────────┐ │  pas encore d'avis :
│ │ ☆☆☆☆☆                     │ │  étoiles + champ facultatif
│ │ [ Ajoute un message… ]    │ │  + Publier (actif dès qu'une
│ │                 Publier ▶ │ │    note est choisie)
│ └───────────────────────────┘ │
│  ou, une fois publié :        │
│ ┌ Ton avis ────── ✎ Modifier │ │
│ │ ★★★★☆ · il y a 2 h        │ │
│ │ Super flat white…   🗑    │ │
│ └───────────────────────────┘ │
│ (avatar) Tom ★★★★★ · 3 j      │
│ Top pour bosser, du wifi ?    │
│ Répondre · Voir les 2 réponses│
│   ├ (avatar) Léa · 2 j        │  fil déplié : réponses du
│   │ Oui, rapide et gratuit.   │  plus ancien au plus récent
│   └ [ Ta réponse… ]       ▶   │
│ (avatar) Sam ★★★☆☆ · 5 j      │  avis sans message : compact,
│ Voir plus d'avis              │  pas de « Répondre »
└──────────────────────────────┘
```

- **Ton avis** est en haut ; ton propre avis n'apparaît pas une seconde fois dans la liste (filtre côté client). L'auteur du spot ne voit pas de bloc « Ton avis » mais un texte qui explique qu'on ne note pas son propre spot ; il peut répondre.
- « Modifier » rouvre les étoiles et le message pré-remplis ; « Supprimer » demande une confirmation qui prévient que les réponses partent avec l'avis.
- Un avis modifié affiche « (modifié) » à côté de son message (ou de ses étoiles s'il n'a plus de message).
- « Répondre » n'apparaît que si l'avis a un message ; « Voir les N réponses » apparaît dès que `replyCount > 0`, message ou non. Les deux déplient le fil de cet avis seulement ; c'est à ce moment que ses réponses sont lues. Réponses paginées par 20 (« Voir plus de réponses »).
- Hors ligne : Publier, Répondre et les suppressions sont désactivés, avec la mention hors ligne existante.

**Providers**
- `myReviewProvider(spotId)` : `StreamProvider`. Comme `myRatingProvider` avant lui, il s'appuie sur la compensation de latence de Firestore au lieu d'un état optimiste écrit à la main.
- `reviewsLimitProvider(spotId)` + `reviewsProvider(spotId)` : pages de 20, même mécanique que les commentaires.
- `repliesLimitProvider` + `repliesProvider`, en `family` sur le couple (spot, avis) : n'existent que pour les fils dépliés.
- `SubmitController` : un pour publier ou modifier son avis, un pour la suppression ; pour les réponses, un **par avis** (`family`), pour qu'envoyer une réponse ne mette pas tous les champs de réponse en chargement. `SubmitController` n'a pas d'argument de constructeur : une petite sous-classe qui reçoit l'id de l'avis sert de `family` *(choix de Claude)*.
- Pagination : « Voir plus d'avis » se décide sur la page brute renvoyée par Firestore (taille = limite), avant d'en retirer son propre avis *(choix de Claude)*.
- Le fait qu'un fil soit déplié est un état d'affichage local au widget de l'avis.

**Rebuilds** : `replyCount` étant dans le document de l'avis, chaque réponse fait émettre une nouvelle liste. La liste ne `watch` donc que les **ids** des avis (`select`), et chaque `ReviewTile` sélectionne son propre avis : une nouvelle réponse ne reconstruit que l'avis concerné et son fil *(choix de Claude)*.

**Widgets** (indicatifs) : `ReviewsSection`, `MyReviewCard` / `ReviewEditor`, `ReviewList`, `ReviewTile`, `ReplyThread`, `ReplyTile`, `ReplyComposer`, `DeleteReviewDialog`, `DeleteReplyDialog`. Réutilisés : `RatingStars` (core), `AuthorAvatar`, `AuthorName`, `RelativeTime`. Supprimés : `MyRatingStars`, `CommentsTitle`, `CommentComposer`, `CommentList`, `CommentTile`, `DeleteCommentDialog`.

**Textes** : clés slang `spot.reviews.*` (FR et EN) à la place de `spot.comments.*` et `spot.yourRating`. « N avis » est lu dans `ratingCount`.

## 7. Tests

- Entités : `SpotReview.isEdited` / `hasText` ; DTO et mappers (aller-retour, avis sans message, note invalide ignorée).
- Datasource et repository avec `fake_cloud_firestore` : `saveReview` crée puis modifie sans toucher `createdAt`, ordre des avis et des réponses, limites, conversion en `Failure`.
- Use cases : trim de `SaveReview` et `AddReply`, message vide accepté pour un avis et refusé pour une réponse.
- Providers : pagination des avis et des réponses.
- Widgets :
  - publier un avis avec seulement des étoiles ;
  - modifier son avis (pré-rempli) ;
  - suppression avec confirmation ;
  - « modifié » affiché ;
  - pas de « Répondre » sur un avis sans message, mais ses réponses existantes restent visibles ;
  - déplier un fil puis répondre ;
  - mon avis absent de la liste ;
  - bloc auteur du spot ;
  - tout désactivé hors ligne.
- Règles (émulateur, `npm run test:rules`) :
  - un avis par uid ;
  - note 0 ou 6 refusée ;
  - message de 501 caractères refusé ;
  - pas d'avis sur son propre spot ;
  - `createdAt` non modifiable ;
  - `replyCount` non modifiable par le client ;
  - réponse refusée sur un avis sans message ;
  - réponse d'un autre non supprimable ;
  - `ratings` et `comments` fermés.
- Functions : garde « note inchangée », calcul des stats ; tests du seed (au moins 21 avis sur `seed-spot-1`, réponses rattachées à des avis avec message).

## 8. Docs

À mettre à jour dans le même changement :
- `backend-firebase.md` : modèle, règles, Functions, seed (tableau : profils `seed-user-*`, plus de `commentCount`), ordre de déploiement et suppression des anciennes Functions (`firebase deploy` demande confirmation) ;
- `architecture.md` (section Spot) ;
- `testing.md` (fakes) ;
- `README.md` (contenu du seed) ;
- une note dans le design du 2026-11-23, qui renvoie vers celui-ci.

## 9. Commits

Petits et séparés, chacun compile et passe les tests (Conventional Commits, en anglais). Une couche ou une préoccupation par commit :
1. domaine ;
2. data ;
3. règles et leurs tests ;
4. chaque Function ;
5. seed ;
6. chaque widget ou section ;
7. suppression de l'ancien code notes et commentaires ;
8. doc.

Le retrait de `commentCount` a son propre commit (entité, DTO, `withoutServerFields`, fixtures et tests qui le citent).

## 10. Laissé à l'implémentation

Noms exacts des widgets et des clés slang, découpage des datasources, durées d'animation, contenu précis du seed (noms des profils, textes), style visuel du fil (indentation, trait), ordre exact des commits dans le respect du §9.
