# Création & édition de spot (§2.4) — design et plan

Date : 2026-11-29 · Branche : `feat/spot-creation` (tout le travail y va, les conflits avec la refonte des avis seront réglés après) · Statut : **validé le 2026-11-29**, avec deux ajouts au périmètre : suppression (auteur ou admin, §4.8) et création hors ligne (§4.9).

Ce document dit **quoi** construire, **comment**, et surtout **pourquoi ce choix plutôt qu'un autre**. Les encadrés « Notion » expliquent le Dart / Flutter utilisé, pour pouvoir le relire et le défendre en soutenance.

## 1. Ce que demande le sujet

§2.4 des consignes, plus la ligne de la grille « Formulaire de création complet avec capture photo et validation des données » :

| Exigence | Traduction concrète |
|---|---|
| Formulaire dynamique, validation en temps réel | Titre, description, catégorie, adresse, tags ; l'erreur apparaît pendant la saisie, pas seulement au clic sur « Publier » |
| Photo par l'appareil ou la galerie, avec prévisualisation | Jusqu'à 10 photos, vignettes, suppression |
| Annoter les photos en dessinant dessus | Écran de dessin au doigt (couleur, épaisseur, annuler) |
| Lieu par GPS ou recherche textuelle d'adresse | Bouton « Ma position » + champ d'adresse avec suggestions |
| Édition | Le même formulaire, pré-rempli, réservé à l'auteur du spot |
| Suppression (ajout de l'équipe) | Par l'auteur du spot ou par un administrateur |
| Création hors ligne (ajout de l'équipe, rejoint le §2.6) | Sans réseau, le spot est gardé sur l'appareil et publié tout seul au retour du réseau |

## 2. Point de départ : ce qui existe déjà

- **Le modèle est prêt côté lecture** : entité `Spot`, `SpotMedia` (scellé : photo ou vidéo), `SpotCategory`, `GeoPosition`, et les limites en constantes (`Spot.titleMinLength = 3`, `titleMaxLength = 80`, `maxMedia = 10`…).
- **Le contrat d'écriture est déjà rédigé** dans `backend-firebase.md` (« Contrat pour le formulaire §2.4 ») : le client n'écrit jamais `geohash` ni les compteurs.
- **`spots` est fermé en écriture** dans `firestore.rules`, et `storage.rules` ne connaît que les avatars : il faut ouvrir les deux, proprement.
- **Un modèle à copier** : la feature `profile` (formulaire + `image_picker` + upload Storage + `SubmitController` + `showErrorBottomSheet`).
- **La position GPS existe** : `GetCurrentPosition` dans la feature `map`.
- **`cloud_functions` est dans le `pubspec` mais n'est appelé nulle part**, et la carte n'a pas de clé d'API (OpenFreeMap). Le critère de la grille « masquage des clés d'API dans des Cloud Functions » n'est donc **démontré nulle part aujourd'hui**. La recherche d'adresse est l'endroit naturel pour le faire.

### Deux points d'attention trouvés en lisant

1. **La branche est empilée sur un travail en cours.** `feat/spot-creation` pointe sur le même commit que `feat/spot-detail`, où la refonte « avis + réponses » en est à la tâche 1 sur 16. Cette refonte va modifier `firestore.rules`, `functions/src/index.ts`, `spot_providers.dart`, les fichiers i18n et supprimer `commentCount`. Tout ce qu'on touche en commun créera des conflits. C'est une des raisons du choix d'une feature séparée (§4.1).
2. **Un bug attend le premier spot créé.** `SpotDto.fromFirestore` fait `(data['createdAt'] as Timestamp).toDate()`. Or, juste après une création, Firestore montre le document depuis son cache local avec `createdAt` encore `null` (l'heure du serveur n'est pas revenue). L'app planterait en ouvrant la fiche du spot qu'on vient de publier. Corrigé à l'étape 2 : tant que l'heure du serveur est absente, le DTO prend l'heure de l'appareil (même repli que celui prévu pour les avis).

## 3. Objectifs, non-objectifs, anti-objectifs

**Objectifs**
- Créer un spot : titre, description, catégorie, 1 à 10 photos (appareil ou galerie), annotations, lieu (GPS ou recherche), tags.
- Modifier un spot dont on est l'auteur, avec le même écran.
- Supprimer un spot : son auteur ou un administrateur ; avis, favoris et photos partent avec lui.
- Créer un spot sans réseau : il attend sur l'appareil et se publie au retour de la connexion.
- Règles Firestore et Storage strictes, testées à l'émulateur.
- Clé de géocodage cachée derrière une Cloud Function.
- Tests : use cases, repository, providers, widgets du formulaire.

**Non-objectifs** (volontairement hors de ce travail)
- **Vidéos dans le formulaire** : le sujet ne parle que de photos ; une vidéo demande une vignette et une durée, donc de nouveaux packages. Les vidéos déjà présentes sur un spot sont conservées telles quelles à l'édition.
- **Synchroniser quand l'app est fermée** : la file d'attente est rejouée quand l'app est ouverte et que le réseau revient. Le faire en arrière-plan demande `workmanager` et de la configuration native.
- **Modifier ou supprimer hors ligne** : seule la création est mise en attente ; « Modifier » et « Supprimer » sont désactivés sans réseau.
- **Écran d'administration** : un admin est désigné par un script lancé par l'équipe, pas depuis l'app.
- Ré-annoter une photo déjà envoyée, réordonner par glisser-déposer, mini-carte de confirmation du lieu.

**Anti-objectifs** (échec même si « ça marche »)
- Un client capable d'écrire `geohash`, un compteur, ou l'`authorId` de quelqu'un d'autre.
- Un utilisateur qui se donne lui-même le rôle d'administrateur, ou qui supprime le spot d'un autre.
- Un spot en attente publié deux fois, ou perdu parce que l'app a été fermée avant le retour du réseau.
- Des avis, des favoris ou des photos qui restent après la suppression de leur spot.
- Une clé d'API dans le code Flutter ou dans git.
- Tout le formulaire reconstruit à chaque caractère tapé ou à chaque trait dessiné.
- Une règle de validation écrite à deux endroits avec deux valeurs différentes.
- Les règles de `CLAUDE.md` non respectées (`build()` > 80 lignes, texte ou couleur en dur, `setState` pour de l'état métier).

## 4. Les choix d'architecture, et pourquoi

### 4.1. Où ranger le code : une feature `spot_editor`

| | Approche | Compromis | Décision |
|---|---|---|---|
| A | Ajouter `createSpot` / `updateSpot` à `SpotRepository` (feature `spot`) | Moins de fichiers. Mais la carte et le feed, qui ne font que **lire**, dépendraient d'une interface qui sait écrire ; chaque fake de test devrait implémenter des écritures inutiles ; et on modifierait des fichiers que la refonte des avis modifie aussi. | Écartée |
| B | Nouvelle feature `spot_editor` avec son propre contrat d'écriture | Plus de fichiers, mais chaque interface reste petite, et presque tout le code est **nouveau** : très peu de conflits avec le travail en cours. `architecture.md` et `git-workflow.md` prévoient déjà ce nom (`spot_editor`, scope `spot-editor`). | **Retenue** |

`spot_editor` réutilise les entités du **domaine** de `spot` (`Spot`, `SpotCategory`, `GeoPosition`, `SpotMedia`) : c'est autorisé par la règle de dépendance (« partager via le `domain` exposé »). Il n'importe jamais `spot/data` ni un widget de `spot`.

### 4.2. Le brouillon : `SpotDraft`, pas `Spot`

Le formulaire ne manipule pas un `Spot`, parce qu'un `Spot` a un `id`, un auteur, une date et des compteurs que l'utilisateur ne saisit pas, et parce que ses médias sont des **URL** alors que ceux du formulaire sont des **fichiers locaux**.

```dart
class SpotDraft {
  const SpotDraft({
    this.title = '',
    this.description = '',
    this.category,          // null = pas encore choisie
    this.address = '',
    this.location,          // null = pas encore choisi
    this.media = const [],
    this.tags = const [],
  });
  // + copyWith, ==, hashCode, et : factory SpotDraft.fromSpot(Spot spot)
}

sealed class DraftMedia { const DraftMedia(); }
final class LocalPhoto extends DraftMedia {      // choisie sur l'appareil, pas encore envoyée
  const LocalPhoto(this.path);
  final String path;                             // un simple chemin : pas de File ni de XFile dans le domaine
}
final class ExistingMedia extends DraftMedia {   // déjà en ligne (mode édition)
  const ExistingMedia(this.media);
  final SpotMedia media;
}
```

> **Notion — `sealed class`.** Une classe scellée a une liste **fermée** de sous-types, tous dans le même fichier. Le compilateur sait donc qu'un `DraftMedia` est soit un `LocalPhoto`, soit un `ExistingMedia`, et rien d'autre. Dans un `switch`, il refuse de compiler si on oublie un cas. Le jour où on ajoute `LocalVideo`, chaque `switch` incomplet devient une erreur de compilation : le compilateur nous montre tous les endroits à mettre à jour. Le projet l'utilise déjà pour `SpotMedia`, `Failure`, `MapMarker`.

> **Notion — `const`, `final`, `copyWith`.** `final` : le champ ne change plus après la construction. `const` : l'objet est connu à la compilation et partagé en mémoire. Un objet dont tous les champs sont `final` est **immuable** : pour « modifier » le titre on crée une copie, `draft.copyWith(title: 'Café Lomi')`. C'est ce qui permet à Riverpod de comparer l'ancien et le nouvel état pour savoir s'il faut redessiner.

### 4.3. La validation : une seule source de vérité, dans le domaine

Les règles (« titre entre 3 et 80 caractères », « au moins une photo »…) sont écrites **une fois**, en Dart pur, à côté du brouillon. Le domaine renvoie un **code** d'erreur, jamais un texte : c'est l'UI qui le traduit (le domaine ne connaît pas slang).

```dart
enum SpotDraftIssue { titleTooShort, titleTooLong, descriptionTooLong, categoryMissing,
                      addressMissing, addressTooLong, locationMissing, mediaMissing, tooManyMedia,
                      tooManyTags }

abstract final class SpotDraftRules {
  static SpotDraftIssue? title(String value) => switch (value.trim().length) {
    < Spot.titleMinLength => SpotDraftIssue.titleTooShort,
    > Spot.titleMaxLength => SpotDraftIssue.titleTooLong,
    _ => null,                                   // null = valide
  };
  // description(...), address(...), media(...), location(...)
  static Set<SpotDraftIssue> all(SpotDraft draft) => { ... };
}
```

Pourquoi là : les champs de texte, le bouton « Publier » et le use case appellent les **mêmes** fonctions, et elles se testent sans lancer Flutter. Les mêmes bornes sont répétées dans `firestore.rules`, parce que le serveur ne doit jamais faire confiance au client.

Longueurs comptées avec `String.length` (unités UTF-16), comme `size()` dans les règles Firestore : un emoji compte pareil des deux côtés (`backend-firebase.md` documente le piège inverse sur le profil).

### 4.4. Où vit l'état du formulaire

| État | Où | Pourquoi |
|---|---|---|
| Texte en cours de frappe (titre, description, saisie d'un tag) | `TextEditingController` dans un `ConsumerStatefulWidget`, validé par `Form` + `autovalidateMode: AutovalidateMode.onUserInteraction` | C'est le mécanisme prévu par Flutter et celui de `ProfileSetupPage`. Chaque champ se revalide seul à chaque frappe (validation temps réel), sans reconstruire la page. `ui-guidelines.md` tolère un `StatefulWidget` pour un contrôleur de texte. |
| Catégorie, photos, lieu, tags | `spotDraftProvider`, un `Notifier<SpotDraft>` Riverpod | C'est de l'état métier que plusieurs widgets lisent et modifient (la page d'annotation remplace une photo du brouillon, la recherche d'adresse remplit le lieu). `setState` y est interdit par le projet. |
| Envoi en cours / réussi / en erreur | `spotEditorControllerProvider`, un `AsyncNotifier` | Les états Initial / Loading / Data / Error exigés par la grille. |

Alternative écartée : mettre **aussi** le texte dans le `Notifier` (`onChanged` à chaque frappe). C'est plus « pur » mais chaque caractère notifierait tous les widgets qui écoutent le brouillon, et le code s'éloignerait du modèle `profile` sans bénéfice visible.

Au clic sur « Publier », la page lit les contrôleurs, complète le brouillon et vérifie `SpotDraftRules.all(draft)`.

> **Notion — `ref.watch`, `ref.read`, `ref.listen`, `select`.** `watch` dans `build` : « redessine-moi quand ça change ». `read` dans un callback (`onPressed`) : « donne-moi la valeur maintenant, sans m'abonner ». `listen` : « préviens-moi pour déclencher un effet » (navigation, bottom sheet d'erreur). `select` réduit l'abonnement à un seul champ : `ref.watch(spotDraftProvider(id).select((d) => d.category))` ne redessine le sélecteur de catégorie **que** si la catégorie change, pas quand on ajoute une photo.

### 4.5. Annotation des photos : un `CustomPainter` écrit à la main

| | Approche | Compromis | Décision |
|---|---|---|---|
| A | `CustomPainter` + `GestureDetector`, environ 150 lignes | Aucun package. Chaque ligne s'explique en soutenance. Le projet a déjà un painter (`pin_painter.dart`). Fonctions volontairement limitées : trait libre, couleur, épaisseur, annuler, effacer. | **Retenue** |
| B | Package d'édition d'image (`image_painter`, `pro_image_editor`…) | Plus de fonctions (texte, formes, recadrage) mais boîte noire, dépendance à justifier et à maintenir, thème et traductions à part. | Écartée |

Comment ça marche :
- Un **trait** = une couleur, une épaisseur, une liste de points. Les points sont stockés **en proportion de l'image** (de 0 à 1), pas en pixels d'écran : le dessin reste juste quel que soit l'écran, et l'export se fait à la résolution de la photo.
- La liste des traits vit dans un `Notifier<List<Stroke>>` : « annuler » retire le dernier. Seul le widget du canevas l'écoute, enveloppé dans un `RepaintBoundary`.
- **Export** : on redessine la photo puis les traits sur un `Canvas` hors écran (`PictureRecorder`), on obtient une image, on l'encode en PNG et on l'écrit dans le même dossier de cache que la photo d'origine. Le brouillon remplace alors le chemin de la photo par celui du fichier annoté.

Limite assumée : Flutter ne sait encoder qu'en **PNG**, plus lourd qu'un JPEG. La photo est donc limitée à 1600 px de côté au moment du choix, et la règle Storage accepte 10 Mo. Si la taille pose problème à l'usage, on ajoutera le package `image` pour ré-encoder en JPEG dans un isolate (à justifier à ce moment-là).

### 4.6. Lieu : GPS et recherche d'adresse derrière une Cloud Function

Le spot stocke **deux** informations : `location` (coordonnées) et `address` (texte, obligatoire). Donc :
- « Ma position » donne des coordonnées, il faut les transformer en adresse (**géocodage inverse**) ;
- la recherche textuelle donne des suggestions, chacune avec son adresse et ses coordonnées (**géocodage**).

| | Approche | Compromis | Décision |
|---|---|---|---|
| A | Package `geocoding` (géocodeur natif d'Android / iOS) | Gratuit, sans clé, sans serveur. Mais pas de suggestions pendant la frappe, qualité variable selon l'appareil, et **aucune clé à masquer** : le critère de la grille reste non démontré. | Écartée |
| B | Deux Cloud Functions *callable* (`searchAddress`, `reverseGeocode`) qui appellent un service de géocodage avec une clé gardée dans Secret Manager | Un peu de TypeScript et un compte à créer. En échange : la clé ne quitte jamais le serveur, la Function refuse les appels non connectés, et le service peut changer sans republier l'app. C'est exactement ce que `backend-firebase.md` annonce (« proxy des API tierces »). | **Retenue** |

Fournisseur proposé : **Geoapify** (autocomplétion + géocodage inverse, données OpenStreetMap donc cohérentes avec la carte OpenFreeMap). Alternatives équivalentes : LocationIQ, MapTiler, Mapbox. Conditions et quotas gratuits à vérifier au moment de créer le compte : **décision d'équipe** (§10).

Côté app, le domaine ne voit qu'une interface :

```dart
abstract interface class GeocodingRepository {
  Future<List<AddressSuggestion>> search(String query, {required String languageCode});
  Future<String> addressOf(GeoPosition position, {required String languageCode});
}
```

> **Notion — `abstract interface class` et inversion de dépendance.** Une interface est un **contrat** : la liste des méthodes, sans leur code. Le use case `SearchAddress` reçoit un `GeocodingRepository` sans savoir s'il parle à une Cloud Function, à Geoapify ou à un faux de test. En production, un provider Riverpod lui donne `FunctionsGeocodingRepository` ; en test, `FakeGeocodingRepository`. C'est le **D** de SOLID.

> **Notion — `Future`, `async` / `await`.** Un `Future<T>` est une valeur qui arrivera plus tard (réponse réseau, photo choisie). `await` attend sans bloquer l'interface ; une fonction qui utilise `await` est marquée `async`. Un `Stream<T>` est une suite de valeurs dans le temps : le projet s'en sert pour les **lectures** Firestore (le document peut changer), et de `Future` pour les **écritures** (une action, un résultat).

Détails de comportement :
- La recherche part 400 ms après la dernière frappe et à partir de 3 caractères (*debounce*), pour ne pas payer une requête par lettre.
- La position GPS réutilise `getCurrentPositionProvider` de `map` (provider d'infrastructure, seul import autorisé entre features) : pas de second code de permission.
- Permission refusée : le message existant (`LocationDeniedFailure`) s'affiche et la recherche textuelle reste disponible.
- L'adresse renvoyée reste **modifiable** à la main (le géocodage inverse se trompe parfois de numéro).

### 4.7. Écriture : qui écrit quoi

**Ordre d'une création**
1. Le client demande un id à Firestore (`collection('spots').doc().id`, calculé localement, sans réseau).
2. Il envoie les photos dans Storage sous `spots/{uid}/{spotId}/photo_<n>.<ext>` (`<n>` = position de la photo). À l'édition, les nouvelles photos s'appellent `photo_<horodatage>_<n>.<ext>` : elles n'écrasent jamais un fichier déjà publié.
3. Il écrit le document avec les URL obtenues.

Les photos d'abord, comme pour l'avatar : un document ne pointe jamais vers une image absente. Contrepartie (déjà documentée pour les avatars) : si l'étape 3 échoue, les fichiers restent orphelins.

Le **uid dans le chemin** est ce qui permet deux règles simples : Storage vérifie « tu écris dans ton dossier », Firestore vérifie « chaque URL de `media` pointe dans le dossier de l'auteur ». Sans lui, n'importe quelle URL externe pourrait être enregistrée comme photo d'un spot.

**Document écrit par le client**

| Champ | Création | Édition |
|---|---|---|
| `title`, `description`, `category`, `address`, `location`, `media`, `tags` | oui | oui |
| `authorId` | = uid connecté | interdit de le changer |
| `createdAt` | heure du serveur | interdit de le changer |
| `updatedAt` | heure du serveur | heure du serveur |
| `geohash`, `averageRating`, `ratingCount`, `favoriteCount`… | **jamais** | **jamais** |

**Compteurs à la création**

| | Approche | Compromis | Décision |
|---|---|---|---|
| A | Le client écrit les compteurs à `0`, la règle vérifie `== 0` | Pas de changement côté Function, mais la règle doit lister les compteurs, donc dépend de la refonte des avis qui supprime `commentCount`. | Écartée |
| B | Le client n'écrit **aucun** champ serveur ; `onSpotWritten` pose `geohash` **et** les compteurs à 0 quand le spot est créé | La phrase « un client n'écrit jamais les compteurs » devient vraie sans exception, et la liste des compteurs n'existe qu'à un endroit (la Function). L'app lit déjà un compteur absent comme `0` (`SpotDto.fromFirestore`). | **Retenue** |

**Règles Firestore** (esquisse)

```
match /spots/{spotId} {
  allow read:   if request.auth != null;
  allow create: if isOwner(request.resource.data.authorId)
                && request.resource.data.keys().hasOnly(editable.concat(['authorId','createdAt','updatedAt']))
                && isValidSpot(request.resource.data)
                && request.resource.data.createdAt == request.time;
  allow update: if isOwner(resource.data.authorId)
                && request.resource.data.diff(resource.data).affectedKeys().hasOnly(editable.concat(['updatedAt']))
                && isValidSpot(request.resource.data);
  allow delete: if isOwner(resource.data.authorId) || isAdmin();
}
```

`affectedKeys().hasOnly([...])` est la garde importante de l'édition : « seuls ces champs ont le droit d'avoir changé ». Elle protège d'un coup `authorId`, `createdAt`, `geohash` et tous les compteurs, présents ou futurs.

Les règles ne savent pas faire de boucle : pour valider chaque élément de `media` (10 au plus), on appelle une petite fonction position par position (`count < 3 || isValidMedia(media[2], …)`). C'est verbeux mais lisible, et testé à l'émulateur.

**Ce que l'émulateur a appris** (étape 4) : une requête est limitée à **1000 expressions évaluées**. La première version, qui vérifiait aussi les tags un par un, dépassait ce plafond avec 10 photos et 10 tags. D'où deux ajustements :
- les tags sont vérifiés **d'un seul coup** : collés avec des virgules, comparés à un motif (`[^,]{1,24}` répété), puis redécoupés pour vérifier qu'on retombe sur la même liste. Conséquence : un tag ne contient pas de virgule, et `SpotDraftRules.cleanTags` coupe aux virgules ;
- les valeurs réutilisées (`media`, sa taille, le motif d'URL) sont calculées une fois avec `let`.

Marge mesurée ensuite : les contrôles des médias peuvent être doublés sans atteindre le plafond (pas triplés), et un test garde le cas le plus coûteux sous surveillance.

**Médias à l'édition** : un média déjà présent dans le document (`item in resource.data.media`) peut être conservé tel quel ; seul un **nouveau** média doit être une photo du dossier de l'auteur. Sans cette exception, un spot contenant une vidéo (celles du seed) ne pourrait plus être modifié.

**Règles Storage** : `spots/{uid}/{spotId}/{fichier}` : lecture pour tout connecté ; création **et remplacement** si `request.auth.uid == uid` (le remplacement sert quand un envoi hors ligne est rejoué, §4.9), nom conforme, image `jpeg` / `png` / `webp` / `heic`, moins de 10 Mo. Pas de suppression par le client : c'est la Function de suppression qui nettoie.

**Cloud Functions**
- `onSpotWritten` : à la création, pose aussi les compteurs (en plus du `geohash`). Ils sont **recomptés** plutôt qu'écrits à `0` en dur : l'ordre des déclencheurs n'est pas garanti, et un `0` tardif écraserait une note déjà comptée. La garde contre la boucle d'écriture est conservée (rien à écrire = on s'arrête).
- `onSpotDeleted` : supprime les sous-collections du spot et ses fichiers Storage (§4.8).
- `searchAddress` et `reverseGeocode` (*callable*, `us-central1`) : refusent un appel non connecté, valident l'entrée (longueur du texte, bornes des coordonnées), appellent le service avec le secret `GEOCODING_API_KEY`, ne renvoient que `{ label, latitude, longitude }`. Le découpage suit `aggregates.ts` / `geohash.ts` : une fonction **pure** qui transforme la réponse du service (testée avec `node --test`), et un déclencheur fin dans `index.ts`.

### 4.8. Suppression : l'auteur ou un administrateur

**Comment l'app sait qui est admin**

| | Approche | Compromis | Décision |
|---|---|---|---|
| A | *Custom claim* Firebase Auth : `admin: true` inscrit dans le jeton de connexion par un script serveur | Le jeton est signé par Firebase : impossible de se le donner soi-même. Les règles le lisent sans rien coûter (`request.auth.token.admin`). Limite : le jeton se rafraîchit au plus tard après une heure, ou à la reconnexion. | **Retenue** |
| B | Une collection `admins/{uid}`, vérifiée par `exists()` dans les règles | Simple à lire dans la Console, mais chaque vérification est une lecture Firestore facturée, et l'app doit lire ce document en plus. | Écartée |
| C | Un champ `role` dans `users/{uid}` | L'utilisateur écrit son propre profil : il faudrait verrouiller ce champ dans les règles, et on mélangerait profil public et privilège. Une erreur de règle donnerait les droits d'admin à tout le monde. | Écartée |

- Script `functions/scripts/set-admin.ts` (Admin SDK, lancé par un membre de l'équipe comme le seed) : `npm --prefix functions run set-admin -- --project <id> --uid <uid>` (`--revoke` pour retirer).
- Règle : `function isAdmin() { return request.auth != null && request.auth.token.admin == true; }`.
- App : `AuthRepository.isAdmin()` lit le claim dans le jeton ; `isAdminProvider` l'expose. Le domaine décide qui voit quoi, en Dart pur :

```dart
abstract final class SpotPermissions {
  static bool canEdit(Spot spot, {required String? userId}) =>
      userId != null && spot.authorId == userId;            // un admin ne réécrit pas le spot d'un autre
  static bool canDelete(Spot spot, {required String? userId, required bool isAdmin}) =>
      userId != null && (isAdmin || spot.authorId == userId);
}
```

L'app **cache** un bouton, les règles **interdisent** l'action : les deux sont nécessaires. Cacher le bouton est du confort ; seule la règle protège vraiment, car une app modifiée peut appeler Firestore sans passer par nos écrans.

**La cascade est faite par le serveur.** Le client supprime seulement le document `spots/{id}`. La Function `onSpotDeleted` supprime ensuite les sous-collections (avis, réponses, favoris) avec `recursiveDelete`, et les fichiers du dossier Storage `spots/{authorId}/{spotId}/`. Pourquoi pas depuis le client : les règles lui interdisent, à raison, de supprimer les avis des autres ; et si l'app se ferme au milieu, il resterait des orphelins. Les Functions de recomptage ignorent déjà un spot disparu (`NOT_FOUND`).

**Écran** : « Supprimer » dans le menu de la fiche, visible si `canDelete`, avec une confirmation qui prévient que les avis et les photos partent aussi. Ensuite retour à la carte. Désactivé hors ligne.

### 4.9. Création hors ligne : une file d'attente locale (*outbox*)

| | Approche | Compromis | Décision |
|---|---|---|---|
| A | S'appuyer sur le cache hors ligne de Firestore | Il met bien en attente l'écriture du **document**, mais pas l'envoi des **photos** dans Storage : le spot arriverait sans images. `architecture.md` le dit déjà. | Écartée |
| B | *Outbox* : le brouillon et ses photos sont enregistrés sur l'appareil, puis rejoués quand le réseau revient | Un peu de code de synchronisation, mais on contrôle tout : ordre, reprises, erreurs, affichage de l'état. | **Retenue** |
| C | B + tâche de fond (`workmanager`) | Publie même app fermée, au prix d'un package, de configuration native Android et iOS, et de tests difficiles. | Non-objectif |

**Déroulé**
1. Hors ligne, le bouton devient « Enregistrer hors ligne ». Le use case `QueueSpot` valide le brouillon, lui donne **tout de suite** son id définitif, copie les photos dans un dossier durable de l'app, et l'ajoute à la file.
2. Un message confirme ; la carte affiche « 1 spot en attente », qui ouvre la liste des spots en attente (état, « Réessayer », « Supprimer »).
3. `SyncPendingSpots` rejoue la file : au démarrage de l'app, à chaque passage hors ligne → en ligne (`isOnlineProvider`), et juste après une mise en attente. Un seul passage à la fois.

**Pourquoi l'id est fixé dès la mise en attente** : c'est ce qui rend le rejeu **idempotent** (le refaire ne change rien de plus). Si l'app est tuée au milieu d'un envoi, on réenvoie les mêmes photos aux mêmes chemins (elles sont remplacées, pas doublées) puis le même document. Avant de rejouer, on vérifie si le spot existe déjà : si oui, la publication avait réussi et on retire simplement l'entrée de la file.

**Erreurs** : pas de réseau (`NetworkFailure`) → on s'arrête, l'entrée reste en attente. Toute autre erreur (refus des règles…) → l'entrée passe à l'état « échec » et reste visible : rien n'est jeté en silence.

**Adresse** : sans réseau, pas de recherche ni de géocodage inverse. L'utilisateur prend sa position GPS (qui marche hors ligne) et peut laisser l'adresse vide : elle est complétée par `ReverseGeocode` au moment de la publication. D'où le paramètre `allowMissingAddress` des règles de validation.

**Stockage local**

| | Approche | Compromis | Décision |
|---|---|---|---|
| A | La file en JSON dans `shared_preferences` (déjà utilisé pour la langue), les photos copiées dans le dossier de documents de l'app | Rien de nouveau à apprendre, suffisant pour quelques brouillons. Nouveau package direct : `path_provider` (équipe Flutter, déjà présent indirectement via `image_picker`), nécessaire parce que le cache d'`image_picker` peut être vidé par le système. | **Proposée** |
| B | Une vraie base locale (Drift, Isar…) | Requêtes, migrations, volumes plus grands : c'est le choix à faire pour le cache de consultation du §2.6, que l'équipe n'a pas encore tranché. | Plus tard |

La file est derrière une interface (`PendingSpotRepository`) : le jour où l'équipe choisit sa base locale pour le §2.6, on remplace **un** fichier de la couche data, sans toucher au domaine ni aux écrans.

Les spots en attente sont rangés par `authorId` : après un changement de compte sur le même appareil, on ne publie pas ceux de l'autre utilisateur.

## 5. Côté app

### Arborescence

```
lib/features/spot_editor/
  domain/
    entities/      spot_draft.dart, draft_media.dart, address_suggestion.dart, spot_draft_issue.dart,
                   spot_draft_rules.dart, spot_permissions.dart, pending_spot.dart
    repositories/  spot_editor_repository.dart     newSpotId(), createSpot, updateSpot, deleteSpot
                   geocoding_repository.dart       search(...), addressOf(...)
                   pending_spot_repository.dart    la file d'attente : watch, load, add, remove, markFailed
    usecases/      create_spot.dart, update_spot.dart, delete_spot.dart, search_address.dart,
                   reverse_geocode.dart, queue_spot.dart, sync_pending_spots.dart
  data/
    models/        spot_write_dto.dart             la Map envoyée à Firestore
                   pending_spot_dto.dart           le JSON d'un spot en attente
    mappers/       spot_draft_mapper.dart          SpotDraft + URL -> SpotWriteDto
    datasources/   spot_editor_remote_data_source.dart   seul fichier qui parle à Firestore et Storage
                   geocoding_remote_data_source.dart     seul fichier qui appelle les Functions
                   pending_spot_local_data_source.dart   seul fichier qui lit et écrit la file sur l'appareil
    repositories/  firebase_spot_editor_repository.dart, functions_geocoding_repository.dart,
                   local_pending_spot_repository.dart
  presentation/
    providers/     spot_editor_providers.dart
    pages/         spot_editor_page.dart, photo_annotation_page.dart
    widgets/       spot_editor_form, spot_title_field, spot_description_field, spot_category_selector,
                   spot_media_section, draft_media_tile, add_media_tile, spot_location_section,
                   address_search_field, address_suggestion_tile, spot_tags_field,
                   annotation_canvas, annotation_painter, annotation_toolbar, discard_draft_dialog,
                   delete_spot_dialog, pending_spots_banner, pending_spots_sheet, pending_spot_tile
```

### Use cases

- `CreateSpot(draft, authorId, {spotId})` : nettoie (trim du texte, tags normalisés : minuscules, sans `#`, sans doublon), refuse un brouillon invalide, délègue, renvoie l'id. `spotId` est fourni quand on rejoue un spot mis en attente.
- `UpdateSpot(spotId, draft, authorId)` : même nettoyage.
- `DeleteSpot(spotId)`.
- `SearchAddress(query)` : renvoie une liste vide sous 3 caractères, sans appeler le serveur.
- `ReverseGeocode(position)`.
- `QueueSpot(draft, authorId)` : valide (adresse facultative), fixe l'id, ajoute à la file.
- `SyncPendingSpots(authorId)` : rejoue la file dans l'ordre (§4.9), renvoie le nombre de spots publiés.

Un brouillon invalide qui arrive jusqu'à `CreateSpot` est une **erreur de programmation** (l'écran aurait dû l'empêcher) : le use case lève un `ArgumentError`, comme `Rating` le fait déjà pour une note hors bornes, et non une `Failure` (réservée à ce qui peut arriver normalement : réseau, permission…).

> **Notion — classe appelable.** Un use case a une seule méthode nommée `call`. Dart permet alors d'écrire `createSpot(draft, authorId: uid)` comme si l'objet était une fonction. Le projet nomme ses use cases par l'action (`SaveProfile`, `RateSpot`) : on lit la liste des fichiers de `usecases/` et on connaît tout ce que l'app sait faire.

### Providers (`spot_editor_providers.dart`, écrits à la main)

- **Infrastructure** : `spotEditorRepositoryProvider`, `geocodingRepositoryProvider`, un provider par use case.
- **Brouillon** : `spotDraftProvider(spotId)`, `NotifierProvider.autoDispose.family<SpotDraftNotifier, SpotDraft, String?>`. `spotId == null` : création, brouillon vide. Sinon : édition, brouillon initialisé depuis le spot. Méthodes : `setCategory`, `addPhotos`, `removeMedia`, `replacePhoto` (après annotation), `setLocation`, `addTag`, `removeTag`.
- **Spot à modifier** : `editedSpotProvider(spotId)`, lu via `spotRepositoryProvider` (infrastructure de `spot`, import autorisé). On ne lit pas `spotProvider`, qui appartient aux écrans de `spot`.
- **Suggestions** : `addressSuggestionsProvider(query)`, `FutureProvider.autoDispose.family` avec le délai de 400 ms.
- **Envoi** : `spotEditorControllerProvider`, un `AsyncNotifier<String?>` dont la valeur est l'id du spot enregistré. `SubmitController` (qui est `AsyncNotifier<void>`) ne convient pas tel quel : on a besoin de l'id pour ouvrir la fiche.
- **Annotation** : `annotationProvider`, `Notifier<List<Stroke>>` (`addStroke`, `undo`, `clear`).
- **Suppression** : `deleteSpotControllerProvider` (`SubmitController`), et `isAdminProvider` ajouté à `auth_providers.dart`.
- **File d'attente** : `pendingSpotsProvider` (`StreamProvider` de la liste, pour le bandeau et la feuille) et `pendingSpotsSyncProvider`, gardé en vie par `SpotShareApp`, qui lance `SyncPendingSpots` au démarrage et à chaque retour du réseau.

> **Notion — `family` et `autoDispose`.** `family` fabrique un provider **par paramètre** : `spotDraftProvider(null)` et `spotDraftProvider('abc')` sont deux états indépendants. `autoDispose` détruit l'état quand plus aucun widget ne l'écoute : quitter le formulaire vide le brouillon, sans code de nettoyage.

### Écrans

- **Routes** (`AppRoutes`) : `spotCreate` = `/spots/new`, `spotEdit(id)` = `/spots/:spotId/edit`, et une route enfant `annotate` pour le dessin. **Piège** : `/spots/new` doit être déclarée **avant** `/spots/:spotId`, sinon go_router prend `new` pour un id de spot.
- **Entrées** : un bouton « + » dans `MapOverlays` (la carte fait seulement `context.push(AppRoutes.spotCreate)` : elle n'importe rien de `spot_editor`), et « Modifier » sur la fiche, visible seulement si `spot.authorId == currentUserId`.
- **Une seule page, deux modes** : `SpotEditorPage({String? spotId})`. En édition : squelette pendant le chargement, état d'erreur si le spot est introuvable ou n'est pas le nôtre.
- **Mise en page** : une page qui défile, par sections (Photos, Infos, Catégorie, Lieu, Tags), plutôt qu'un assistant en étapes : moins d'état de navigation, et l'édition montre tout d'un coup. En largeur `expanded` (tablette) : photos et lieu à gauche, champs à droite, via `WindowSize`.
- **Publier** : `LoadingButton`, désactivé pendant l'envoi. Succès : le formulaire est remplacé par la fiche du spot. Erreur : `showErrorBottomSheet` depuis un `ref.listen`, avec « Réessayer ». Hors ligne (`isOnlineProvider`), en création, il devient « Enregistrer hors ligne » et met le spot en attente (§4.9) ; en édition il est désactivé.
- **Supprimer** : dans le menu de la fiche, selon `SpotPermissions.canDelete` (§4.8).
- **Spots en attente** : bandeau sur la carte, qui ouvre la liste.
- **Quitter avec des changements** : `PopScope` + boîte de confirmation.

Le flux complet d'une création :

```
SpotEditorPage ──(Publier)──► spotEditorController ──► CreateSpot (use case)
                                                            │ nettoie + valide
                                                            ▼
                                              SpotEditorRepository (interface)
                                                            │ implémentée par
                                                            ▼
                                        FirebaseSpotEditorRepository ── failureFrom(e)
                                                            │
                                                            ▼
                                        SpotEditorRemoteDataSource ──► Storage puis Firestore
                                                                                │
                                              onSpotWritten (Function) ◄────────┘  geohash + compteurs
```

### Petits déplacements dans le code existant

- `ImageSourceSheet`, `imagePickerProvider` et leurs deux textes passent de `profile` à `core/` : `spot_editor` en a besoin, et une feature n'importe pas les widgets d'une autre.
- Icône et libellé d'une catégorie existent en double (`map/presentation/spot_category_icon.dart` et le `switch` de `SpotCategoryChip`). Un troisième usage arrive : l'extension est déplacée dans `core/` et les trois l'utilisent.
- `SpotDto.fromFirestore` : `createdAt` lu avec une heure estimée tant que le serveur n'a pas répondu (§2, point 2).

## 6. SOLID, appliqué ici

| Principe | En une phrase | Où on le voit |
|---|---|---|
| **S** — responsabilité unique | Une classe n'a qu'une raison de changer. | `SpotDraftRules` change si une règle métier change ; `SpotEditorRemoteDataSource` si Firebase change ; `SpotDraftNotifier` si le formulaire change. Aucune ne fait deux de ces choses. |
| **O** — ouvert / fermé | On ajoute un cas sans réécrire l'existant. | Changer de service de géocodage = une nouvelle implémentation de `GeocodingRepository`, zéro ligne modifiée dans le domaine ou l'UI. Une vidéo locale = un nouveau sous-type de `DraftMedia`. |
| **L** — substitution de Liskov | Une implémentation remplace l'autre sans surprise. | `FakeSpotEditorRepository` prend la place de la version Firebase dans les tests, la page ne voit pas la différence. |
| **I** — ségrégation des interfaces | Plusieurs petits contrats plutôt qu'un gros. | Lire (`SpotRepository`), écrire (`SpotEditorRepository`) et géocoder (`GeocodingRepository`) sont trois interfaces : la carte ne dépend pas de méthodes d'écriture qu'elle n'appelle jamais. |
| **D** — inversion des dépendances | Le métier dépend d'abstractions, pas de Firebase. | Les use cases reçoivent une interface ; c'est un provider Riverpod qui choisit l'implémentation. Le dossier `domain/` n'importe ni Flutter ni Firebase. |

## 7. Tests

- **Domaine** : chaque règle de `SpotDraftRules` aux bornes (2, 3, 80, 81 caractères ; 0, 1, 10, 11 photos) ; `CreateSpot` trime, normalise les tags et refuse un brouillon invalide ; `SearchAddress` n'appelle rien sous 3 caractères ; `SpotDraft.fromSpot`.
- **Data** : `spot_write_dto` n'écrit ni compteur ni `geohash` ; datasource avec `fake_cloud_firestore` (création, mise à jour partielle) et un mock `mocktail` de Storage ; le repository envoie les photos **avant** le document, n'envoie pas deux fois une photo déjà en ligne, et convertit une exception en `Failure`.
- **Providers** : `SpotDraftNotifier` (ajout plafonné à 10 photos, remplacement après annotation, tag en double ignoré) ; contrôleur d'envoi `loading → data` et `loading → error` ; `annotationProvider` (annuler, effacer).
- **Widgets** : erreur de titre visible pendant la frappe ; « Publier » sans photo signale la section Photos ; double tap sur « Publier » = une seule écriture ; mode édition pré-rempli ; « Modifier » absent pour un non-auteur ; « Publier » désactivé hors ligne ; un trait sur le canevas puis « Annuler » ; un écran en largeur tablette.
- **Règles** (émulateurs Firestore et Storage, `npm run test:rules`) : création valide acceptée, y compris aux bornes (10 photos, 10 tags) ; refusée avec l'`authorId` d'un autre, un compteur, un `geohash`, un titre de 2 ou 81 caractères, 0 ou 11 médias, une URL hors de son dossier Storage, une catégorie inconnue, un tag vide, trop long, en double ou avec virgule ; édition refusée pour un non-auteur (même admin) ou si `authorId` / `createdAt` / un compteur change ; Storage : dossier d'un autre refusé, nom ou type non conforme refusé, fichier trop lourd refusé.
- **Functions** : transformation de la réponse du service de géocodage ; `onSpotWritten` pose les compteurs à la création et ne réécrit rien si rien n'a changé.
- **Suppression** : `SpotPermissions` (auteur, admin, autre, visiteur) ; « Supprimer » visible pour l'auteur et pour un admin, absent pour un autre ; confirmation puis retour à la carte ; règles : suppression acceptée pour l'auteur et pour un jeton `admin: true`, refusée pour un autre, et un utilisateur ne peut pas s'écrire un rôle.
- **Hors ligne** : `QueueSpot` accepte une adresse vide et fixe l'id ; `SyncPendingSpots` publie dans l'ordre, s'arrête sur `NetworkFailure`, marque « échec » sur une autre erreur, retire sans réécrire un spot déjà publié, complète une adresse vide ; la file survit à une relecture depuis le stockage (aller-retour JSON) ; widget : hors ligne le bouton met en attente, le bandeau compte les spots, le retour du réseau vide la file.

Nouveaux fakes dans `test/helpers/` : `FakeSpotEditorRepository`, `FakeGeocodingRepository`, `FakePendingSpotRepository`, et `pumpApp` les reçoit.

## 8. Ordre de réalisation

Du bas (le métier) vers le haut (l'écran) : chaque étape se teste seule, et chaque commit compile et passe `fvm flutter analyze` + `fvm flutter test`. Les tests sont écrits avec le code de l'étape.

| # | Étape | Commit(s) |
|---|---|---|
| 1 | Domaine : brouillon, règles, permissions, contrats, use cases, fakes | `feat(spot-editor): add spot draft domain and validation rules` |
| 2 | Correctif `createdAt` absent dans `SpotDto` | `fix(spot): read a spot whose server timestamp is still pending` |
| 3 | Data : DTO d'écriture, datasource Firestore + Storage, repository (créer, modifier, supprimer) | `feat(spot-editor): upload photos and write spots to firestore` |
| 4 | Règles Firestore et Storage (créer, modifier, supprimer, `isAdmin`) + tests à l'émulateur | `feat(spot-editor): let authors write their spots and admins delete them` |
| 5 | `onSpotWritten` initialise les compteurs ; `onSpotDeleted` fait la cascade | `feat(functions): initialize spot counters and clean up deleted spots` |
| 6 | Script `set-admin` + `isAdmin` côté app (feature `auth`) | `feat(auth): read the admin claim of the signed-in user` |
| 7 | Functions de géocodage + secret | `feat(functions): proxy address search behind a secret key` |
| 8 | Géocodage côté app (datasource, repository) | `feat(spot-editor): search addresses through cloud functions` |
| 9 | Partage dans `core` (sélecteur de source d'image, catégorie) | `refactor(core): share image source sheet and category labels` |
| 10 | Providers + routes + page avec titre, description, catégorie, tags | `feat(spot-editor): add the spot form with live validation` |
| 11 | Section Photos : choisir, prévisualiser, retirer | `feat(spot-editor): pick and preview spot photos` |
| 12 | Annotation | `feat(spot-editor): annotate photos by drawing on them` |
| 13 | Section Lieu : GPS + recherche | `feat(spot-editor): locate a spot by gps or address search` |
| 14 | Publication + bouton « + » sur la carte | `feat(map): open the spot form from the map` |
| 15 | Mode édition + « Modifier » sur la fiche | `feat(spot-editor): edit your own spots` |
| 16 | « Supprimer » sur la fiche (auteur ou admin) | `feat(spot-editor): delete a spot as its author or an admin` |
| 17 | Hors ligne, domaine : `PendingSpot`, file d'attente, `QueueSpot`, `SyncPendingSpots` | `feat(spot-editor): queue spots created offline` |
| 18 | Hors ligne, data : stockage local de la file et des photos (`path_provider`) | `feat(spot-editor): keep pending spots on the device` |
| 19 | Hors ligne, écran : mise en attente, bandeau, liste, synchronisation au retour du réseau | `feat(spot-editor): publish offline spots when the network is back` |
| 20 | Docs (ci-dessous) | `docs(spot-editor): document spot creation, editing and offline queue` |
| 21 | Déploiement sur **dev** (règles puis Functions), secret de géocodage, premier admin, essai sur appareil | aucun commit ; lancé par un membre de l'équipe |

Les étapes 4, 5 et 7 touchent `firestore.rules` et `functions/src/index.ts`, que la refonte des avis modifie aussi : les conflits seront réglés au moment de fusionner (décision du 2026-11-29).

## 9. Docs à mettre à jour dans le même changement

- `architecture.md` : section « Création, édition et suppression de spot » (arborescence, providers, routes, piège de l'ordre des routes), `core/widgets` complété, et la section « Offline » mise à jour (file d'attente, ce qui reste à trancher pour le cache de consultation).
- `backend-firebase.md` : modèle (`updatedAt`, chemin Storage des photos), règles de `spots`, rôle admin (claim, script, délai de rafraîchissement du jeton), nouvelles Functions, secret `GEOCODING_API_KEY` et commande `firebase functions:secrets:set`, limites connues (fichiers orphelins si l'écriture échoue après l'envoi).
- `testing.md` : nouveaux fakes et paramètres de `pumpApp`.
- `README.md` : usage réel de `cloud_functions`, service de géocodage retenu et pourquoi, `path_provider` et sa justification, secret à créer, commande pour désigner un admin.
- `CLAUDE.md` : la commande `set-admin` si elle s'ajoute aux commandes courantes.

## 10. Décisions

**Prises le 2026-11-29**
- Suppression par l'auteur ou un admin ; création hors ligne avec publication au retour du réseau.
- Annotation maison (`CustomPainter`), avec la limite du PNG.
- Géocodage par Geoapify derrière une Cloud Function ; le compte et la clé sont créés par l'équipe.
- Tout sur `feat/spot-creation`, conflits réglés après.
- Photos seulement (pas de vidéo dans le formulaire) ; compteurs posés par la Function (personne n'a objecté).

**Encore ouvertes** (un choix est proposé, le travail avance dessus sauf avis contraire)
1. **Rôle admin par *custom claim*** (§4.8) plutôt qu'une collection `admins`.
2. **File d'attente dans un fichier JSON du dossier « documents »** (`path_provider`, §4.9), en attendant le choix d'équipe de la base locale du §2.6. Le plan prévoyait `shared_preferences` pour la liste et `path_provider` pour les photos : un seul fichier à côté des photos suffit, et tout se nettoie en supprimant un dossier.

**À faire par l'équipe, pas par le code**
- Créer le compte Geoapify et poser la clé : `firebase functions:secrets:set GEOCODING_API_KEY --project spotshare-dev-b6185`.
- Désigner le premier admin avec le script `set-admin` une fois écrit.
- Déployer règles et Functions sur dev.

## 11. Écarts entre le plan et le code (mis à jour à la fin de la réalisation)

Ce qui a changé en construisant, et pourquoi. Le reste du document décrit le plan d'origine.

| Sujet | Plan | Réalisé | Pourquoi |
|---|---|---|---|
| Tags dans les règles | vérifiés un par un | vérifiés d'un seul coup (collés par des virgules puis redécoupés) | la limite de 1000 expressions par requête, découverte à l'émulateur (§4.7). Conséquence : pas de virgule dans un tag |
| Médias à l'édition | chaque média doit être une photo du dossier de l'auteur | un média déjà en ligne peut être conservé tel quel | sinon un spot contenant une vidéo ne pourrait plus être modifié |
| Compteurs à la création | `onSpotWritten` écrit `0` | `onSpotWritten` les recompte | l'ordre des déclencheurs n'est pas garanti : un `0` tardif écraserait une note déjà comptée |
| Étape 5 | deux commits | un seul | les deux Functions partagent `index.ts` et la même doc |
| Menu « Modifier / Supprimer » | un bouton écrit dans la fiche (`spot`) | `SpotOwnerMenu` dans `spot_editor`, branché par le routeur (`actionsBuilder`) | `spot` n'importe pas `spot_editor` : pas de dépendance circulaire entre les deux features. Même principe pour la pastille de la carte (`notice`) |
| Erreurs des sections sans champ de texte | non précisé | `draftIssuesVisibleProvider` : visibles après un premier essai d'envoi | ne pas afficher « Ajoute une photo » avant que l'utilisateur ait eu le temps d'en ajouter une |
| Providers | un fichier `spot_editor_providers.dart` | quatre fichiers (formulaire, lieu, annotation, file d'attente) | un fichier par sujet reste lisible ; les imports entre features passent toujours par `spot_editor_providers.dart` et `pending_spot_providers.dart` |
| Annotation | `annotationProvider` (`Notifier<List<Stroke>>`) | `annotationStrokesProvider` + `annotationColorProvider` | la barre d'outils n'écoute que la couleur et « y a-t-il des traits ? », pas chaque point du trait |
| Repository de géocodage | `functions_geocoding_repository.dart` | `firebase_geocoding_repository.dart` | même préfixe que les autres repositories du projet |
| Stockage de la file | `shared_preferences` + `path_provider` | un fichier JSON dans le dossier « documents » (`path_provider` seul) | voir §10 |
| Rejouer une création | « vérifier que le document existe » | `SpotEditorRepository.spotExists` | sans lui, un envoi rejoué serait une *modification* aux yeux des règles, et serait refusé |
| Hors ligne sans position (ajout du 2026-11-29, après le premier essai sur émulateur) | un spot hors ligne exige une position (GPS) | une adresse tapée suffit ; au retour du réseau elle est cherchée, et le spot part seul uniquement si le service est certain du lieu précis (une seule suggestion `exact`), sinon l'utilisateur confirme | sans réseau, pas de suggestions : on ne pouvait créer un spot que sur place. Prendre la première suggestion sans demander risquait de placer le spot dans la mauvaise ville |
| Avis à la place des notes et commentaires (rebase du 2026-11-29 sur `feat/spot-detail`) | compteurs `ratingCount`, `averageRating`, `commentCount`, `favoriteCount` ; sous-collections `ratings` et `comments` | `commentCount` n'existe plus ; `readSpotStats` recompte les `reviews` et les `favorites` ; `onSpotDeleted` efface avis, réponses et favoris | la refonte des avis a fusionné notes et commentaires en un seul document par personne. Le correctif `createdAt` de l'étape 2 a été écarté : la refonte le contenait déjà. Les limites de longueur d'un spot, retirées de `Spot` car inutilisées, y sont revenues : le formulaire s'en sert |

**Vérifié** : `fvm flutter analyze` sans remarque, `fvm flutter test` (533 tests, ceux de la refonte des avis compris), tests unitaires des Functions (55) et tests de règles à l'émulateur (70).

**Pas encore vérifié sur un vrai appareil ni sur le projet Firebase dev** : l'appareil photo et la galerie, le tracé au doigt, la position GPS, l'appel réel à Geoapify (en particulier les valeurs de `rank.confidence`, `rank.match_type` et `result_type`, dont dépend la publication sans confirmation), les déclencheurs `onSpotWritten` / `onSpotDeleted`, et la reprise de la file après un vrai redémarrage. C'est l'objet de l'étape 21.

