# SpotShare

Bonne année !!!

Application sociale Flutter (Android + iOS) de partage de spots : cafés, points de vue, street art…

## Installation

Prérequis : [fvm](https://fvm.app) (la version de Flutter est figée dans `.fvmrc`, 3.47.9).

```bash
fvm install
fvm flutter pub get
fvm dart pub global activate flutterfire_cli   # requis par le build iOS
fvm flutter run --flavor dev -t lib/main_dev.dart
```

Deux flavors : `dev` (`com.almey.spotshare.dev`, projet Firebase `spotshare-dev-b6185`) et `prod` (`com.almey.spotshare`, projet `spotshare-b7f94`). Chaque flavor a son point d'entrée `lib/main_<flavor>.dart`. Fonctionnement et problèmes connus : [docs/flavors.md](docs/flavors.md).

Après modification des traductions (`lib/i18n/*.i18n.yaml`) du thème (`lib/core/theme/`) ou des tables de la base locale (`lib/core/database/`), régénérer le code :

```bash
./scripts/generate_theme_and_i18n.sh
```

Les fichiers générés (`*.g.dart`, `*.tailor.dart`) sont versionnés : le projet build sans étape de génération.

## Règles Firebase

Les règles Firestore et Storage et les index Firestore sont versionnés (`firestore.rules`, `storage.rules`, `firestore.indexes.json`). Après modification, les déployer (prérequis : `firebase login`) :

```bash
./scripts/deploy-rules.sh dev            # ou prod, ou all pour les deux
./scripts/deploy-rules.sh all --dry-run  # vérifie la compilation sans déployer
```

La page web des liens partagés, les fichiers `.well-known` (App Links / Universal Links) et le style lu pour télécharger une zone de carte (`map-style.json`) sont dans `hosting/` :

```bash
./scripts/deploy-hosting.sh dev            # ou prod, ou all pour les deux
```

Détails et modèle de données : [docs/backend-firebase.md](docs/backend-firebase.md).

## Secrets

Aucune clé d'API n'est dans le code ni dans git. Le seul secret du projet est côté serveur :

| Secret | Rôle | Où le créer |
|---|---|---|
| `GEOCODING_API_KEY` | Clé Geoapify (recherche d'adresse et position → adresse dans le formulaire de spot), lue uniquement par les Cloud Functions `searchAddress` et `reverseGeocode` | `firebase functions:secrets:set GEOCODING_API_KEY --project dev` (puis `prod`), voir [docs/backend-firebase.md](docs/backend-firebase.md#secrets-et-variables-denvironnement) |

## Données de démo

Un script remplit le projet **dev** (`spotshare-dev-b6185`) avec 24 profils, 11 spots à Paris (les 6 catégories, dont 3 avec vidéo ; 5 d'entre eux à la même adresse, pour la liste d'un même endroit sur la carte), des avis avec ou sans message, des réponses (un spot compte 23 avis, pour la pagination) et des favoris. `seed-user-1` est l'auteur de plusieurs spots (page de profil).

Prérequis : Node 22, `npm --prefix functions ci`, et des identifiants Google locaux : `gcloud auth application-default login` avec un compte ayant accès au projet dev.

```bash
npm --prefix functions run seed -- --project spotshare-dev-b6185
```

- Le script refuse tout autre id de projet (la prod ne peut pas être touchée).
- Les ids sont fixes (`seed-spot-1..6`, `seed-user-1..24`, `seed-reply-<spot>-<n>`) : relancer le script écrase les mêmes documents, sans doublon.
- À lancer après le déploiement des règles et des Functions (ordre détaillé dans la doc backend).
- Aucun identifiant n'est versionné : tout passe par les identifiants locaux de `gcloud`.

Détails : [docs/backend-firebase.md](docs/backend-firebase.md#données-de-démo).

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
| `geofire-common` | Calcul du geohash d'un spot (précision 9), base des futures requêtes de proximité de la carte |
| dev : `typescript` | Compilation du code des Functions (`npm run build`) |
| dev : `tsx` | Exécution directe des scripts TypeScript (`npm run seed`, `npm run set-admin`) |
| dev : `@firebase/rules-unit-testing`, `firebase` | Tests des règles Firestore et Storage contre les émulateurs (`npm run test:rules`) |

Choix écartés : `riverpod_generator` (incompatible avec `theme_tailor` 3.x, providers écrits à la main) ; Isar (maintenance incertaine) et Hive (clé-valeur, sans requêtes ni relations) comme base locale ; un simple fichier JSON, relu et réécrit en entier à chaque changement.
