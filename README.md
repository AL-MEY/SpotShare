<p align="center">
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="docs/branding/icon-dark.png">
    <img src="docs/branding/icon-light.png" alt="Icône de l'app SpotShare" width="140">
  </picture>
  &nbsp;&nbsp;
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="docs/branding/splash-dark.gif">
    <img src="docs/branding/splash-light.gif" alt="Animation de démarrage : l'épingle tombe puis une onde part de sa pointe" width="140">
  </picture>
</p>

<h1 align="center">SpotShare</h1>

<p align="center">
  <a href="https://github.com/AL-MEY/SpotShare/actions/workflows/ci.yml"><img src="https://github.com/AL-MEY/SpotShare/actions/workflows/ci.yml/badge.svg?branch=main" alt="CI"></a>
  <img src="https://img.shields.io/badge/Flutter-3.47.9-02569B?logo=flutter&logoColor=white" alt="Flutter 3.47.9">
  <img src="https://img.shields.io/badge/Firebase-backend-DD2C00?logo=firebase&logoColor=white" alt="Firebase backend">
</p>

Application sociale Flutter (Android et iOS) pour découvrir, publier et partager des « spots » : cafés, points de vue, street art, restaurants, parcs. Projet de fin de module Flutter, ESGI 5A (sujet 1).

**Stack** : Flutter / Dart 3 · Riverpod · Firebase (Auth, Firestore, Storage, Cloud Functions, Hosting, Crashlytics) · Drift · MapLibre

## Sommaire

