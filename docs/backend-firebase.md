# Backend Firebase

## Services

| Service | Usage |
|---|---|
| Firebase Authentication | email/mot de passe + OAuth, session persistée |
| Cloud Firestore | spots, avis, réponses, favoris, profils (temps réel) |
| Cloud Storage | photos des spots et avatars |
| Cloud Functions | logique serveur critique + proxy des API tierces (cartographie, géocodage) |
| Firebase Crashlytics | rapports de plantage et d'erreurs inattendues de l'app |
| Firebase Hosting | domaine des liens partagés : page web « Ouvrir dans SpotShare » et fichiers `.well-known` ; style `map-style.json` des zones de carte hors ligne |

## Authentification

| Fournisseur | État | Côté client |
|---|---|---|
| E-mail / mot de passe | implémenté | `firebase_auth` ; l'écran e-mail demande à la Function `isEmailRegistered` si le compte existe, puis ouvre la connexion ou la création (voir [architecture.md](architecture.md#authentification)) |
| Google | implémenté | `google_sign_in` ouvre le sélecteur de compte, puis `signInWithCredential(GoogleAuthProvider.credential(idToken: …))` |
| Apple | non prévu pour l'instant | `signInWithProvider(AppleAuthProvider())` de `firebase_auth` ; à confirmer sur appareil avant d'ajouter `sign_in_with_apple` |

Politique de mot de passe : l'app exige 8 caractères dont un chiffre à la création (`PasswordPolicy`). Régler la même politique dans la console (Authentication › Paramètres › Règles de mot de passe) **des deux projets** pour que le serveur l'impose aussi ; la laisser en mode « avertir » pour ne pas bloquer la connexion des comptes créés avec l'ancien minimum de 6 caractères.

Énumération des e-mails : l'app demande si un e-mail a un compte, pour montrer un écran de connexion ou de création. C'est un compromis assumé : n'importe qui peut savoir si un e-mail est inscrit. La question passe par la Cloud Function `isEmailRegistered` (Admin SDK, `getUserByEmail`), car `firebase_auth` 7 n'a plus `fetchSignInMethodsForEmail` ; le réglage « Protection contre l'énumération des e-mails » de la console n'a donc pas besoin d'être modifié. Limite : un compte créé uniquement avec Google est vu comme existant et arrive sur l'écran de connexion par mot de passe (« Mot de passe oublié » lui en crée un).

Réinitialisation du mot de passe : `sendPasswordResetEmail` envoie l'e-mail Firebase (modèle à personnaliser dans la console des deux projets). Un e-mail inconnu réussit en silence pour ne pas révéler l'existence d'un compte ; l'UI affiche donc toujours le même message de confirmation.

Chaque fournisseur s'active dans la console **des deux projets** (dev et prod). Pour Google sur Android : `google_sign_in` lit le client web dans `google-services.json`, et le projet Firebase doit connaître les empreintes SHA-1/SHA-256 de chaque flavor (un `oauth_client` de `client_type` 1 apparaît alors dans le fichier). Ajouter les empreintes dans la console, puis régénérer la config avec `scripts/flutterfire-config.sh <flavor>`. Côté iOS, le client OAuth et l'URL scheme sont déjà branchés par configuration de build (voir [flavors.md](flavors.md#ios)). Pour Apple : capability « Sign in with Apple » sur les deux bundle ids ; côté Android, Service ID et clé Apple renseignés dans la console Firebase. Apple impose de proposer « Sign in with Apple » dès qu'une app iOS propose une connexion tierce comme Google.

L'annulation par l'utilisateur n'est pas une erreur : `signInWithGoogle` se termine sans rien faire. Une erreur non reconnue devient `UnknownFailure` et sa cause est écrite dans la console de debug et envoyée à Crashlytics (`failureFrom`). Cas restant à traiter : `account-exists-with-different-credential` (même e-mail déjà utilisé par un autre fournisseur), e-mail masqué par Apple.

Architecture côté app : [architecture.md](architecture.md#authentification).

### Rôle administrateur

Un administrateur peut supprimer n'importe quel spot (modération). Le rôle est un *custom claim* `admin: true` inscrit dans le jeton de connexion Firebase Auth : le jeton est signé par Firebase, personne ne peut se le donner depuis l'app.

- **Le poser ou le retirer** (un membre de l'équipe, identifiants `gcloud auth application-default login` comme pour le seed) :

  ```bash
  npm --prefix functions run set-admin -- --project spotshare-dev-b6185 --uid <uid>
  npm --prefix functions run set-admin -- --project spotshare-dev-b6185 --uid <uid> --revoke
  ```

  L'uid se lit dans la Console (Authentication → Utilisateurs). Le script (`functions/scripts/set-admin.ts`) n'accepte que les deux projets connus et conserve les autres claims de l'utilisateur.
- **Les règles** le lisent sans lecture Firestore : `isAdmin()` dans `firestore.rules` (`request.auth.token.admin == true`).
- **L'app** le lit avec `AuthRepository.isAdmin()` (`getIdTokenResult().claims`), exposé par `isAdminProvider`. Il ne sert qu'à afficher un bouton : seule la règle protège vraiment.
- **Délai** : un jeton déjà émis garde ses anciens claims jusqu'à son renouvellement (une heure au plus) ou la reconnexion.

## Configuration

- Un projet Firebase par flavor (`spotshare-dev-b6185` pour dev, `spotshare-b7f94` pour prod). La config de chaque flavor se génère avec `scripts/flutterfire-config.sh <flavor>`, jamais à la main : voir [flavors.md](flavors.md).
- Ces fichiers contiennent des identifiants **publics** de projet Firebase : ils sont versionnés pour que le correcteur puisse builder. La sécurité repose sur les règles Firestore et Storage, pas sur leur secret. App Check n'est pas activé.
- Code des Cloud Functions (TypeScript, Node 22) dans `functions/`, règles à la racine (`firestore.rules`, `storage.rules`), le tout versionné avec l'app.

## Modèle de données

| Emplacement | Contenu | Écrit par |
|---|---|---|
| Firestore `users/{uid}` | `displayName` (2–30 car.), `bio` (≤ 160), `username` (obligatoire à la création, `[a-z0-9._]{3,20}`, réservé dans `usernames` dans la même écriture, jamais modifié), `avatarUrl` (`null` ou URL de téléchargement d'un avatar de son propre dossier Storage : une URL externe est refusée), `favoriteCategories` (≤ 6 catégories de spot connues), `updatedAt` (horodatage serveur) | l'utilisateur lui-même |
| Firestore `usernames/{username}` | `uid` du propriétaire. Créé seulement avec le profil qui porte ce nom (vérifié par `getAfter`), jamais modifié ni supprimé ; lisible par tout connecté (vérification de disponibilité) | l'utilisateur lui-même, à la création de son profil |
| Storage `users/{uid}/avatar_<timestamp>.<ext>` | avatar : `jpg`, `jpeg`, `png`, `webp` ou `heic`, type MIME correspondant envoyé explicitement, < 5 Mo | l'utilisateur lui-même |

Le document de profil est public pour tout utilisateur connecté (auteur d'un spot, d'un avis ou d'une réponse) : il ne contient donc rien de privé. L'écriture se fait en `merge` pour ne pas écraser de futurs champs gérés côté serveur (compteurs…), qu'il faudra ajouter à la liste `hasOnly` des règles.

### Spots, avis, réponses, favoris

| Emplacement | Contenu | Écrit par |
|---|---|---|
| Firestore `spots/{spotId}` | `title` (3–80), `description` (0–2000, texte brut), `category` (`cafe`, `viewpoint`, `streetArt`, `restaurant`, `park`, `other`), `address` (1–200), `location` (geopoint), `media` (1–10 éléments `type`, `url`, `thumbnailUrl?`, `durationMs?`), `tags` (0–10, chacun de 1 à 24 caractères, sans virgule ni doublon), `authorId`, `createdAt` et `updatedAt` (horodatage serveur) | l'auteur du spot (feature `spot_editor`) ; suppression : l'auteur ou un administrateur |
| Storage `spots/{uid}/{spotId}/photo_<n>.<ext>` | photo d'un spot (`photo_<horodatage>_<n>.<ext>` pour une photo ajoutée à l'édition) : `jpg`, `jpeg`, `png`, `webp` ou `heic`, type MIME correspondant, < 10 Mo | l'auteur du spot (`uid`) |
| idem, champs serveur | `geohash`, `averageRating`, `ratingCount` (= nombre d'avis), `ratingDistribution` (nombre d'avis par note : `{"1": n, …, "5": n}`), `favoriteCount` | Cloud Functions uniquement |
| Firestore `spots/{spotId}/reviews/{uid}` | `rating` (entier 1–5), `text` (0–500, vide = avis sans message), `highlights` (facultatif, 0–6 ids de « Ce que tu as aimé » sans doublon, liste fermée = `ReviewHighlight`), `photos` (facultatif, 0–4 éléments `{url}` pointant dans `review_photos/{spotId}/{uid}/`), `createdAt` (première publication, jamais modifié ensuite), `updatedAt` (dernière modification) ; `replyCount` en plus, absent tant qu'aucune réponse | l'utilisateur `uid` (`replyCount` : Cloud Functions uniquement) |
| Storage `review_photos/{spotId}/{uid}/photo_<horodatage>_<n>.<ext>` | photo d'un avis : `jpg`, `jpeg`, `png`, `webp` ou `heic`, type MIME correspondant, < 10 Mo | l'auteur de l'avis (`uid`) |
| Firestore `spots/{spotId}/reviews/{uid}/replies/{replyId}` | `authorId`, `text` (1–500, non vide après trim), `createdAt` (horodatage serveur) | l'auteur de la réponse |
| Firestore `spots/{spotId}/favorites/{uid}` | `createdAt` (horodatage serveur), `uid` (répète l'id du document : la requête « mes favoris » filtre dessus) | le propriétaire `uid` |

L'id d'un avis ou d'un favori est l'uid : un seul avis par personne par construction. Les réponses sont à un seul niveau et n'existent que sous un avis avec message. `ratingCount` est le nombre d'avis, car chaque avis porte une note. Nom et avatar des auteurs sont lus dans `users/{uid}`, jamais recopiés.

#### Ce que le client écrit dans un spot

- Le client n'écrit que le contenu (`title`, `description`, `category`, `address`, `location`, `media`, `tags`), `authorId`, `createdAt` (création seulement) et `updatedAt`.
- Il n'écrit jamais `geohash` ni les compteurs : les règles refusent ces clés à la création et tout changement à l'édition. À la création, la Cloud Function `onSpotWritten` pose `geohash` (à partir de `location`) et les compteurs ; pendant le court instant qui précède, l'app lit un compteur absent comme `0` (`SpotDto.fromFirestore`).
- L'id du spot est généré par le client avant l'envoi : les photos partent d'abord dans Storage sous `spots/{uid}/{spotId}/`, puis le document est écrit avec leurs URL. Si l'écriture échoue, les fichiers restent orphelins (même limite que pour l'avatar).
- Une photo retirée d'un spot à l'édition reste dans Storage (le client n'a pas le droit de supprimer) : le dossier est nettoyé à la suppression du spot.

Firestore garde un cache local (activé par défaut sur mobile) : le profil s'affiche hors-ligne s'il a déjà été chargé.

L'écriture est optimiste : `set` met à jour le cache local tout de suite, le flux du profil émet et le routeur part sur l'accueil sans attendre le serveur (hors-ligne compris : l'envoi se fait au retour du réseau). Si le serveur refuse ensuite l'écriture, le document disparaît du cache et le routeur ramène vers la création du profil, sans message d'erreur. D'où une validation client identique aux règles : longueurs vérifiées côté client (`UserProfile.lengthOf`, qui compte des points de code). Attention : `size()` dans les règles compte des unités UTF-16, donc un emoji vaut 2 côté règles et 1 côté client ; un texte proche de la limite avec des emojis peut passer la validation client et être refusé par le serveur.

Limites connues :
- avec un nouvel avatar, l'upload Storage passe avant l'écriture : hors-ligne, le bouton reste en chargement jusqu'au retour du réseau ou à l'échec de l'upload (20 s, `firebaseStorageProvider`) ;
- si l'upload réussit mais que l'écriture échoue, le fichier reste orphelin dans Storage.
- l'ancien avatar n'est jamais supprimé (et `storage.rules` n'autorise pas la suppression) : un avatar remplacé depuis la page d'édition du profil reste dans Storage.

## Règles de sécurité Firestore / Storage

Fichiers versionnés à la racine : `firestore.rules`, `firestore.indexes.json` et `storage.rules`, référencés par `firebase.json`. Les alias de projets sont dans `.firebaserc` (`dev`, `prod`). Déploiement avec `scripts/deploy-rules.sh` (lance `firebase deploy --only firestore:rules,firestore:indexes,storage` sur chaque projet) :

```bash
./scripts/deploy-rules.sh dev            # ou prod, ou all pour les deux
./scripts/deploy-rules.sh all --dry-run  # vérifie la compilation sans déployer
```

Déployer d'abord sur dev et vérifier sur l'app avant prod. Prérequis par projet : base Firestore et Storage créés dans la console (Storage demande le forfait Blaze sur les nouveaux projets).


- Tout est refusé par défaut, puis ouvert explicitement collection par collection.
- `spots/{spotId}` : lecture pour tout utilisateur connecté.
  - **Création** : `authorId == request.auth.uid`, id du spot fait de lettres, chiffres, `_` ou `-` (64 au plus), clés limitées au contenu + `authorId`, `createdAt`, `updatedAt` (donc ni `geohash` ni compteur), `createdAt` et `updatedAt` égaux à `request.time`, contenu valide (bornes du tableau « Modèle de données »).
  - **Édition** : par l'auteur seulement (un administrateur ne réécrit pas le spot d'un autre) ; `diff().affectedKeys()` n'autorise un changement que sur le contenu et `updatedAt`, ce qui protège `authorId`, `createdAt`, `geohash` et les compteurs ; `updatedAt == request.time` ; contenu valide.
  - **Médias** : à la création, chaque média est une photo `{type, url}` dont l'URL de téléchargement pointe dans `spots/{authorId}/{spotId}/` (une URL externe est refusée). À l'édition, un média déjà présent dans le document peut être conservé tel quel (y compris une vidéo du seed) ; tout nouveau média suit la règle de la création.
  - **Suppression** : l'auteur, ou un administrateur (*custom claim* `admin: true` dans le jeton, que seul un script serveur peut poser). Le client ne supprime que le document.
  - Les règles n'ont pas de boucle : les médias sont vérifiés position par position, les tags d'un seul coup (collés par des virgules puis redécoupés). Une requête est limitée à **1000 expressions** : le cas le plus coûteux (10 nouvelles photos, 10 tags) est testé. Marge mesurée à l'émulateur : les contrôles des médias peuvent être doublés sans atteindre le plafond, pas triplés. Tout ajout dans `isValidSpot` doit repasser ce test.
- Storage `spots/{uid}/{spotId}/{fichier}` : lecture pour tout connecté ; création et remplacement si `request.auth.uid == uid`, nom `photo_<n>` ou `photo_<horodatage>_<n>` avec une extension d'image, type MIME image, moins de 10 Mo ; pas de suppression par le client.
- Storage `review_photos/{spotId}/{uid}/{fichier}` : mêmes contrôles, sous l'uid de l'auteur de l'avis ; pas de suppression par le client (les Functions `onReviewDeleted` et `onSpotDeleted` nettoient).

### Index composites

`firestore.indexes.json` déclare les deux index des filtres et tris de la liste « Tous les avis » (collection `reviews`) : `rating` croissant + `createdAt` décroissant (une note précise ou « 3 ★ et moins » en `whereIn`, du plus récent au plus ancien) et `rating` décroissant + `createdAt` décroissant (« Mieux notés », avec ou sans `rating <= 3`). Firestore refuse une requête sans son index : déployer les index avec les règles (`./scripts/deploy-rules.sh`). La construction d'un index prend quelques minutes après le premier déploiement.
- `spots/{spotId}/favorites/{uid}` : lecture et suppression par le propriétaire seulement ; création (et réécriture) si `uid == request.auth.uid`, le spot existe, clés `createdAt == request.time` et `uid` égal à l'id du document. Le compteur `favoriteCount` reste écrit par les Functions.
- « Mes favoris » (`collectionGroup('favorites')` filtrée sur `uid`, page de profil) : règle `match /{path=**}/favorites/{userId}`, lecture seulement si `resource.data.uid == request.auth.uid`. Pour une requête, l'id du document n'est pas connu : la règle porte sur le champ `uid`, donc une requête sans ce filtre (ou sur le `uid` d'un autre) est refusée.
- Index composites (`firestore.indexes.json`) de la page de profil : `spots` (`authorId` ↑, `createdAt` ↓) pour les spots d'un auteur, `favorites` en portée *collection group* (`uid` ↑, `createdAt` ↓) pour mes favoris. À déployer avec les règles (`./scripts/deploy-rules.sh`).
- `spots/{spotId}/reviews/{uid}` : lecture pour tout connecté.
  - Création : `uid == request.auth.uid`, le spot existe et l'utilisateur n'en est pas l'auteur (lecture du spot par `get()`), clés `rating`, `text`, `createdAt`, `updatedAt` obligatoires, `highlights` et `photos` facultatives, rien d'autre ; `rating` entier de 1 à 5, `text` de 500 caractères au plus (vide accepté), `highlights` liste de 6 ids connus au plus sans doublon, `photos` liste de 4 `{url}` au plus dont chaque URL est un fichier `photo_…` du dossier `review_photos/{spotId}/{uid}/` (une URL externe ou d'un autre auteur est refusée), `createdAt == updatedAt == request.time`.
  - Modification : propriétaire, mêmes contrôles sur `rating` et `text`, `createdAt` inchangé, `updatedAt == request.time`, `replyCount` inchangé (réservé aux Functions).
  - Suppression : propriétaire.
- `spots/{spotId}/reviews/{uid}/replies/{replyId}` : lecture pour tout connecté ; création si l'avis existe et a un message non vide, `authorId == request.auth.uid`, clés exactes `authorId`, `text`, `createdAt`, texte de 1 à 500 caractères et non vide après `trim()`, `createdAt == request.time` ; suppression de sa propre réponse seulement ; pas de modification.
- Les règles sont versionnées et testées avec les émulateurs Firestore et Storage (voir ci-dessous).

### Tester les règles

`functions/test/rules.test.ts` (`@firebase/rules-unit-testing`, `node --test`) vérifie chaque règle Firestore ci-dessus (dont favoris, points forts et photos d'avis) et les règles Storage des photos de spots et d'avis, cas autorisés et refusés (celles des avatars ne sont pas encore testées). Aucun projet réel n'est touché : les émulateurs Firestore et Storage (ports dans `firebase.json`) tournent sous l'id `demo-spotshare`.

```bash
cd functions
npm ci
npm run build
npm run test:rules
```

Prérequis en local (la CI les installe elle-même) : `firebase-tools` installé et un JDK 21 ou plus **dans le `PATH`** (pas seulement `JAVA_HOME`), par exemple :

```bash
export PATH="$(/usr/libexec/java_home -v 21)/bin:$PATH"
```

Le script `test:rules` appelle `"$npm_node_execpath"` car le binaire autonome de `firebase` injecte son propre `node` dans la commande lancée : il faut donc passer par `npm run test:rules`, pas copier la commande à la main. Sous Windows, `npm` passe par `cmd`, qui ne comprend pas les guillemets simples du script : lancer depuis `functions/` `firebase emulators:exec --only firestore,storage --project demo-spotshare "node --test lib/test/rules.test.js"` (avec `firebase-tools` installé par npm).

Limites des chaînes dans les règles : `size()` compte des unités UTF-16 (comme `String.length` de Dart, utilisé par les champs d'avis et de réponse : cohérent) et `trim()` ne retire que les espaces ASCII ; l'app trime avec Dart avant d'envoyer. `npm test` ne lance que les tests unitaires des Functions (le job CI `functions` fait `npm ci`, `npm run build`, `npm test`) ; les tests de règles, qui démarrent l'émulateur, tournent dans un job CI séparé, `rules` (Node 22, Java 21 Temurin, `npm ci`, `firebase-tools` installé globalement, `npm run build`, `npm run test:rules`).

## Cloud Functions

Code dans `functions/src` (TypeScript, 2nde génération, Node 22). Les compteurs d'un spot sont **dénormalisés** : seules les Functions les écrivent (les règles n'accordent au client aucune écriture sur ces champs du spot : ni à la création, ni à l'édition).

| Function | Déclencheur | Effet |
|---|---|---|
| `onReviewWritten` | écriture de `spots/{spotId}/reviews/{uid}` | recalcule `ratingCount`, `averageRating` (arrondi à 2 décimales, 0 sans avis) et `ratingDistribution` (un `count()` par note) à partir de `reviews` ; ne fait rien si la note est inchangée (message, points forts ou photos modifiés, ou `replyCount` écrit par une Function) |
| `onReviewDeleted` | suppression de `spots/{spotId}/reviews/{uid}` | supprime les réponses de l'avis créées avant la suppression, pour ne laisser aucune réponse orpheline (un avis republié aussitôt garde ses nouvelles réponses), puis ses photos (`review_photos/{spotId}/{uid}/`) |
| `onReplyCreated` / `onReplyDeleted` | création / suppression de `spots/{spotId}/reviews/{uid}/replies/{replyId}` | recalcule `replyCount` sur l'avis (`NOT_FOUND` ignoré si l'avis a été supprimé entre-temps) |
| `onFavoriteCreated` / `onFavoriteDeleted` | création / suppression de `spots/{spotId}/favorites/{uid}` | recalcule `favoriteCount` |
| `onSpotWritten` | écriture de `spots/{spotId}` | calcule `geohash` (précision 9) à partir de `location`, à la création ou quand `location` change ; à la création, pose aussi les compteurs (`ratingCount`, `averageRating`, `favoriteCount`) en les recomptant ; rien si le spot est supprimé ou si rien n'est à écrire (évite la boucle d'écriture) |
| `searchAddress` | appel direct depuis l'app (*callable*) : `{ query, lang }` | relaie la recherche d'adresse à Geoapify et renvoie `{ suggestions: [{ label, latitude, longitude, exact }] }` (5 au plus) ; `exact` est vrai seulement si Geoapify est certain d'avoir trouvé le lieu précis demandé : `rank.confidence` égal à 1, `rank.match_type` égal à `full_match`, et `result_type` égal à `building` ou `amenity` (`isExactMatch` dans `geocoding.ts`). Faux dans le doute. L'app s'en sert pour savoir si une adresse tapée hors ligne peut être placée sans confirmation |
| `reverseGeocode` | appel direct depuis l'app (*callable*) : `{ latitude, longitude, lang }` | relaie le géocodage inverse (position → adresse), même format de réponse (1 résultat) |
| `isEmailRegistered` | appel direct depuis l'app (*callable*, sans connexion) : `{ email }` | renvoie `{ registered }` ; `invalid-argument` si ce n'est pas un e-mail plausible (logique dans `functions/src/accounts.ts`) |
| `onSpotDeleted` | suppression de `spots/{spotId}` | supprime les sous-collections du spot (`recursiveDelete` : avis et leurs réponses, favoris), ses photos dans Storage (`spots/{authorId}/{spotId}/`) puis celles de ses avis (`review_photos/{spotId}/`) |

`favoriteCount` est réservé au serveur : le client crée ou supprime seulement son document `favorites/{uid}`, jamais le compteur.

`geohash` est aussi réservé au serveur : calculé par `onSpotWritten` avec `geofire-common` (précision 9), il reste absent un court instant après la création. L'app ne le lit pas (absent de l'entité et du DTO) : seule la requête de zone le filtre. Il est destiné aux requêtes de proximité de la carte.

**Photos d'avis** : comme pour un spot, elles partent dans Storage avant l'écriture de l'avis ; si l'écriture échoue, ou si une photo est retirée en modifiant l'avis, le fichier reste orphelin jusqu'à la suppression de l'avis ou du spot (le client n'a pas le droit de supprimer).

**Compteurs à la création** : `onSpotWritten` les recompte (`readSpotStats`) au lieu d'écrire `0` en dur. Les déclencheurs n'arrivent pas dans un ordre garanti : si une note était comptée avant que cette Function ne s'exécute, un `0` en dur l'écraserait. La liste des compteurs n'existe ainsi qu'à un endroit, côté serveur.

**Suppression en cascade** : le client supprime seulement le document `spots/{id}` (auteur ou administrateur, voir les règles). `onSpotDeleted` fait le reste côté serveur, parce que les règles interdisent au client de supprimer les avis des autres et qu'une app fermée en cours de route laisserait des orphelins. La suppression des sous-collections déclenche les Functions de recomptage, qui ignorent le spot disparu (`NOT_FOUND`). Le dossier Storage est repéré par `authorId`, lu dans le document supprimé : sans auteur (spot du seed), rien n'est effacé dans Storage. Logique testée sans Firebase dans `functions/test/spot_fields.test.ts` et `spot_cleanup.test.ts`.

Chaque Function **recompte** via une requête d'agrégation (`count()`, `average('rating')`) au lieu d'incrémenter : un événement rejoué ne compte jamais deux fois. Deux déclenchements concurrents peuvent toutefois écrire dans le désordre : le compteur peut alors rester légèrement périmé jusqu'au prochain événement sur le même spot, qui le recalcule. Si le spot a été supprimé entre-temps (erreur gRPC `NOT_FOUND`, code 5), l'écriture est ignorée.

**Géocodage** : le formulaire de spot a besoin de transformer un texte en position (recherche d'adresse) et une position en adresse (bouton « Ma position »). Le service retenu, Geoapify, exige une clé d'API : l'app n'appelle donc jamais Geoapify directement, elle appelle `searchAddress` / `reverseGeocode`, qui ajoutent la clé côté serveur (secret `GEOCODING_API_KEY`, voir « Secrets »). Les deux Functions refusent un appel non connecté (`unauthenticated`), une entrée invalide (`invalid-argument` : texte de 3 à 200 caractères, coordonnées dans les bornes) et renvoient `unavailable` si le service échoue, sans jamais recopier l'URL appelée (elle contient la clé). `lang` vaut `fr` ou `en` (`fr` par défaut). La logique (validation, construction de l'URL, lecture de la réponse) est dans `functions/src/geocoding.ts`, testée sans réseau.

**Région** : `REGION` dans `functions/src/index.ts` (`us-central1`) doit correspondre à la localisation de la base Firestore : `nam5` sur le projet dev, donc `us-central1` (`eur3` aurait donné `europe-west1`). À vérifier dans la Console : Firestore → onglet Base de données. Une région différente fonctionne mais ajoute de la latence et peut échouer au déploiement.

### Déploiement et vérification

Le déploiement des Functions exige le plan Blaze et `firebase login` sur le compte de l'équipe.

Utiliser `firebase-tools` installé via npm (`npm install -g firebase-tools`), pas le binaire autonome (`/usr/local/bin/firebase`, installé par `curl -sL firebase.tools | bash`) : son Node 20 / npm 8 embarqué plante sur l'étape `predeploy` (`Cannot read properties of undefined (reading 'stdin')`). Vérifier avec `which firebase`.

**Ordre sur dev** : règles, puis Functions, puis seed.

```bash
./scripts/deploy-rules.sh dev
./scripts/deploy-functions.sh dev     # attendu : « Deploy complete! »
npm --prefix functions run seed -- --project spotshare-dev-b6185
```

Au déploiement des Functions, la CLI demande de confirmer la suppression de `onRatingWritten`, `onCommentCreated` et `onCommentDeleted` (remplacées par les Functions d'avis) : accepter.

Vérification manuelle sur dev : publier un avis depuis l'app, puis dans la Console (Firestore → `spots/{id}`) contrôler que `ratingCount` et `averageRating` sont à jour ; répondre à un avis et contrôler `replyCount` sur l'avis ; supprimer l'avis et contrôler que ses réponses ont disparu et que `ratingCount` a baissé.

La prod est une étape de livraison : vérifier d'abord que le projet prod est en plan Blaze, puis `./scripts/deploy-rules.sh prod` et `./scripts/deploy-functions.sh prod`.

## Hosting : liens https qui ouvrent l'app

Chaque projet a son site Hosting par défaut, qui sert de domaine aux liens partagés : `spotshare-dev-b6185.web.app` (dev) et `spotshare-b7f94.web.app` (prod). Un lien `https://<domaine>/spots/<id>` ou `/users/<id>` ouvre l'app si elle est installée (côté app : [flavors.md](flavors.md#liens-https-app-links--universal-links)), sinon la page web.

Tout est dans `hosting/`, partagé par les deux sites :

| Fichier | Rôle |
|---|---|
| `index.html` | page servie pour toute URL : « Ouvrir dans SpotShare » (Android) + liens vers les stores |
| `well-known/<flavor>/assetlinks.json` | Android : package du flavor + empreintes SHA-256 autorisées |
| `well-known/<flavor>/apple-app-site-association.json` | iOS : `<TeamID>.<bundle id>` + chemins `/spots/*` et `/users/*` |
| `map-style.json` | source des tuiles, lue par MapLibre pour télécharger une zone de carte (voir [architecture.md](architecture.md#zones-de-carte-hors-ligne)) |

Dans `firebase.json`, deux entrées `hosting` (cibles `dev` et `prod`, rattachées à leur site dans `.firebaserc`) ne diffèrent que par leurs `rewrites` : `/.well-known/…` renvoie vers le fichier du bon flavor. Les deux sites servent donc la même page, mais chacun ses propres `.well-known`.

`"appAssociation": "NONE"` est indispensable : par défaut (`AUTO`), Firebase Hosting génère lui-même `assetlinks.json` et `apple-app-site-association` à partir des apps déclarées dans la console, et ces fichiers passent avant nos rewrites (le fichier iOS généré est vide tant que la console n'a pas de Team ID).

```bash
./scripts/deploy-hosting.sh dev            # ou prod, ou all pour les deux
```

Vérification : `curl https://spotshare-dev-b6185.web.app/.well-known/assetlinks.json` et `…/.well-known/apple-app-site-association` renvoient le JSON du flavor.

À mettre à jour dans les `.well-known` :

- **Empreintes Android** : chaque machine a sa clé de debug (`keytool -list -v -keystore ~/.android/debug.keystore -alias androiddebugkey -storepass android`). Ajouter celle de chaque membre de l'équipe dans `well-known/dev/assetlinks.json`, sinon les liens ouvrent le navigateur sur sa machine. En prod, ajouter l'empreinte de la clé de release (ou de Play App Signing) quand elle existera : pour l'instant la release est signée avec la clé de debug.
- **Team ID Apple** (`DZM5ST9WRH`) : celui du compte Apple Developer payant qui signe l'app. Associated Domains ne marche pas avec un compte gratuit (« Personal Team ») : un build signé autrement ouvre la page web.
- **Lien App Store** : `appStoreUrl` dans `index.html`, à remplacer par la fiche de l'app quand elle sera publiée.

## Données de démo

Script : `functions/scripts/seed.ts` (données dans `seed_data.ts`, testées par `npm test` : types de média reconnus par l'app, ids uniques, spots au même endroit, favoris) (`npm --prefix functions run seed -- --project spotshare-dev-b6185`, identifiants `gcloud auth application-default login`). Il écrit avec l'Admin SDK, donc sans passer par les règles.

| Données | Contenu |
|---|---|
| `users/seed-user-{1..24}` | profils sans avatar |
| `spots/seed-spot-{1..6}` | une catégorie chacun, adresses réelles à Paris ; `seed-spot-1` et `seed-spot-6` appartiennent à `seed-user-1` ; 3 spots avec une vidéo (clips libres de droits de 5 à 10 s, dont Big Buck Bunny en CC-BY (Blender Foundation) ; vignette = image extraite du clip, versionnée dans `functions/scripts/seed_assets/` et envoyée par le seed dans Storage sous `seed/thumbnails/`) |
| `spots/seed-spot-{7..11}` | 5 spots à la même adresse et à la même position (stands d'un marché couvert, 39 rue de Bretagne) : sur la carte, un seul groupe que zoomer ne sépare pas, dont le toucher ouvre la liste des spots (tri, recherche à partir de 5). De 0 à 14 favoris chacun, pour le tri « Plus aimés » |
| `favorites/{uid}` | sur `seed-spot-{7..11}` seulement : les derniers profils du seed (jamais l'auteur du spot), autant que le champ `favorites` du spot ; `createdAt` et `uid`, comme ceux de l'app |
| `reviews/{uid}` | de 0 à 23 avis par spot (`seed-spot-1` : 23, pour la pagination), jamais de l'auteur du spot ; un sur trois sans message |
| `reviews/{uid}/replies/seed-reply-<spot>-<n>` | 1 ou 2 réponses sous les premiers avis avec message, dont une de l'auteur du spot |

Les compteurs `averageRating`, `ratingCount` et `ratingDistribution` sont calculés dans le script avec `ratingStatsFrom` et `ratingDistributionFrom` (les mêmes calculs que les Functions), `replyCount` est écrit sur chaque avis, `favoriteCount` est le nombre de favoris écrits par le script et `geohash` est calculé avec `geohashFor` (comme la Function). Les ids étant fixes, un second lancement réécrit les mêmes documents. Le script écrit avec un `BulkWriter` (un `batch` est limité à 500 opérations). Les avis ou réponses d'un lancement précédent qui n'existent plus dans le script ne sont pas supprimés.

Le script ne s'exécute que pour `spotshare-dev-b6185`. Pour le tester sans toucher au projet réel, le lancer dans l'émulateur Firestore (la variable `FIRESTORE_EMULATOR_HOST` est alors prise en compte par `firebase-admin`). Avec le binaire `firebase` autonome, appeler `node` explicitement :

```bash
cd functions
firebase emulators:exec --only firestore --project spotshare-dev-b6185 \
  "$(which node) node_modules/tsx/dist/cli.mjs scripts/seed.ts --project spotshare-dev-b6185"
```

## Crashlytics

Tout est branché dans `_sendErrorsToCrashlytics` (`lib/main.dart`), juste après `Firebase.initializeApp` :

| Source | Point d'entrée | Type dans la console |
|---|---|---|
| Framework Flutter (build, layout, gestes) | `FlutterError.onError` | plantage |
| Erreur asynchrone non interceptée | `PlatformDispatcher.instance.onError` | plantage |
| Erreur Firebase non reconnue par `failureFrom` | `onUnknownFailure` | non fatale |
| Crash natif (Kotlin, Swift, moteur) | SDK natif, sans code | plantage |

- Une erreur Dart classée « plantage » ne ferme pas forcément l'app : Flutter continue de tourner.
- Les erreurs Flutter `silent` (image réseau introuvable, par exemple hors ligne) ne sont pas envoyées.
- Chaque flavor envoie à son projet Firebase. La collecte est active dans tous les modes de build, y compris debug : les erreurs de développement arrivent dans le projet dev.
- Aucun e-mail, nom ni uid n'est ajouté aux rapports. Le SDK collecte le modèle, l'OS et un identifiant d'installation : à déclarer dans la politique de confidentialité si l'app est publiée.
- Symboles : Android envoie son fichier de mapping par le plugin Gradle `com.google.firebase.crashlytics`, iOS ses dSYM par la build phase `FlutterFire: "flutterfire upload-crashlytics-symbols"`. L'envoi n'a lieu qu'en Release (`uploadDebugSymbols` dans `firebase.json` pour iOS) et demande le réseau.
- Cette build phase iOS est modifiée à la main : elle cherche d'abord le script d'envoi dans `build/ios/SourcePackages`, où Flutter clone les packages Swift. Sans cela, `flutter build ipa` échoue (« Could not find the Crashlytics upload symbols script »), car `BUILD_DIR` pointe vers DerivedData pendant une archive. `scripts/flutterfire-config.sh` remet la version d'origine : après l'avoir lancé, annuler ce changement dans `ios/Runner.xcodeproj/project.pbxproj`.

### Démonstration

1. Lancer le flavor dev, puis Réglages › Debug › « Déclencher une erreur de test ». Le bouton lève une vraie erreur non interceptée ; il n'existe pas en prod (`showDebugTools` n'est passé que par `main_dev.dart`).
2. Fermer et relancer l'app si le rapport n'apparaît pas : les rapports en attente partent au démarrage.
3. Ouvrir la console Firebase du projet `spotshare-dev-b6185` › Crashlytics. Le tout premier rapport peut prendre quelques minutes : en envoyer un avant la soutenance.

## Secrets et variables d'environnement

- **Aucune clé d'API dans le code Flutter** ni dans git. La clé de géocodage est stockée côté serveur (secret Cloud Functions) et l'app appelle une Function qui relaie la requête.
- Secret `GEOCODING_API_KEY` : clé Geoapify (compte gratuit sur geoapify.com → un projet → une clé). À créer **une fois par projet Firebase**, avant de déployer les Functions :

  ```bash
  firebase functions:secrets:set GEOCODING_API_KEY --project dev    # colle la clé quand la commande la demande
  firebase functions:secrets:set GEOCODING_API_KEY --project prod
  ```

  La valeur vit dans Google Secret Manager ; seules `searchAddress` et `reverseGeocode` y ont accès (`secrets: [geocodingKey]`). Sans ce secret, le déploiement de ces deux Functions échoue. Après un changement de clé, redéployer les Functions.
- Aucune valeur non secrète ne dépend de l'environnement aujourd'hui. Si besoin : `--dart-define-from-file=env/<flavor>.json`, fichier ignoré par git, avec un `env/example.json` versionné pour documenter les clés.
- Les fichiers `.env*` sont ignorés par git et non lisibles par l'agent IA.
- Toute nouvelle variable doit être documentée dans le README (section variables d'environnement).

## Côté client

- Firebase n'est appelé que depuis la couche `data` (datasources). Le domaine et la présentation ne voient jamais `FirebaseFirestore`, `DocumentSnapshot`, etc.
- Les `FirebaseException` sont converties en `Failure` dans le repository.