- [Fonctionnalités](#fonctionnalités)
- [Captures d'écran](#captures-décran)
- [Architecture](#architecture)
- [Modèle de données](#modèle-de-données)
- [Répartition des tâches](#répartition-des-tâches)
- [Installation](#installation)
- [Build de release](#build-de-release)
- [Tests et qualité](#tests-et-qualité)
- [Variables d'environnement et secrets](#variables-denvironnement-et-secrets)
- [Backend Firebase](#backend-firebase)
- [Données de démo](#données-de-démo)
- [Choix techniques](#choix-techniques)
- [Packages retenus](#packages-retenus)
- [Documentation détaillée](#documentation-détaillée)

## Fonctionnalités

| Axe | Contenu |
|---|---|
| Compte et profil | Connexion par e-mail ou Google, mot de passe oublié, parcours d'accueil (profil, goûts, position), modification du profil, spots publiés et favoris |
| Flux | Défilement vertical plein écran de photos et vidéos, onglets « Pour toi » et « À proximité », favori, note et avis depuis le flux |
| Carte | Carte 2D / 3D, regroupement des marqueurs, recherche, filtres par catégorie, spots de la zone affichée |
| Fiche spot | Galerie avec zoom plein écran, adresse, distance, itinéraire, note moyenne, avis avec photos et réponses |
| Création et édition | Formulaire en 4 étapes validé pendant la saisie, appareil photo ou galerie, dessin sur les photos, position GPS ou recherche d'adresse |
| Partage | Feuille de partage native et liens https qui ouvrent le spot ou le profil dans l'app |
| Hors ligne | Spots, auteurs et favoris lus dans la base locale, zones de carte téléchargeables, création d'un spot sans réseau puis publication automatique au retour de la connexion |
| Réglages | Thème clair, sombre ou système ; langue française, anglaise ou système ; téléchargements |

## Captures d'écran

| | Clair, en français | Sombre, en anglais |
|---|---|---|
| Carte | <img src="docs/screenshots/map-light.webp" alt="Carte, thème clair" width="240"> | <img src="docs/screenshots/map-dark.webp" alt="Carte, thème sombre" width="240"> |
| Flux | <img src="docs/screenshots/feed-light.webp" alt="Flux, thème clair" width="240"> | <img src="docs/screenshots/feed-dark.webp" alt="Flux, thème sombre" width="240"> |
| Fiche spot | <img src="docs/screenshots/spot-light.webp" alt="Fiche spot, thème clair" width="240"> | <img src="docs/screenshots/spot-dark.webp" alt="Fiche spot, thème sombre" width="240"> |
| Création | <img src="docs/screenshots/editor-light.webp" alt="Création, thème clair" width="240"> | <img src="docs/screenshots/editor-dark.webp" alt="Création, thème sombre" width="240"> |
| Profil | <img src="docs/screenshots/profile-light.webp" alt="Profil, thème clair" width="240"> | <img src="docs/screenshots/profile-dark.webp" alt="Profil, thème sombre" width="240"> |

## Architecture

Clean Architecture découpée par feature (`auth`, `onboarding`, `profile`, `settings`, `feed`, `map`, `spot`, `spot_editor`). Le domaine est en Dart pur : il ne connaît ni Flutter, ni Firebase, ni la base locale.

```mermaid
flowchart TB
  subgraph app["Application Flutter"]
    subgraph presentation["Presentation"]
      widgets["Pages et widgets"]
      providers["Providers et notifiers Riverpod"]
    end
    subgraph domain["Domain (Dart pur)"]
      usecases["Use cases"]
      entities["Entités"]
      contracts["Interfaces des repositories"]
    end
    subgraph data["Data"]
      repos["Implémentations des repositories"]
      mappers["DTO et mappers"]
      remote["Sources distantes"]
      local["Sources locales"]
    end
  end
  drift[("Drift / SQLite")]
  subgraph firebase["Firebase"]
    auth["Authentication"]
    firestore[("Cloud Firestore")]
    storage[("Cloud Storage")]
    functions["Cloud Functions"]
  end
  geoapify["Geoapify (géocodage)"]
  tiles["OpenFreeMap (tuiles)"]

  widgets --> providers
  providers --> usecases
  providers --> contracts
  usecases --> contracts
  usecases --> entities
  repos -. implémente .-> contracts
  repos --> mappers
  repos --> remote
  repos --> local
  repos --> auth
  local --> drift
  remote --> firestore
  remote --> storage
  remote --> functions
  firestore -. déclenche .-> functions
  functions -- "clé en secret" --> geoapify
  widgets -- MapLibre --> tiles
```

```
lib/
├── core/        # transverse : thème, routeur, base locale, réseau, erreurs, widgets partagés
├── i18n/        # traductions FR / EN (slang)
└── features/<feature>/
    ├── domain/        # entités, interfaces des repositories, use cases
    ├── data/          # DTO, mappers, sources de données, repositories
    └── presentation/  # providers, pages, widgets
```

Une feature n'a que les couches dont elle a besoin (`feed` lit les spots par les repositories de `spot`, `onboarding` n'a que des écrans). Détails : [docs/architecture.md](docs/architecture.md).

## Modèle de données

### Entités principales

```mermaid
classDiagram
  class UserProfile {
    String id
    String displayName
    String bio
    String? username
    String? avatarUrl
    List~SpotCategory~ favoriteCategories
  }
  class Spot {
    String id
    String title
    String description
    SpotCategory category
    String address
    GeoPosition location
    List~SpotMedia~ media
    List~String~ tags
    String authorId
    DateTime createdAt
    double averageRating
    int ratingCount
    int favoriteCount
    RatingDistribution ratingDistribution
  }
  class SpotMedia {
    <<sealed>>
    String url
  }
  class SpotPhoto
  class SpotVideo {
    String thumbnailUrl
    Duration duration
  }
  class GeoPosition {
    double latitude
    double longitude
  }
  class SpotCategory {
    <<enumeration>>
    cafe
    viewpoint
    streetArt
    restaurant
    park
    other
  }
  class SpotReview {
    String authorId
    Rating rating
    String text
    List~ReviewHighlight~ highlights
    List~String~ photos
    int replyCount
    DateTime createdAt
    DateTime updatedAt
  }
  class ReviewReply {
    String id
    String authorId
    String text
    DateTime createdAt
  }
  class PendingSpot {
    String spotId
    String authorId
    SpotDraft draft
    DateTime queuedAt
    PendingSpotStatus status
  }
  class SpotDraft {
    String title
    String description
    SpotCategory? category
    String address
    GeoPosition? location
    List~DraftMedia~ media
    List~String~ tags
  }

  UserProfile "1" --> "*" Spot : publie
  UserProfile "*" --> "*" Spot : favoris
  UserProfile "1" --> "*" SpotReview : rédige
  Spot "1" *-- "*" SpotReview : reçoit
  SpotReview "1" *-- "*" ReviewReply : réponses
  Spot "1" *-- "1..10" SpotMedia
  Spot --> GeoPosition
  Spot --> SpotCategory
  SpotMedia <|-- SpotPhoto
  SpotMedia <|-- SpotVideo
  PendingSpot *-- SpotDraft
```

`PendingSpot` est un spot créé hors ligne, gardé sur l'appareil jusqu'à sa publication.

### Stockage

| Emplacement | Contenu |
|---|---|
| Firestore `users/{uid}` | profil public |
| Firestore `usernames/{username}` | réservation d'un nom d'utilisateur unique |
| Firestore `spots/{spotId}` | spot ; compteurs, moyenne et geohash écrits par les Cloud Functions |
| Firestore `spots/{spotId}/reviews/{uid}` | un avis au plus par personne |
| Firestore `spots/{spotId}/reviews/{uid}/replies/{replyId}` | réponses à un avis |
| Firestore `spots/{spotId}/favorites/{uid}` | favoris, lisibles par leur seul propriétaire |
| Storage | avatars, photos des spots, photos des avis |
| Drift (appareil) | `spots`, `spot_authors`, `favorites` et la file `pending_spots` |

Champs, limites et règles de sécurité : [docs/backend-firebase.md](docs/backend-firebase.md#modèle-de-données).

## Répartition des tâches

| Membre | Réalisations principales |
|---|---|
| **Enzo Moy** | Authentification (e-mail, Google) et parcours d'accueil, données et édition du profil, nom d'utilisateur unique, onglet Favoris, thème et composants de base, navigation, flavors dev / prod, liens https et partage, Crashlytics, écran de démarrage, build iOS |
| **Mathis Fremiot** | Fiche spot (données, galerie, vidéo, tablette), avis et réponses, carte 2D / 3D et recherche par geohash, règles Firestore des spots et des avis, Cloud Functions des compteurs et du geohash, données de démo, CI |
| **Yoran** (`Yoploo` sur GitHub) | Flux immersif, page de profil, création et édition de spot (annotation, géolocalisation, recherche d'adresse par Cloud Functions), refonte de la fiche et des avis, mode hors ligne (Drift, file d'attente, zones de carte), carrousel de la carte |

Chaque membre a écrit les tests et la documentation de ses parties.

## Installation

### Prérequis

- [fvm](https://fvm.app) : la version de Flutter est figée dans `.fvmrc` (3.47.9).
- **Android** : Android Studio avec le SDK Android, un émulateur ou un téléphone.
- **iOS** : un Mac Apple Silicon pour le simulateur, Xcode 26.2 ou plus, iOS 15 au minimum.

### Lancer l'app

1. Cloner le dépôt et installer les dépendances :

   ```bash
   git clone https://github.com/AL-MEY/SpotShare.git
   cd SpotShare
   fvm install
   fvm flutter pub get
   ```

2. Pour iOS seulement, installer l'outil appelé par le build Xcode :

   ```bash
   fvm dart pub global activate flutterfire_cli
   ```

3. Pour un iPhone physique seulement, copier `ios/Flutter/Signing.xcconfig.example` en `ios/Flutter/Signing.xcconfig` et y mettre son Team ID Apple (voir [docs/flavors.md](docs/flavors.md#lancer-sur-un-iphone-physique)).

4. Lancer le flavor de développement :

   ```bash
   fvm flutter run --flavor dev -t lib/main_dev.dart
   ```

La configuration Firebase est versionnée : aucun fichier à ajouter. Sur Android, la connexion Google et l'ouverture des liens https demandent que l'empreinte de la clé de signature de la machine soit déclarée (voir [docs/backend-firebase.md](docs/backend-firebase.md#authentification)) ; la connexion par e-mail n'en dépend pas.

Deux flavors : `dev` (`com.almey.spotshare.dev`, projet Firebase `spotshare-dev-b6185`) et `prod` (`com.almey.spotshare`, projet `spotshare-b7f94`). Chaque flavor a son point d'entrée `lib/main_<flavor>.dart`. Fonctionnement et problèmes connus : [docs/flavors.md](docs/flavors.md).

### Code généré

Après modification des traductions (`lib/i18n/*.i18n.yaml`) du thème (`lib/core/theme/`) ou des tables de la base locale (`lib/core/database/`), régénérer le code :

```bash
./scripts/generate_theme_and_i18n.sh
```

Les fichiers générés (`*.g.dart`, `*.tailor.dart`) sont versionnés : le projet build sans étape de génération.

## Build de release

**Android** :

```bash
fvm flutter build apk --release --flavor prod -t lib/main_prod.dart        # APK à installer
fvm flutter build appbundle --release --flavor prod -t lib/main_prod.dart  # bundle pour le Play Store
```

Les fichiers sont produits dans `build/app/outputs/`. La release est pour l'instant signée avec la clé de debug : elle s'installe sur un téléphone, mais une vraie clé de signature est nécessaire pour le Play Store.

**iOS** (compte Apple Developer payant et `Signing.xcconfig` rempli) :

```bash
./scripts/build_ipa_release_prod.sh
```

Le script nettoie le projet, produit l'IPA dans `build/ios/ipa/` et ouvre le dossier ; il reste à l'envoyer sur App Store Connect (TestFlight). Augmenter d'abord `version` dans `pubspec.yaml`.

## Tests et qualité

```bash
fvm flutter analyze
fvm flutter test
npm --prefix functions ci
npm --prefix functions run build
npm --prefix functions test
```

Les tests couvrent use cases, repositories, providers et widgets critiques (carte, fiche, formulaires). Les règles de sécurité ont leurs propres tests, sur les émulateurs Firebase ([docs/backend-firebase.md](docs/backend-firebase.md#tester-les-règles)). La CI GitHub Actions relance l'ensemble, plus le contrôle du format, à chaque Pull Request. Conventions : [docs/testing.md](docs/testing.md).

## Variables d'environnement et secrets

Aucune variable n'est nécessaire pour lancer l'app. Aucune clé d'API secrète n'est dans le code ni dans git : la carte n'en demande pas, et le géocodage passe par des Cloud Functions qui gardent la clé côté serveur. Les fichiers de configuration Firebase versionnés ne contiennent que des identifiants publics ; l'accès aux données est protégé par les règles de sécurité.

| Secret | Rôle | Où le créer |
|---|---|---|
| `GEOCODING_API_KEY` | Clé Geoapify (recherche d'adresse et position → adresse dans le formulaire de spot), lue uniquement par les Cloud Functions `searchAddress` et `reverseGeocode` | `firebase functions:secrets:set GEOCODING_API_KEY --project dev` (puis `prod`), voir [docs/backend-firebase.md](docs/backend-firebase.md#secrets-et-variables-denvironnement) |

| Réglage local | Rôle | Où |
|---|---|---|
| `DEVELOPMENT_TEAM` | Team ID Apple, pour signer l'app iOS | `ios/Flutter/Signing.xcconfig` (ignoré par git, modèle dans `Signing.xcconfig.example`) |
| `BYPASS_PERMISSION_LOCATION_ALWAYS` | Retire la demande de localisation permanente de `geolocator` | défini par `scripts/build_ipa_release_prod.sh` |

## Backend Firebase

Les règles Firestore et Storage et les index Firestore sont versionnés (`firestore.rules`, `storage.rules`, `firestore.indexes.json`). Après modification, les déployer (prérequis : `firebase login`) :

```bash
./scripts/deploy-rules.sh dev            # ou prod, ou all pour les deux
./scripts/deploy-rules.sh all --dry-run  # vérifie la compilation sans déployer
```

Les Cloud Functions (`functions/`, Node 22) demandent le plan Blaze et le secret décrit plus haut :

```bash
./scripts/deploy-functions.sh dev          # ou prod, ou all pour les deux
```

La page web des liens partagés, les fichiers `.well-known` (App Links / Universal Links) et le style lu pour télécharger une zone de carte (`map-style.json`) sont dans `hosting/` :

```bash
./scripts/deploy-hosting.sh dev            # ou prod, ou all pour les deux
```

Détails et modèle de données : [docs/backend-firebase.md](docs/backend-firebase.md).

## Données de démo

Un script remplit le projet **dev** (`spotshare-dev-b6185`) avec 24 profils, 11 spots à Paris (les 6 catégories, dont 3 avec vidéo ; 5 d'entre eux à la même adresse, pour la liste d'un même endroit sur la carte), des avis avec ou sans message, des réponses (un spot compte 23 avis, pour la pagination) et des favoris. `seed-user-1` est l'auteur de plusieurs spots (page de profil).

Prérequis : Node 22, `npm --prefix functions ci`, et des identifiants Google locaux : `gcloud auth application-default login` avec un compte ayant accès au projet dev.

```bash
npm --prefix functions run seed -- --project spotshare-dev-b6185
```

- Le script refuse tout autre id de projet (la prod ne peut pas être touchée).
- Les ids sont fixes (`seed-spot-1..11`, `seed-user-1..24`, `seed-reply-<spot>-<n>`) : relancer le script écrase les mêmes documents, sans doublon.
- À lancer après le déploiement des règles et des Functions (ordre détaillé dans la doc backend).
- Aucun identifiant n'est versionné : tout passe par les identifiants locaux de `gcloud`.

Détails : [docs/backend-firebase.md](docs/backend-firebase.md#données-de-démo).

## Choix techniques

| Choix | Pourquoi |
|---|---|
| Riverpod | Dépendances injectées et remplaçables en test, états asynchrones explicites (`AsyncValue`), reconstruction limitée au widget concerné (`select`, `family`) |
| Base locale d'abord (Drift) | L'écran lit SQLite, que Firestore met à jour : les données connues s'affichent tout de suite, avec ou sans réseau |
| File d'attente des spots | Firestore sait différer un document, pas un fichier : les photos d'un spot créé hors ligne sont gardées sur l'appareil, puis envoyées |
| Compteurs calculés par Cloud Functions | Le client ne peut pas les falsifier ; ils sont recomptés, donc un événement rejoué ne compte pas deux fois |
| Geohash | Firestore ne sait pas chercher par distance : la carte interroge des plages de geohash, puis filtre sur la distance réelle |
| MapLibre et OpenFreeMap | Bâtiments en relief, style tiré du thème de l'app, aucune clé d'API |
| Deux flavors | Données de test et de production séparées, apps installables côte à côte |
| Erreurs typées (`Failure`) | Aucune exception Firebase ne remonte à l'écran ; chaque type a son message traduit |

## Packages retenus

| Package | Rôle |
|---|---|
| `flutter_riverpod` | Gestion d'état (seule solution du projet) |
| `go_router` | Navigation déclarative |
| `google_sign_in` | Connexion Google native (sélecteur de compte Android / iOS) : `firebase_auth` seul ne sait pas ouvrir ce flux sur mobile, il ne fait qu'échanger le jeton obtenu |
| `firebase_core`, `firebase_auth`, `cloud_firestore`, `firebase_storage`, `cloud_functions` | Backend : authentification, données temps réel, photos, logique serveur et proxy des API tierces |
| `firebase_crashlytics` | Rapports de plantage et d'erreurs inattendues dans la console Firebase : SDK officiel, gratuit, sans autre service que le Firebase déjà en place |
| `image_picker` | Photo depuis l'appareil photo ou la galerie, redimensionnée à la source (avatar, photos de spots) : plugin officiel de l'équipe Flutter, sans dépendance de compression en plus |
| `cached_network_image` | Cache disque des images distantes (consultation hors-ligne) |
| `flutter_cache_manager` | Réglage du cache d'images (taille, durée) et téléchargement à l'avance pour le mode hors-ligne : c'est le cache qu'utilise déjà `cached_network_image`, donc aucun code en plus dans l'app |
| `video_player` | Lecture des vidéos de spots en plein écran : package officiel de l'équipe Flutter, aucun lecteur natif à écrire |
| `maplibre` | Carte de l'accueil : seul moteur qui incline la carte et extrude les bâtiments (`flutter_map` ne le fait pas), avec un style entièrement personnalisable depuis le thème. Rendu dans une `Texture` Flutter, donc les marqueurs et le panneau sont de simples widgets posés dessus. Aucune clé d'API : les tuiles viennent d'OpenFreeMap (données OpenStreetMap) |
| `url_launcher` | Ouvrir l'itinéraire ou le lieu d'un spot dans l'application de cartes (Google Maps, Apple Plans) par un lien https : plugin officiel de l'équipe Flutter, déjà présent indirectement (via `maplibre`), aucune clé d'API. Sur Android 11+, la requête d'intent `VIEW https` est déclarée dans `AndroidManifest.xml` |
| `share_plus` | Bouton Partager de la fiche spot et du profil : ouvre la feuille de partage native iOS / Android. Plugin standard de Flutter Community ; le refaire demanderait du code natif sur les deux plateformes |
| `geolocator` | Position de l'utilisateur et demande de permission, pour centrer la carte et chercher les spots proches |
| `connectivity_plus` | Détection du réseau pour le mode hors-ligne et la synchronisation différée |
| `shared_preferences` | Persistance locale des réglages (thème et langue choisis, page Réglages) |
| `drift`, `drift_flutter` | Base locale SQLite du mode hors-ligne : tables et requêtes typées, vérifiées à la compilation, et requêtes observables qui se branchent directement sur les `StreamProvider`. `drift_flutter` ouvre la base sur Android et iOS |
| `path_provider` | Dossier « documents » de l'app, pour garder une copie des photos des spots créés hors ligne jusqu'à leur publication : le cache où `image_picker` range les photos peut être vidé par le système. Plugin officiel de l'équipe Flutter, déjà présent indirectement (via `cached_network_image`) |
| `slang`, `slang_flutter`, `intl`, `flutter_localizations` | Traductions FR/EN typées, générées depuis des fichiers YAML |
| `theme_tailor_annotation` | Tokens de thème typés (espacements, rayons, couleurs hors Material) via `ThemeExtension` |
| dev : `build_runner`, `theme_tailor`, `drift_dev` | Génération de code du thème et de la base locale (les traductions sont générées par la CLI de `slang`) |
| dev : `mocktail` | Mocks de test sans génération de code |
| dev : `fake_cloud_firestore` | Firestore en mémoire pour tester DTO, sources de données et repositories sans vrai Firebase |

Cloud Functions (`functions/package.json`) :

| Package | Rôle |
|---|---|
| `firebase-functions` | Déclencheurs Firestore 2nde génération (compteurs, geohash, nettoyage d'un spot supprimé) et Functions appelables (géocodage, avec la clé en secret) |
| `firebase-admin` | Accès serveur à Firestore depuis les Functions, hors règles de sécurité |
| `geofire-common` | Calcul du geohash d'un spot (précision 9), base des requêtes de proximité de la carte |
| dev : `typescript` | Compilation du code des Functions (`npm run build`) |
| dev : `tsx` | Exécution directe des scripts TypeScript (`npm run seed`, `npm run set-admin`) |
| dev : `@firebase/rules-unit-testing`, `firebase` | Tests des règles Firestore et Storage contre les émulateurs (`npm run test:rules`) |

Choix écartés : `riverpod_generator` (incompatible avec `theme_tailor` 3.x, providers écrits à la main) ; Isar (maintenance incertaine) et Hive (clé-valeur, sans requêtes ni relations) comme base locale ; un simple fichier JSON, relu et réécrit en entier à chaque changement.

## Documentation détaillée

| Sujet | Document |
|---|---|
| Architecture, navigation, hors ligne | [docs/architecture.md](docs/architecture.md) |
| Gestion d'état | [docs/state-management.md](docs/state-management.md) |
| Interface et composants | [docs/ui-guidelines.md](docs/ui-guidelines.md) |
| Thème | [docs/theme.md](docs/theme.md) |
| Backend Firebase | [docs/backend-firebase.md](docs/backend-firebase.md) |
| Flavors | [docs/flavors.md](docs/flavors.md) |
| Tests | [docs/testing.md](docs/testing.md) |
| Workflow Git | [docs/git-workflow.md](docs/git-workflow.md) |
| Sujet du projet | [docs/SpotShare.md](docs/SpotShare.md) |
