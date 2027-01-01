# Architecture

Clean Architecture découpée par feature. Exigence de la grille : séparation stricte Presentation / Domain / Data avec Repository Pattern.

## Arborescence

```
lib/
├── main.dart                  # bootstrap : Firebase.initializeApp, Crashlytics, ProviderScope, runApp
├── app.dart                   # MaterialApp.router, thèmes, localisation
├── core/                      # transverse, sans logique métier de feature
│   ├── collection/            # listEquals pour l'égalité des entités (Dart pur)
│   ├── images/                # cache d'images de l'app (500 images, 90 jours) et imageDownloaderProvider
│   ├── database/              # AppDatabase (Drift / SQLite), ses tables, LocalFirstStream (lire Drift, mettre à jour depuis Firestore)
│   ├── error/                 # Failure, exceptions typées
│   ├── feedback/              # AppHaptics : intensité des retours haptiques (tap, selection, success, error)
│   ├── format/                # formats selon la langue (nombre à une décimale, distance « 350 m » / « 1,2 km » / « 2 km »)
│   ├── geo/                   # geohash, distance à vol d'oiseau, liens Google Maps / Apple Plans (external_map_urls.dart, Dart pur)
│   ├── layout/                # WindowSize (breakpoints compact / medium / expanded)
│   ├── network/               # connectivityProvider, isOnlineProvider, isOnlineNowProvider
│   ├── providers/             # notifiers génériques (SubmitController), imagePickerProvider,
│   │                          # videoControllerFactoryProvider (lecteur vidéo), externalUrlLauncherProvider (lien externe),
│   │                          # firebaseProjectIdProvider et shareTextProvider (partage, surchargés en test),
│   │                          # firebaseFunctionsProvider et firebaseStorageProvider (instances Firebase réglées à un seul endroit),
│   │                          # appDatabaseProvider (connexion unique à la base locale)
│   ├── router/                # go_router + routes, appLink (lien https partageable, Dart pur), tag Hero et taille de vignette partagés (spot_media_transition.dart)
│   ├── theme/                 # ThemeData clair/sombre + AppTheme (theme_tailor)
│   └── widgets/               # widgets génériques réutilisables (AppButton, AppIconButton, AppTopBar, AppMenuButton, ShareLinkButton, AppChip, AppSegmentedControl, AppCard, AppMessage, NoticePill, OfflineBanner, AppDialog, showConfirmDialog, FavoriteHeart, AppTextField, AppNavigationBar, ErrorBottomSheet, AuthorAvatar,
│                              # openExternalUrl : ouvre un lien externe, SnackBar en cas d'échec…)
│                              # et spot_category_ui.dart : icône et libellé d'une catégorie (carte, fiche, formulaire)
├── i18n/                      # fr.i18n.yaml, en.i18n.yaml + strings*.g.dart (slang)
└── features/
    └── <feature>/             # auth, profile, settings, feed, spot, spot_editor, map…
        ├── domain/
        │   ├── entities/      # objets métier immuables, Dart pur
        │   ├── repositories/  # interfaces abstraites (contrats)
        │   └── usecases/      # une action métier = une classe
        ├── data/
        │   ├── models/        # DTO (fromJson/toJson, fromFirestore)
        │   ├── mappers/       # DTO <-> entité
        │   ├── datasources/   # remote (Firestore, Functions) et local (DB/cache)
        │   └── repositories/  # implémentations des interfaces du domaine
        └── presentation/
            ├── providers/     # providers / notifiers Riverpod de la feature
            ├── pages/         # écrans routés
            └── widgets/       # widgets propres à la feature
```

Les tests reproduisent la même arborescence sous `test/`.

## Règle de dépendance

```
presentation  ──►  domain  ◄──  data
```

- `domain` : Dart pur. Aucun import de `package:flutter`, `cloud_firestore`, `firebase_*`, ni de `data/`.
- `data` implémente les interfaces de `domain/repositories` et ne connaît pas `presentation`.
- `presentation` ne parle qu'aux use cases (ou aux repositories via leur interface), jamais directement à une datasource ni à Firestore.
- Une feature n'importe pas les couches `data/` ou `presentation/` d'une autre feature. Partager via `core/` ou via le `domain` exposé. Seule exception : le fichier `presentation/providers/<feature>_providers.dart` est l'API d'injection publique d'une feature, une autre feature peut y lire un provider d'infrastructure (ex. `profile` lit `currentUserIdProvider` de `auth`), jamais un widget ni un notifier d'écran.

## Domain

- Entités immuables (`final` + `const` constructor, `copyWith`, égalité par valeur). `freezed` est acceptable si l'équipe l'adopte.
- Value objects pour les types porteurs de règles (ex. `Rating` entre 1 et 5, `GeoPoint`).
- Use case : une classe, une méthode `call(...)`, nommée par l'action (`CreateSpot`, `ToggleFavorite`, `GetNearbySpots`).
- Les erreurs remontent sous forme typée (sealed class `Failure`), jamais des exceptions Firebase brutes. Voir « Erreurs » ci-dessous.

## Data

- DTO séparés des entités : ce sont eux qui connaissent le format Firestore / JSON. Pour une table Drift, la classe de ligne générée (`PendingSpotRow`) joue ce rôle : pas de DTO en plus.
- Le mapper est le seul endroit qui convertit DTO ↔ entité.
- Le repository orchestre remote + local et convertit les exceptions techniques en `Failure`.

## Erreurs

Tout est dans `core/error/` :

- `failure.dart` : sealed class `Failure implements Exception`, Dart pur (importable depuis le domaine). Sous-types : `NetworkFailure`, `UnauthenticatedFailure`, `PermissionFailure`, `NotFoundFailure`, `UnknownFailure`, pour l'auth `InvalidCredentialsFailure`, `EmailAlreadyUsedFailure`, `WeakPasswordFailure`, pour le profil `UsernameTakenFailure`, et pour la position `LocationDeniedFailure` (permission refusée), `LocationUnavailableFailure` (localisation coupée ou position introuvable). La classe étant `sealed`, tout sous-type se déclare dans ce fichier. `asFailure(error)` convertit l'erreur d'un `AsyncValue` en `Failure` (`UnknownFailure` si elle n'en est pas une) avant d'afficher son message.
- `firebase_failure.dart` : `failureFrom(error)` convertit une exception technique en `Failure`. Les repositories l'appellent dans leur `catch` : `catch (e) { throw failureFrom(e); }`. Les codes propres à une feature (ex. `wrong-password`) se traitent dans son repository avant de retomber sur `failureFrom`. Une erreur non reconnue est aussi transmise à `onUnknownFailure`, que `main.dart` branche sur Crashlytics (voir [backend-firebase.md](backend-firebase.md#crashlytics)) ; les erreurs attendues (réseau, droits…) ne sont pas envoyées. Un envoi abandonné faute de réseau (`retry-limit-exceeded` de Storage, `TimeoutException`) est une `NetworkFailure`, pas un refus.
- `failure_message.dart` : `failure.title(t)` et `failure.message(t)` renvoient les textes localisés (`errors.<type>.title` / `.message` dans les `.i18n.yaml`). Les `switch` sont exhaustifs : un nouveau sous-type ne compile pas sans ses textes.
- `core/widgets/error_bottom_sheet.dart` : `showErrorBottomSheet(context, failure, onRetry: …)` affiche l'erreur à l'utilisateur (icône, titre et message selon le type de `Failure`, bouton « Réessayer » si `onRetry` est fourni). À déclencher depuis un `ref.listen`, pas depuis `build`.

Les `Failure` sont **levées** (`throw`), pas renvoyées dans un `Either`/`Result` : Riverpod les capture dans `AsyncValue.error`, sans package supplémentaire.

## Réseau

- `core/network/connectivity_provider.dart` : `connectivityProvider` expose `Connectivity` (surchargeable en test) et `isOnlineProvider` (`StreamProvider<bool>`) émet l'état initial puis chaque changement. En ligne = au moins un résultat différent de `ConnectivityResult.none`. `isOnWifiProvider` dit de la même façon si l'appareil est en Wi-Fi ou en Ethernet (téléchargements à l'avance). Les widgets lisent `isOnlineNowProvider` (`bool`) : en ligne tant que l'état n'est pas encore connu. **Limite** : « en ligne » veut dire « connecté à un réseau », pas « internet répond » (Wi-Fi sans internet). Une écriture ne doit donc pas se fier à ce seul état : elle a un délai et traite `NetworkFailure`.
- `core/network/offline_writer.dart` : `OfflineWriter` (`offlineWriterProvider`) envoie une écriture Firestore sans bloquer l'écran quand le réseau manque (voir « Écritures hors ligne »).
- `core/providers/firebase_storage_provider.dart` : `firebaseStorageProvider`, l'instance de Storage utilisée partout. Sans réseau, elle réessaie 20 s (`storageRetryTime`) au lieu de 10 minutes ; un envoi lent mais qui avance n'est pas coupé.

## Navigation

`core/router/app_router.dart` expose le `GoRouter` unique via `routerProvider`, consommé par `MaterialApp.router` dans `app.dart`.

- **Démarrage** : `AppSplash` (`map/presentation/widgets/`), posé par `app.dart` via `MaterialApp.builder`, recouvre l'app pendant que l'écran suivant se construit et charge ses données dessous. Il joue son animation une fois, puis se ferme dès que `startupReadyProvider` est vrai (profil et spots proches ; une erreur compte comme une réponse), au plus tard après 4 s (`maxDuration`). Avant lui, l'écran natif a le même fond que lui : `LaunchBackground` (iOS, `Assets.xcassets`) et `launch_background` (Android, `values/colors.xml` et `values-night/`), à changer en même temps que `mapLand`. En test, `pumpApp` ne l'affiche pas, sauf `showSplash: true`.
- Chemins déclarés dans `AppRoutes` ; naviguer avec `context.go(AppRoutes.xxx)`, jamais avec une chaîne en dur.
- Ajouter un écran = une constante dans `AppRoutes` + un `GoRoute` dans `routerProvider`, avec `pageBuilder: (context, state) => _standardPage(state, …)` pour une page où l'on revient en arrière (animation du système, retour en glissant depuis la gauche sur iOS). `builder:` ouvre la page sans animation ni geste : go_router 18 ne reconnaît que le `MaterialApp` du package `material_ui`. Il reste pour les pages sans retour (carte, bienvenue, chargement, onboarding) et pour l'annotation d'une photo, où glisser le doigt dessine.
- Fiche spot : `AppRoutes.spotDetail(spotId)` (`/spots/:spotId`, `SpotDetailPage`), enfant de `home` et réservée aux connectés comme toute route hors `AppRoutes.public`. Page transparente sur la carte (`_overlayPage` : `CustomTransitionPage(opaque: false)`, fondu et léger glissement, effacée en fondu quand une autre route la recouvre). Le spot de la liste est passé en `extra` (`context.push(..., extra: spot)`) et reçu en `initialSpot` : affiché pendant le chargement, il donne sa cible à la transition `Hero`. Le routeur passe aussi `onSpotShown` / `onClosed`, qui appellent `spotFocusProvider.focus(spot)` / `release()` de `map` : la fiche ne connaît pas la carte. Routes enfants : `AppRoutes.spotMedia(spotId, index, fromReviews:)` (`media?index=N`, visionneuse plein écran en fondu, `&from=reviews` quand elle est ouverte depuis la liste des avis), `AppRoutes.spotPost(spotId, fromDetail:)` (`post`, `?from=spots` quand il est ouvert depuis la fiche, `FeedSpotPostPage` de `feed` : le spot seul en plein écran comme dans le feed, en fondu avec `Hero` depuis la photo de l'aperçu), `AppRoutes.spotReviews(spotId)` (`reviews`, `SpotReviewsPage`, qui monte du bas comme une feuille par-dessus la page courante assombrie : `_bottomSheetPage`, transparente, `barrierColor` scrim) et `AppRoutes.spotReviewCompose(spotId)` (`review`, `ReviewComposerPage`, transparente). `spotMediaHeroTag` (`core/router/spot_media_transition.dart`) fournit le tag `Hero` partagé entre la liste de la carte, la fiche et la visionneuse.
- Route inconnue : `NotFoundPage` (`core/router/not_found_page.dart`). Spot supprimé ou mauvais id : la fiche affiche « Introuvable » (`SpotLoadError`, sans « Réessayer »). Profil inexistant : `ProfileContent` affiche un `AppMessage` « Introuvable ».
- Garde dans le `redirect` du `GoRouter` (`AppRedirect`, `core/router/app_redirect.dart`, testée sans widget), réévaluée à chaque changement de `authStateProvider` ou de la page imposée par le profil (`_profileGate` : à créer, en chargement, prêt). Modifier son nom ou sa bio ne relance donc pas le redirect (une page ouverte par `push` serait sinon reposée par-dessus le retour) :
  - visiteur : seulement les routes de `AppRoutes.public` (sinon retour à `welcome`). Une route accessible sans compte s'ajoute à `AppRoutes.public` ;
  - connecté, profil en chargement ou en erreur : `profileLoading` (`ProfileLoadingPage`, avec « Réessayer » en cas d'erreur) ;
  - connecté sans profil : `onboardingProfile` (`ProfileSetupPage`, étape 1 de l'onboarding) ;
  - connecté avec profil : de `onboardingProfile` vers `onboardingTastes` (le routeur enchaîne lui-même dès que le profil est créé), et vers `home` depuis une route publique ou d'attente du profil. `onboardingTastes` et `onboardingLocation` restent accessibles : ce sont les étapes qui suivent la création du profil.
  - lien ouvert avant d'être prêt (visiteur, ou profil en chargement au démarrage à froid) : la page demandée (avec sa query) est retenue en mémoire, puis ouverte à la place de `home` une fois connecté et l'onboarding fini (`LocationPermissionPage` va vers `home`, le redirect y substitue le lien). Seule une page nouvellement demandée est retenue, pas celle déjà affichée : se déconnecter depuis les réglages n'y ramène pas à la reconnexion. Perdue si l'app est tuée entre-temps.
- Partage : `ShareLinkButton` (`core/widgets`) partage `appLink(projectId, path)`, soit `https://<projectId>.web.app` + une route de `AppRoutes` : le projet Firebase du flavor lancé donne le domaine des App Links, sans config par flavor côté Dart. Le texte vient de `t.share` (FR/EN), la feuille native de `share_plus` via `shareTextProvider`. Posé dans `SpotDetailTopBar` (une fois le spot chargé) et en haut à droite de `ProfilePage` (`ProfileShareButton`, avec le nom s'il est chargé).
- `home` (`/`) affiche `MapPage`, la carte des spots autour de soi (voir « Carte »).
- Feed : `AppRoutes.feed` (`/feed`, `FeedPage`), enfant de `home`, en fondu. Le routeur lui passe la barre de navigation (`MapNavigationBar(selectedIndex: feedIndex)`) et le sélecteur de lieu (`locationPickerBuilderProvider`) : `feed` n'importe aucun widget d'une autre feature. La fiche est transparente : elle doit toujours être posée sur la carte, jamais sur une autre page. Le feed (`FeedSpotCard`) va donc d'abord sur `home`, y empile la fiche, puis revient sur `feed` à la fermeture, sur la même carte (`feedActiveIndexProvider`).
- Favoris : `AppRoutes.favorites` (`/favorites`, `FavoritesPage`), enfant de `home`, en fondu, avec la barre de navigation comme le profil.
- Profil : `AppRoutes.profile` (`/profile`, `ProfilePage` de l'utilisateur connecté), enfant de `home`, en fondu, avec la barre de navigation passée par le routeur comme pour le feed (`MapNavigationBar(selectedIndex: profileIndex)`). Routes enfants : `AppRoutes.profileEdit` (`edit`, `ProfileEditPage`) et `AppRoutes.profileSettings` (`settings`, `SettingsPage` de la feature `settings`). Le profil d'un autre : `AppRoutes.userProfile(userId)` (`/users/:userId`, page transparente `_overlayPage`, bouton fermer, sans barre), ouvert par `context.push` depuis le nom d'un auteur (`AuthorProfileLink` de `spot`).
- Formulaire de spot : `AppRoutes.spotCreate`, `AppRoutes.spotEdit(spotId)` et `AppRoutes.spotAnnotate(spotId, index)` (voir « Création, édition et suppression de spot »). Ces routes sont déclarées avant `/spots/:spotId`. Le formulaire monte depuis le bas de l'écran comme une feuille (`_sheetPage` du routeur), puis redescend à la fermeture.

## Authentification

Feature `auth`, branchée sur Firebase Authentication (fournisseurs et configuration : [backend-firebase.md](backend-firebase.md#authentification)).

- `AuthRepository` (domaine) : `currentUser`, `watchUser()`, `isAdmin()` (rôle lu dans le jeton de connexion, voir [backend-firebase.md](backend-firebase.md#rôle-administrateur)), `isEmailRegistered`, `signIn`, `signInWithGoogle`, `signUp`, `signOut`, `sendPasswordResetEmail`. Entité `AppUser` (`id`, `email`). `PasswordPolicy` (entité, Dart pur) : règles d'un nouveau mot de passe (8 caractères, un chiffre ; caractère spécial facultatif) et `score` de la jauge.
- Use cases e-mail : `IsEmailRegistered` (après la saisie de l'e-mail, choisit l'écran connexion ou création ; appelle la Cloud Function `isEmailRegistered`, voir [backend-firebase.md](backend-firebase.md#authentification)), `SignInWithEmail`, `SignUpWithEmail` (refuse un mot de passe qui ne respecte pas `PasswordPolicy` avec `WeakPasswordFailure`, sans appeler Firebase).
- `FirebaseAuthRepository` (data) appelle `FirebaseAuth` (et la callable `isEmailRegistered` via `firebaseFunctionsProvider`, dans `core/providers/`) directement, sans datasource intermédiaire : il n'y a ni cache local ni seconde source à orchestrer. Il convertit les codes d'erreur d'auth en `Failure` avant de retomber sur `failureFrom`.
- `presentation/providers/auth_providers.dart` : `authRepositoryProvider`, `authStateProvider` (`StreamProvider<AppUser?>`), `isAdminProvider` (`FutureProvider<bool>`, relu à chaque changement d'utilisateur), `currentUserIdProvider` (ne notifie que si l'utilisateur change : base des providers qui dépendent de l'utilisateur connecté), un `SubmitController` par écran (`emailControllerProvider`, `passwordControllerProvider`, `passwordResetControllerProvider`, pour que l'erreur d'une page ne soit pas affichée par celle qu'elle recouvre) et un provider par use case (`isEmailRegisteredProvider`, `signInWithEmailProvider`, `signUpWithEmailProvider`, `signOutProvider`, `sendPasswordResetEmailProvider`, `signInWithGoogleProvider`).
- La session est persistée par le SDK Firebase : au démarrage, `currentUser` est disponible de façon synchrone, d'où l'absence d'écran de chargement.
- `core/providers/submit_controller.dart` : `SubmitController`, `AsyncNotifier` qui porte l'état initial / loading / data / error d'un formulaire. `submit(action)` exécute le use case passé par la page. Chaque écran déclare son propre provider `AsyncNotifierProvider.autoDispose<SubmitController, void>`.
- Parcours visiteur : `WelcomePage` (illustration de carte `assets/images/welcome_map_{light,dark}.png`, « Commencer ») → `EmailPage` (`/auth` : e-mail, ou « Continuer avec Google », qui connecte aussi un compte existant ; « Continuer » demande si l'e-mail a un compte) → `PasswordPage`, e-mail reçu en `extra` (sans `extra`, retour à `/auth`) : connexion sur `/auth/password` (« Te revoilà », lien « Mot de passe oublié ») ou création sur `/auth/sign-up` (`isNewAccount: true` : jauge et règles du mot de passe) → `ForgotPasswordPage` (`/auth/password/forgot`, e-mail pré-rempli, snackbar de confirmation puis retour). Routes enfants : le retour et « Modifier » font `context.pop()`. Toutes ces routes sont dans `AppRoutes.public`. Après connexion, la garde du routeur envoie vers l'onboarding (nouveau compte) ou la carte.
- `presentation/widgets/` : `EmailField`, `PasswordField` (présence seulement : un ancien compte peut avoir un mot de passe plus court ; `PasswordPolicy` s'applique dans `SignUpWithEmail` ; `isNew` demande au trousseau de proposer un mot de passe), `PasswordRequirements` (jauge + règles, recalculées à chaque frappe par un `ValueListenableBuilder` sur le contrôleur), `EmailSummaryTile`, `OrDivider`, `WelcomeIllustration`, `WelcomeSpotCard`, `WelcomeSheet`.

## Onboarding

Trois étapes après la création du compte, avec `OnboardingStepper` (`core/widgets/`) en tête : Profil → Goûts → Position.

1. `ProfileSetupPage` (feature `profile`, `/onboarding/profile`) : avatar, prénom ou pseudo, nom d'utilisateur. Le retour déconnecte (pas de profil = pas encore de compte utilisable). Une fois le profil créé, le routeur passe de lui-même à l'étape 2.
2. `TastesPage` (feature `profile`, `/onboarding/tastes`) : au moins `UserProfile.minFavoriteCategories` (2) catégories, enregistrées dans `favoriteCategories` ; « Passer » n'enregistre rien. Les goûts n'ont pas encore d'effet sur la carte.
3. `LocationPermissionPage` (feature `onboarding`, `/onboarding/location`) : « Activer la localisation » appelle `getCurrentPositionProvider` (lu dans `map_providers.dart`) pour déclencher la demande du système, puis ouvre la carte, que l'accès soit accordé ou non ; « Plus tard » / « Passer » ouvrent la carte directement.

Une app fermée entre deux étapes rouvre sur la carte : Goûts et Position sont facultatives.
- Ajouter un fournisseur (Apple) = une méthode sur `AuthRepository` + un use case, comme pour Google. `authStateProvider` et la garde du routeur ne changent pas.

## Profil utilisateur

Feature `profile`, première feature à suivre l'arborescence complète : c'est le modèle à reproduire pour les spots.

```
domain/  entities/user_profile.dart            UserProfile (id, displayName, bio, username, avatarUrl,
                                               favoriteCategories) + limites et motif du nom d'utilisateur
         entities/profile_stats.dart           ProfileStats : spots publiés, favoris et avis reçus
         repositories/profile_repository.dart  watchProfile(uid), isUsernameAvailable(name),
                                               createProfile(profile, avatarPath:), saveProfile(…)
         usecases/create_profile.dart          nettoie les champs (nom d'utilisateur en minuscules) puis crée
         usecases/check_username.dart          invalid / available / taken (nom mal formé : pas de requête)
         usecases/save_profile.dart            nettoie les champs puis met à jour (goûts, modification)
         usecases/compute_profile_stats.dart   additionne favoriteCount et ratingCount des spots
data/    models/user_profile_dto.dart          format du document Firestore (fromFirestore / toFirestore)
         mappers/user_profile_mapper.dart      DTO <-> entité
         datasources/profile_remote_data_source.dart  seul fichier qui parle à Firestore et Storage ;
                                               createProfile réserve usernames/{nom} et écrit
                                               users/{uid} dans une même transaction
         repositories/firebase_profile_repository.dart orchestre upload + écriture, convertit en Failure
presentation/
         providers/profile_providers.dart      profileRepositoryProvider, currentProfileProvider,
                                               createProfileProvider, usernameAvailabilityProvider
                                               (pause de 400 ms dans la frappe), selectedTastesProvider,
                                               saveProfileProvider, pickedAvatarProvider,
                                               userProfileProvider(uid), authorSpotsProvider(uid),
                                               favoriteSpotIdsProvider, favoriteSpotProvider(id),
                                               profileStatsProvider(uid)…
         pages/profile_setup_page.dart         étape 1 de l'onboarding : avatar, nom, @nom d'utilisateur
         pages/tastes_page.dart                étape 2 : catégories préférées
         pages/profile_edit_page.dart          « Modifier le profil » (photo, nom, bio, pré-remplis)
         pages/profile_page.dart               mon profil (onglet) ou celui d'un autre (retour)
         pages/favorites_page.dart             onglet Favoris : les spots que j'ai aimés
         pages/profile_loading_page.dart       attente / erreur du chargement du profil
         widgets/                              un widget par fichier : profile_form (photo, nom, bio,
                                               utilisé par la modification), avatar_picker,
                                               display_name_field, username_field,
                                               username_availability, tastes_grid, taste_tile,
                                               bio_field, profile_load_error, profile_content,
                                               profile_header, profile_stats_row, profile_stat,
                                               author_spots_grid, favorite_spots_grid,
                                               favorite_spot_tile, profile_spot_grid,
                                               profile_spot_tile, profile_message
                                               (le choix appareil photo / galerie est dans core :
                                               showImageSourceSheet et imagePickerProvider)
```

- Le profil (`users/{uid}`) est distinct du compte (`AppUser`, Firebase Auth) : l'auth sait *qui* est connecté, le profil est ce que la communauté voit. L'e-mail n'est jamais copié dans le profil.
- `currentProfileProvider` (`StreamProvider<UserProfile?>`) suit le document de l'utilisateur connecté en temps réel. `null` = profil pas encore créé, ce qui déclenche l'étape `ProfileSetupPage` (premier login e-mail **ou** Google).
- Nom d'utilisateur : unique, `UserProfile.usernamePattern` (3 à 20 minuscules, chiffres, `.` ou `_`), choisi à la création et jamais modifié. L'unicité repose sur la collection `usernames` (voir [backend-firebase.md](backend-firebase.md#modèle-de-données)) : la disponibilité affichée pendant la saisie n'est qu'une indication, la transaction de `createProfile` tranche (`UsernameTakenFailure`). Les profils créés avant son ajout n'en ont pas (`username` nullable).
- Avatar : l'image choisie (`image_picker`, redimensionnée à 512 px) reste un chemin local dans `pickedAvatarProvider` jusqu'à la soumission. `saveProfile` la téléverse puis écrit son URL dans le document. Chaque envoi a un nom unique, donc une nouvelle URL : `CachedNetworkImage` n'affiche jamais un avatar périmé.
- Le domaine ne voit qu'un `String` de chemin local, jamais `File`, `XFile` ni `Reference` Storage.
- **Page de profil** (`ProfilePage(userId, navigationBar:)`) : un seul défilement (`CustomScrollView`) avec la photo, le nom et la bio (`ProfileHeader`), trois chiffres (`ProfileStatsRow` : spots publiés, favoris reçus, avis reçus, calculés par `ComputeProfileStats` à partir des compteurs déjà tenus par les Functions, sans requête de plus) puis une grille de vignettes sur 3 colonnes (`ProfileSpotTile` : première photo ou aperçu de la vidéo, titre en bas ; toucher ouvre le spot en plein écran par `context.push(AppRoutes.spotPost(id))`, le retour ramène à la grille). Sur **mon** profil : « Modifier le profil » et un bouton Réglages. Mes favoris, privés, ont leur propre onglet (`FavoritesPage`), avec la même grille (`FavoriteSpotsGrid`).
- Les spots et favoris viennent de `spot` par ses repositories (`spotRepositoryProvider.watchSpotsByAuthor`, `favoriteRepositoryProvider.watchFavoriteSpotIds`), jamais par ses widgets. Une case de favori (`FavoriteSpotTile`) suit son propre spot (`favoriteSpotProvider(id)`) ; un spot supprimé depuis reste en case grisée « Spot indisponible ».
- Ces providers n'ont pas la relance automatique de Riverpod (`retry: null`, comme `currentProfileProvider`) : pendant ses essais la grille resterait en chargement sans fin (ex. index Firestore pas encore prêt). L'erreur s'affiche tout de suite (`ProfileMessage` : « Impossible de charger les spots. » et « Réessayer », qui invalide le provider).
- **Modifier le profil** : `ProfileForm`, pré-rempli avec `initial` (`AvatarPicker(currentUrl:)` montre la photo actuelle). `copyWith` garde `avatarUrl` si aucune nouvelle photo n'est choisie. `onSaved` (après un enregistrement réussi) affiche « Profil enregistré » et referme la page.

## Réglages

Feature `settings` : thème, langue et préférences de téléchargement, gardés **sur le téléphone** (`shared_preferences`), pas dans Firestore : ce sont des choix de l'appareil, lus avant le premier écran.

```
domain/  entities/app_preferences.dart         AppPreferences (theme, language, photoDownload, mapDownload),
                                               ThemePreference (system | light | dark),
                                               LanguagePreference (system | french | english),
                                               PhotoDownloadPreference (wifiOnly | always | never),
                                               MapDownloadPreference (suggest | never)
         repositories/preferences_repository.dart  load() synchrone, save(preferences)
data/    repositories/shared_preferences_repository.dart  le nom de l'enum en texte ; valeur
                                               absente ou inconnue = le premier choix
presentation/
         apply_language.dart                   applyLanguage (LocaleSettings de slang),
                                               ThemePreference.themeMode (ThemeMode de Flutter)
         providers/settings_providers.dart     preferencesRepositoryProvider (remplacé dans main.dart),
                                               languageApplierProvider, appPreferencesProvider,
                                               showDebugToolsProvider (vrai en flavor dev)
         pages/settings_page.dart              thème, langue, téléchargements, « Se déconnecter », section Debug
                                               (flavor dev uniquement)
         widgets/                              settings_section, theme_selector, language_selector,
                                               photo_download_selector, map_download_selector,
                                               crash_test_button (erreur de test Crashlytics)
```

- `main.dart` ouvre `SharedPreferences` avant `runApp`, applique la langue enregistrée puis remplace `preferencesRepositoryProvider` : thème et langue sont les bons dès le premier écran, d'où un `load()` synchrone.
- `AppPreferencesController` (`Notifier`) : `setTheme` / `setLanguage` / `setPhotoDownload` / `setMapDownload` changent l'écran tout de suite puis écrivent sur le téléphone (rien si le choix ne change pas). `setLanguage` passe par `languageApplierProvider` (`applyLanguage`), remplaçable dans les tests.
- `SpotShareApp` lit `appPreferencesProvider` pour le `themeMode` de `MaterialApp` ; la langue suit `TranslationProvider` de slang.

## Spot

Feature `spot` (fiche détail d'un spot) : `domain`, `data` et `presentation` (fiche, visionneuse plein écran).

```
domain/  entities/spot.dart                    Spot (titre, catégorie, position, médias, tags, auteur, compteurs, moyenne)
         entities/spot_media.dart              SpotMedia scellé : SpotPhoto | SpotVideo
         entities/                             geo_position, spot_category, rating, spot_review, review_reply, spot_author
         repositories/spot_repository.dart     watchSpot(id), watchRecentSpots(limit:), watchNearbySpots(center, radiusInMeters:),
                                               watchSpotsByAuthor(authorId, limit:), watchSavedSpots(limit:) (Drift seulement)
         repositories/favorite_repository.dart watchIsFavorite, watchFavoriteSpotIds(userId, limit:), setFavorite
         repositories/review_repository.dart   watchReviews(spotId, limit:), watchMyReview, saveReview, deleteReview,
                                               watchReplies(spotId, reviewId, limit:), addReply, deleteReply
         repositories/spot_author_repository.dart  watchAuthor(userId)
         usecases/                             save_review et add_reply (trim du texte), delete_review, delete_reply
data/    models/                               spot_dto, review_dto, review_reply_dto, spot_author_dto, favorite_dto (format Firestore)
         mappers/                              DTO -> entité ; spot_mapper ignore les médias mal formés et renvoie null pour un spot incomplet, review_mapper et review_reply_mapper les avis et réponses mal formés ;
                                               spot_row_mapper, spot_author_mapper, favorite_mapper : vers et depuis les lignes Drift
         datasources/*_remote_data_source.dart  Firestore : spot, review (avis et réponses), spot_author, favorite
         datasources/*_local_data_source.dart  Drift : spot, spot_author, favorite
         repositories/firebase_*_repository.dart  orchestrent les sources et convertissent en Failure
presentation/
         providers/spot_providers.dart         tous les providers de la feature (voir ci-dessous)
         providers/spot_covers_preload_provider.dart  spotCoversPreloadProvider : photos des spots gardés, téléchargées selon les Réglages
         providers/spot_distance_providers.dart  position de l'utilisateur et distance au spot (lit getCurrentPositionProvider de map)
         providers/review_draft.dart           ReviewDraft : note, points forts et photos de l'avis en cours d'écriture
         providers/spot_gallery_item.dart      SpotGalleryItem : un média de la galerie plein écran (spot ou avis)
         pages/spot_detail_page.dart           SpotDetailPage : fiche transparente posée sur la carte
         pages/spot_reviews_page.dart          SpotReviewsPage : tous les avis, dans un panneau
         pages/review_composer_page.dart       ReviewComposerPage : écrire ou modifier mon avis
         pages/spot_media_viewer_page.dart     SpotMediaViewerPage : visionneuse plein écran
         travel_estimate.dart                  travelMinutes(mètres, TravelMode) : temps à pied, à vélo, en voiture (Dart pur)
         review_highlight_ui.dart              libellé traduit d'un ReviewHighlight
         widgets/                              un widget par fichier : spot_cards_carousel, spot_overview_card,
                                               spot_place_card, spot_reviews_card, spot_section_tabs,
                                               favorite_button, spot_go_button, review_list, review_tile,
                                               my_review_tile, review_composer_form, spot_gallery_viewer,
                                               spot_media_pager, gallery_thumbnail_strip, reply_thread…
```

- Spots, auteurs et favoris : l'écran lit Drift, Firestore met Drift à jour (`LocalFirstStream`, voir « Lecture locale d'abord »). Avis et réponses : lecture directe sur Firestore, avec son cache natif hors-ligne. Toutes les lectures sont exposées en `Stream` (les écritures sont des `Future`).
- Spot absent : `NotFoundFailure` si la réponse vient du serveur, `NetworkFailure` si elle vient du cache (on ne sait pas encore s'il existe).
- Spot mal formé (champ requis absent ou mal typé) : écarté des listes ; `watchSpot` le traite comme introuvable (`NotFoundFailure`).
- Média sans `type` ou sans champ requis : ignoré par le mapper, le reste du spot s'affiche. Catégorie inconnue : `SpotCategory.other`.
- Avis : `spots/{id}/reviews/{uid}` (note 1 à 5 et message facultatif), l'id du document est l'uid, donc un seul avis par utilisateur par construction ; du plus récent au plus ancien. Réponses : `spots/{id}/reviews/{uid}/replies/{id}`, à un seul niveau, du plus ancien au plus récent ; l'avis porte `replyCount`.
- Auteur : lu dans `users/{uid}` par la source de données propre à `spot` (`SpotAuthorRemoteDataSource`), sans importer `profile`. Un auteur jamais chargé reste en attente jusqu'à la réponse du serveur, sans message d'erreur. « par Nom » sur la fiche, la photo et le nom d'un avis ou d'une réponse ouvrent le profil de l'auteur (`AuthorProfileLink` → `AppRoutes.userProfile`). La photo ronde d'un auteur (`AuthorAvatar`) est dans `core/widgets`, partagée avec le profil.
- `averageRating`, `ratingCount` (le nombre d'avis), `favoriteCount` et `replyCount` (sur l'avis) sont écrits côté serveur par les Cloud Functions (recomptage des avis, réponses et favoris) : le client ne les modifie jamais. Le `geohash` (calculé depuis `location`) n'est pas dans l'entité : le DTO et la table Drift le gardent pour chercher les spots d'une zone. Voir [backend-firebase.md](backend-firebase.md#cloud-functions).

### Écrans

Tout reste au-dessus de la carte de l'accueil : la fiche, la liste des avis et le formulaire sont des routes transparentes (`CustomTransitionPage(opaque: false)`), enfants de `home`. Une route qui en recouvre une autre l'efface en fondu (`secondaryAnimation`).

- **Fiche** (`SpotDetailPage`) : bouton retour et menu du propriétaire en haut, trois cartes au milieu, `FavoriteButton` et `SpotGoButton` (« Y aller · 5 min ») en bas. Sur téléphone, `SpotCardsCarousel` (`PageView`, carte suivante visible) et `SpotSectionTabs` (« Aperçu / Lieu / Avis ») restent synchronisés ; en largeur `expanded`, `SpotCardsRow` pose les trois cartes côte à côte. Chargement : `SpotDetailSkeleton` ; erreur (dont spot supprimé) : `SpotLoadError` avec « Réessayer ». La fiche se ferme aussi en touchant la carte derrière elle (`SpotDetailBackdrop`) ou en la glissant vers le bas (`SpotDetailDismissible` : elle suit le doigt, se ferme au-delà de 120 px ou d'un geste rapide, sinon revient en place) ; la fermeture libère le focus de la carte. Retours haptiques : léger au changement de carte, d'onglet, de filtre et d'étoile, plus marqué au favori (`lightImpact`) et à la publication d'un avis (`mediumImpact`). Le cœur et les étoiles grossissent brièvement quand ils changent d'état.
  - **Aperçu** (`SpotOverviewCard`) : `SpotCoverPhoto` (première photo, `Hero` de la liste de la carte, badge du nombre de photos, tap = visionneuse), catégorie, distance et temps à pied, titre, note et auteur (`SpotRatingLine`, un `Wrap` : l'auteur passe à la ligne au lieu d'être coupé), description (résumée à 3 lignes) et tags. Un tap sur le texte de la carte ouvre le post en plein écran (`AppRoutes.spotPost`), où tout se lit ; la photo, elle, ouvre la visionneuse. Le texte de la carte défile quand il dépasse : pour fermer la fiche en glissant, on glisse la photo.
  - **Lieu** (`SpotPlaceCard`) : adresse à copier, temps à pied / à vélo / en voiture (`SpotTravelRows`, masqués sans position), « Ouvrir dans Plans ».
  - **Avis** (`SpotReviewsCard`) : moyenne et répartition (`RatingOverview`, `RatingBars`), dernier avis (`LatestReviewPreview`), « Voir les N avis » et « Donner mon avis » / « Modifier mon avis » (absent pour l'auteur du spot).
- **Distances et itinéraires** : la distance est à vol d'oiseau (`spotDistanceProvider`), les temps de trajet sont estimés par `travelMinutes` (5 km/h à pied, 15 à vélo, 30 en voiture, arrondi au-dessus). « Y aller » et « Ouvrir dans Plans » ouvrent Apple Plans sur iOS, Google Maps ailleurs, par un lien https (`directionsUrl` / `placeUrl` de `core/geo/external_map_urls.dart`, `url_launcher` via `externalUrlLauncherProvider` de `core/providers`, surchargé en test). Échec : `SnackBar`.
- **Carte** : la fiche ne connaît pas la carte. Le routeur lui passe `onSpotShown` (appelé une fois, après la frame, quand le spot est connu) et `onClosed` (à la fermeture), qui appellent `spotFocusProvider.focus(spot)` et `release()` de `map`.
- **Tous les avis** (`SpotReviewsPage`, panneau `SpotSheet`) : résumé, filtres (`ReviewFilterChips` : tous, 5 ★, 4 ★, 3 ★ et moins), nombre d'avis du filtre (lu dans `ratingDistribution`) et tri (`ReviewSortBar` : plus récents, mieux notés), mon avis épinglé en haut (`MyReviewTile`, bordure `action`, « Modifier »), puis `ReviewList` (« Voir plus » par 20, `ReviewTile` par avis : auteur, note, texte, points forts, photos 72 × 72). En bas, « Donner mon avis », ou « Retour à la fiche » quand j'ai déjà un avis ou que je suis l'auteur. Le panneau se ferme en glissant l'indicateur ou l'en-tête vers le bas (`SpotDetailDismissible`, comme la fiche) ; glisser la liste la fait défiler.
- **Formulaire d'avis** (`ReviewComposerPage`, panneau sur un voile) : note obligatoire (5 étoiles et libellé), points forts proposés selon la catégorie (`ReviewHighlight.suggestionsFor`, 6 au plus), texte facultatif de 500 caractères, jusqu'à 4 photos (`ImageSourceSheet`, `imagePickerProvider`). En modification, il est pré-rempli avec mon avis (photos déjà en ligne gardées en `PublishedReviewPhoto`) et propose « Supprimer mon avis » après confirmation ; sans changement, il se ferme sans écrire. Glisser l'indicateur ou l'en-tête vers le bas le ferme aussi, comme la croix : le brouillon est perdu. Publié, il se ferme avec `true` : `openReviewComposer` affiche « Merci, ton avis est publié ! » et, depuis la fiche, ouvre la liste des avis.
- **Réponses** : « Répondre » n'existe que sur un avis avec message ; `ReviewReplies` (boutons « Répondre » / « Voir les N réponses » et fil déplié, sous chaque `ReviewTile` comme sous `MyReviewTile`), `ReplyThread` (fil à un niveau, lu seulement une fois déplié, « Voir plus » par 20 ; hors ligne, il dit si aucune réponse n'est enregistrée sur l'appareil), `ReplyTile` (suppression de ses propres réponses après confirmation) et `ReplyComposer`. Supprimer un avis supprime ses réponses (Function `onReviewDeleted`).
- **Visionneuse** (`SpotMediaViewerPage`, fond noir dans les deux thèmes) : la galerie (`spotGalleryProvider`) contient les médias du spot puis les photos des avis. `SpotGalleryViewer` affiche le compteur « 2 / 12 », `SpotMediaPager` (`ZoomablePhoto` avec pager bloqué tant que la photo est zoomée, ou `SpotVideoPlayer`), glisser vers le bas pour fermer, l'auteur de la photo (`GalleryAuthorRow`, « Voir l'avis » pour une photo d'avis) et les miniatures (`GalleryThumbnailStrip`) pour sauter à une photo.
- **Entrée** : la fiche s'ouvre depuis la liste de la carte (`NearbySpotTile`) et depuis le feed, qui portent le même `Hero` que la photo de la carte Aperçu.

### Providers

Fichier `presentation/providers/spot_providers.dart`, écrit à la main (pas de codegen) ; la position et la distance sont dans `spot_distance_providers.dart`, pour que `spot_providers.dart` n'importe pas `map`.

- **Infrastructure** : `spotRepositoryProvider`, `reviewRepositoryProvider`, `favoriteRepositoryProvider`, `spotAuthorRepositoryProvider` (construits sur `FirebaseFirestore.instance`), les cas d'usage `saveReviewProvider`, `deleteReviewProvider`, `addReplyProvider`, `deleteReplyProvider`, `setFavoriteProvider`. L'ouverture d'un lien externe (`externalUrlLauncherProvider`) et le lecteur vidéo (`videoControllerFactoryProvider`) sont dans `core/providers`, partagés avec le feed.
- **Lectures** (`StreamProvider.autoDispose`) : `spotProvider(spotId)`, `spotAuthorProvider(userId)`, `myReviewProvider(spotId)` (`null` sans utilisateur connecté), `isFavoriteProvider(spotId)`, `latestReviewProvider(spotId)` (dernier avis, carte Avis), `repliesProvider(key)`.
- **Contenu sans compteurs** : `spotContentProvider(spotId)` (`Provider.autoDispose`) est ce que `SpotDetailPage` observe ; il met note et compteurs à 0 (`withoutServerFields`, appliqué aussi au spot reçu en `extra`) pour ne notifier que si le contenu change. Les widgets qui affichent les compteurs les lisent via `.select` sur `spotProvider`.
- **Liste des avis** : `reviewQueryProvider(spotId)` (`ReviewQueryController` : `setFilter`, `setSort`, qui remettent la pagination à la première page) et `reviewsLimitProvider(spotId)` (`PageLimit`, 20 par page, `showMore()`) ; `reviewsProvider(spotId)` les `watch`, donc le flux est rouvert à chaque changement. `reviewPageProvider(spotId)` en tire les ids des avis (sans le mien) et `hasMore` (décidé sur la page brute) ; `reviewProvider(key)` sélectionne un avis, pour que `ReviewTile` ne se reconstruise que pour le sien. `key` est `ReviewKey` (`spotId`, `reviewId`).
- **Galerie** : `reviewsWithPhotosProvider(spotId)` lit les **50 avis les plus récents** (`galleryReviewLimit`) et garde ceux qui ont des photos ; `spotGalleryProvider(spotId)` y ajoute en tête les médias du spot. Les photos d'avis plus anciens n'apparaissent pas dans la visionneuse. Avis en erreur : la galerie se limite aux médias du spot.
- **Brouillon d'avis** : `reviewDraftProvider(spotId)` (`ReviewDraftController`) part de mon avis s'il existe (lu une fois), et porte la note, les points forts et les photos (`pickPhotos`, `removePhoto`) ; le texte reste dans le `TextEditingController` du formulaire.
- **Pagination des réponses** : `repliesLimitProvider(key)` (même `PageLimit`, 20 par page) et `repliesProvider(key)`, mêmes principes ; un fil n'est lu qu'une fois déplié.
- **Actions** (`AsyncNotifierProvider.autoDispose<SubmitController, void>`) : `saveReviewControllerProvider`, `deleteReviewControllerProvider`, `deleteReplyControllerProvider`, `favoriteControllerProvider`, et `replyControllerProvider(key)` (la même classe `SubmitController`, une instance par avis, `key` étant le `ReviewKey` du spot et de l'avis : répondre à un avis ne met pas les autres en chargement, même pour les avis d'une même personne sur deux spots).
- **Distance** : `spotViewerPositionProvider` (position de l'utilisateur, `null` si refusée) et `spotDistanceProvider(spotId)`.

**Mise à jour optimiste (latency compensation)** : Firestore émet l'écriture locale immédiatement dans les flux ouverts, puis l'annule si le serveur la rejette. `myReviewProvider` et `isFavoriteProvider` restent donc de simples `StreamProvider` : pas d'état optimiste géré à la main. L'erreur de l'écriture n'arrive pas par ce flux mais par le contrôleur (`AsyncError`), affichée par `showErrorBottomSheet`. Le bouton favori et le champ de réponse ne se bloquent donc pas pendant l'envoi : le champ se vide tout de suite, et le texte y revient si le serveur refuse. Le formulaire d'avis, lui, attend la réponse avant de se fermer, pour ne pas perdre un avis refusé. Le nombre de favoris est calculé par le serveur : `favoriteCountProvider((spotId, serverCount))` lui ajoute ou retire mon favori en attendant le nouveau compteur.

**Lisibles par les autres features** (le feed par exemple) : uniquement les providers d'infrastructure `spotRepositoryProvider`, `reviewRepositoryProvider`, `favoriteRepositoryProvider`, `spotAuthorRepositoryProvider`, `saveReviewProvider`, `deleteReviewProvider`, `addReplyProvider`, `deleteReplyProvider`, `setFavoriteProvider`. Les providers d'état d'écran et les contrôleurs appartiennent aux écrans de `spot`.

## Feed

Feature `feed` : un flux vertical plein écran (une carte de spot par page, à la TikTok). Elle n'a pas de couche `data` : elle lit les spots par `spotRepositoryProvider` de `spot` (`watchRecentSpots`, `watchNearbySpots`) et les favoris par `favoriteRepositoryProvider` / `setFavoriteProvider`.

```
domain/  entities/feed_tab.dart                FeedTab : forYou | nearby
         entities/feed_zone.dart               FeedZone : centre (AroundMe | ChosenPlace) + rayon (500 m à 20 km)
         usecases/rank_for_you.dart            RankForYou : classement « Pour toi » (Dart pur)
presentation/
         providers/feed_providers.dart         tous les providers de la feature (voir ci-dessous)
         pages/feed_page.dart                  FeedPage : flux, en-tête par-dessus, barre de navigation en bas
         pages/feed_spot_post_page.dart        FeedSpotPostPage : un spot seul en plein écran, ouvert depuis l'aperçu de la fiche, un profil ou les favoris
         feed_layout.dart                      feedBottomInset / feedContentBottom : place laissée à la barre (withNavigationBar) et aux points du carrousel
         feed_preload.dart                     feedPreloadUrls : images à télécharger à l'avance (Dart pur)
         feed_photo_image.dart                 precacheFeedPhoto : télécharge et décode une photo à la taille de FeedPhoto
         widgets/                              un widget par fichier : feed_header, feed_tab_switch, feed_category_chips,
                                               feed_zone_chip, feed_zone_sheet, feed_radius_slider, feed_pager,
                                               feed_spots_page_view, feed_spot_card (spot n° i du flux) → feed_spot_view
                                               (le spot en plein écran), feed_media_carousel, feed_photo,
                                               feed_video, feed_double_tap_like, feed_heart_burst, feed_spot_info
                                               (feed_spot_author + feed_spot_headline + feed_spot_description),
                                               feed_action_rail (favori, noter, avis, Y aller, son)…
```

- **Deux onglets** : « Pour toi » (les 50 spots les plus récents, `forYouPoolSize`, classés par `RankForYou`) et « À proximité » (`watchNearbySpots`, du plus proche au plus loin). Le filtre de catégorie s'applique aux deux (`FilterSpots` de `map`).
- **Classement « Pour toi »** (formule de Hacker News) : score = (favoris × 2 + avis + 1) / (âge en heures + 2)^1,5. Un spot récent remonte, puis descend avec le temps sauf s'il gagne des favoris et des avis.
- **Zone « À proximité »** : autour de ma position (par défaut, 2 km) ou autour d'un point choisi sur une carte (`FeedZoneSheet`, avec le sélecteur de lieu injecté). Position refusée : message avec « Réessayer » et « Choisir un point sur la carte ». La zone n'est pas mémorisée d'un lancement à l'autre.
- **Vidéos** (`FeedVideo`) : lecture automatique, sans le son (bouton son du rail, réglage commun à tout le feed), en boucle, recadrées comme les photos. Le `PageView` garde la carte suivante construite (`allowImplicitScrolling`) : sa vidéo est déjà chargée en y arrivant. Une vidéo ne joue que si sa carte et son média sont affichés, qu'aucune page ne recouvre le feed (`ModalRoute.isCurrentOf`) et que l'app est au premier plan (`AppLifecycleListener`). Toucher la vidéo la met en pause.
- **Préchargement des photos** : à chaque spot affiché, `FeedSpotsPageView` télécharge à l'avance les autres médias de ce spot (son carrousel) et le premier média des 3 spots suivants (l'aperçu pour une vidéo), une seule fois chacun. `precacheFeedPhoto` les décode à la largeur de l'écran, avec la même clé de cache que `FeedPhoto` (`ResizeImage` autour de `CachedNetworkImageProvider`) : la photo s'affiche sans attendre. Passe par `feedPhotoPreloaderProvider`, surchargé en test.
- **Post seul** (`FeedSpotPostPage`) : `FeedSpotView`, la même vue que les cartes du flux, sur `spotProvider(spotId)`, sans barre de navigation (`withNavigationBar: false`), avec un bouton retour ; le titre ramène à la fiche si elle est dessous (`fromDetail`), sinon il l'ouvre sur la carte par `context.go` (profil, favoris). Le feed n'est pas réutilisé : il ne contient que les spots de la zone choisie.
- **Auteur** (`FeedSpotAuthor`) : photo et nom de l'auteur en haut des infos de la carte (`spotAuthorProvider`, « Auteur inconnu » sans nom), un tap ouvre son profil (`AuthorProfileLink` de `spot`).
- **Gestes** : double-tap = ajouter aux favoris (jamais retirer, cœur animé à l'endroit touché, retour haptique) ; toucher le titre ouvre la fiche sur la carte ; toucher la description (si elle dépasse 2 lignes) la déplie sur place, photo assombrie, et la replie au tap suivant (`feedDescriptionExpandedProvider(spotId)`, `autoDispose` : repliée quand la carte quitte l'écran ; au-delà de 40 % de l'écran, le texte défile) ; la bulle des avis ouvre `SpotReviewsPage` qui monte du bas ; l'étoile ouvre le formulaire d'avis par `openReviewComposer`, comme la fiche (même message, publié ou en attente du réseau) ; « Y aller » ouvre l'itinéraire comme sur la fiche.

### Providers

- **Réglages** (`Notifier`) : `feedTabProvider`, `feedCategoryProvider`, `feedZoneProvider` (`aroundMe`, `choosePlace`, `setRadius`), `feedMutedProvider` (vrai au départ), `feedActiveIndexProvider` (carte affichée, remise à 0 quand l'onglet, la catégorie ou la zone change), `feedDescriptionExpandedProvider(spotId)` (description dépliée).
- **Spots** : `forYouSpotsProvider`, `nearbyFeedSpotsProvider` (attend le centre : `nearbyFeedCenterProvider`, lui-même sur `feedUserPositionProvider`), puis `feedSpotsProvider` (selon l'onglet, filtré). `feedSpotIdsProvider` n'en garde que les ids, comparés par valeur : un compteur qui change ne reconstruit pas le `PageView` ; chaque carte lit son spot par `feedSpotProvider(id)`.
- **Préchargement** : `feedPhotoPreloaderProvider` (par défaut `precacheFeedPhoto`).
- **Favori** : mêmes `isFavoriteProvider(spotId)` et `submitFavorite(ref, controller: …)` que la fiche (feature `spot`), avec le contrôleur du feed `feedFavoriteControllerProvider` (`SubmitController`, erreur affichée une seule fois par `FeedPager`) : la fiche, posée sur le feed, garde le sien (`favoriteControllerProvider`) et l'erreur ne s'affiche pas deux fois.

## Création, édition et suppression de spot

Feature `spot_editor`, séparée de `spot` : `spot` **lit** un spot publié (flux temps réel, compteurs), `spot_editor` **écrit** (brouillon, validation, envoi de fichiers). Aucun écran de lecture ne dépend du formulaire, et inversement. Conception détaillée et alternatives écartées : `docs/superpowers/specs/2026-11-29-spot-editor-design.md`.

```
domain/  entities/spot_draft.dart              SpotDraft : ce que l'utilisateur saisit (tout peut manquer)
         entities/draft_media.dart             DraftMedia scellé : LocalPhoto(chemin) | ExistingMedia(média en ligne)
         entities/spot_draft_rules.dart        SpotDraftRules : la validation, seule source de vérité côté app
         entities/spot_draft_issue.dart        SpotDraftIssue : code d'un problème (traduit par la présentation)
         entities/spot_permissions.dart        SpotPermissions.canEdit / canDelete (auteur, administrateur)
         entities/pending_spot.dart            PendingSpot : spot créé hors ligne, en attente de publication
         entities/spot_save_result.dart        SpotSaveResult scellé : SpotSaved (en ligne) | SpotQueued (mis en file)
         entities/address_suggestion.dart      AddressSuggestion : libellé + position
         repositories/                         spot_editor_repository (créer, modifier, supprimer, spotExists),
                                               geocoding_repository (adresse <-> position),
                                               pending_spot_repository (la file d'attente de l'appareil)
         usecases/                             create_spot, publish_spot, update_spot, delete_spot, search_address,
                                               reverse_geocode, queue_spot, sync_pending_spots
data/    models/                               spot_write_dto (la Map envoyée à Firestore), address_suggestion_dto
         mappers/                              spot_draft_mapper, address_suggestion_mapper, pending_spot_mapper
         datasources/                          spot_editor_remote (Firestore + Storage), geocoding_remote (Cloud Functions),
                                               pending_spot_local (table Drift + photos sur l'appareil)
         repositories/                         firebase_spot_editor, firebase_geocoding, local_pending_spot
presentation/
         providers/spot_editor_providers.dart  infrastructure, brouillon, envoi, suppression
         providers/location_providers.dart     recherche d'adresse (délai), bouton « Ma position »,
                                               position de l'utilisateur pour l'aperçu
         providers/annotation_providers.dart   traits, couleur, photo décodée, enregistrement
         providers/pending_spot_providers.dart file d'attente et synchronisation
         annotation_stroke.dart, annotation_renderer.dart   un trait, et la seule fonction qui sait le dessiner
         spot_draft_issue_text.dart            SpotDraftIssue -> texte localisé
         editor_step.dart                      EditorStep : les 4 étapes, et l'étape où se corrige chaque SpotDraftIssue
         tag_suggestions_for.dart              tags proposés selon la catégorie (listes traduites dans l'i18n)
         pill_input_decoration.dart, dashed_border_painter.dart   champ en pilule, bordure pointillée
         pages/spot_editor_page.dart           SpotEditorPage : création (spotId null) ou édition
         pages/photo_annotation_page.dart      PhotoAnnotationPage : dessiner sur une photo du brouillon
         widgets/                              un widget par fichier. Assistant : spot_editor_form, spot_editor_frame,
                                               spot_editor_header, editor_step_indicator, editor_step_dot,
                                               spot_editor_bottom_bar, spot_editor_submit, spot_editor_step_body,
                                               editor_step_title, editor_issue_text.
                                               Étape 1 : spot_photos_step, draft_media_grid, reorderable_media_tile,
                                               draft_media_tile, cover_badge, add_media_tile,
                                               photo_reorder_hint, photo_source_buttons, photo_source_button.
                                               Étape 2 : spot_location_step, address_search_field, address_suggestions,
                                               location_picker_panel, map_hint_pill, my_position_button, pin_address_row.
                                               Étape 3 : spot_info_step, spot_title_field, spot_category_selector,
                                               category_tile, spot_description_field.
                                               Étape 4 : spot_tags_step, spot_tags_field, tag_chip, tag_suggestions,
                                               spot_preview_card, spot_preview_photo, spot_preview_details.
                                               Autres : annotation_*, spot_owner_menu,
                                               pending_spots_banner, pending_spots_sheet, pending_spot_tile…
```

### Brouillon et validation

- Le formulaire manipule un `SpotDraft`, pas un `Spot` : un `Spot` est toujours complet (`category` et `location` obligatoires), un brouillon ne l'est jamais au début. Deux types rendent l'état « incomplet » représentable sans champs nullables partout.
- `DraftMedia` est une classe scellée : un `switch` qui oublie un cas ne compile pas (`DraftMediaImage`, `spot_draft_mapper`).
- `SpotDraftRules` renvoie un **code** (`SpotDraftIssue`), jamais un texte : le domaine ne connaît pas les traductions. Les champs de texte, le bouton d'envoi et les use cases appellent les mêmes fonctions ; les mêmes bornes sont répétées dans `firestore.rules`, parce que le serveur ne fait jamais confiance au client.
- Un brouillon invalide qui arrive jusqu'à un use case est une erreur de programmation (`ArgumentError`), pas une `Failure` : l'écran aurait dû l'empêcher.

### Où vit l'état du formulaire

- **Texte** (titre, description, adresse) : `TextEditingController` dans `SpotEditorForm`, qui survit au changement d'étape, validé par le `Form` (`AutovalidateMode.onUserInteraction`) : l'erreur apparaît pendant la saisie, sans notifier Riverpod à chaque lettre.
- **Le reste** (catégorie, médias et leur ordre, position, tags) : `spotDraftProvider(spotId)`, un `Notifier` en `autoDispose.family`. L'argument est l'id du spot modifié, `null` pour une création : quitter le formulaire vide le brouillon, sans code de nettoyage. Chaque widget n'écoute que son champ avec `.select`.
- **Étape affichée** : état visuel local de `SpotEditorForm` (`setState`) : l'étape courante et la plus lointaine atteinte. En création, l'indicateur n'ouvre qu'une étape déjà atteinte ; en édition, toutes.
- `draftIssuesVisibleProvider(spotId)` : vrai après un « Continuer » ou un envoi refusé, remis à faux à chaque changement d'étape. Tant qu'il est vrai, les erreurs de l'étape affichée apparaissent, celles des champs de texte comprises (le `Form` passe en `AutovalidateMode.always`).
- **Validation par étape** : « Continuer » calcule `SpotDraftRules.all` (ou `allOffline` pour une création hors ligne) sur le brouillon complet et ne garde que les problèmes de l'étape affichée (`EditorStep.of`) : une étape suivante incomplète ne bloque pas. L'envoi final vérifie tout et ouvre la première étape fautive (`EditorStep.firstWithIssue`). Les champs de texte d'une autre étape ne sont pas montés : ce sont les mêmes règles, appliquées au texte des contrôleurs, qui les vérifient.
- `spotEditorControllerProvider` (`AsyncNotifier<SpotSaveResult?>`) porte initial / loading / data / error de l'envoi ; sa valeur dit ce qu'est devenu le spot : `SpotSaved` ouvre sa fiche, `SpotQueued` revient à la carte avec le message de mise en attente.
- En édition, `editedSpotProvider(spotId)` lit le spot **une seule fois** (`watchSpot(id).first`, via `spotRepositoryProvider`) : un compteur qui change pendant la saisie ne réinitialise pas le formulaire.

### Écrans et navigation

- Routes : `AppRoutes.spotCreate` (`/spots/new`), `AppRoutes.spotEdit(id)` (`/spots/:spotId/edit`), et la route enfant `annotate` (`AppRoutes.spotAnnotate(spotId, index)`). **Piège** : `/spots/new` et `/spots/:spotId/edit` sont déclarées **avant** `/spots/:spotId`, sinon go_router prendrait `new` pour l'id d'un spot.
- Entrées : le « + » de la barre de navigation de la carte (`MapNavigationBar`, qui ne connaît que la route) et le menu de la fiche.
- `SpotEditorPage` : une seule page pour deux modes. En édition : indicateur pendant le chargement, `SpotEditorUnavailable` si le spot est introuvable ou n'est pas celui de l'utilisateur.
- **Assistant en 4 étapes** (1 Photos, 2 Lieu, 3 Infos, 4 Tags) : `SpotEditorFrame` empile l'en-tête (`SpotEditorHeader` : fermer, titre), l'indicateur d'étapes (`EditorStepIndicator`), le contenu de l'étape (`SpotEditorStepBody`) et la barre du bas (`SpotEditorBottomBar` : « Retour », « Continuer », puis « Publier » / « Enregistrer » / « Enregistrer hors ligne » à la dernière étape). Colonne centrée de 600 px au plus : même rendu sur tablette. Changer d'étape fait glisser le contenu dans le sens de la navigation (`AnimatedSwitcher` de `SpotEditorStepBody`) avec un léger retour haptique ; un « Continuer » ou un envoi refusé donne un retour plus marqué (`heavyImpact`).
- Après une création, `context.go` ouvre la fiche sur la carte, quel que soit l'onglet d'où vient le formulaire ; après une édition, retour à la fiche déjà dessous. Le bouton fermer demande confirmation s'il y a des modifications (`showConfirmDialog` de core) ; le retour du système (`PopScope`) revient d'abord à l'étape précédente. Avant d'ouvrir la fiche d'un nouveau spot, `showSpotPublished` affiche une coche animée « Spot publié ! » environ une seconde, avec un retour haptique (`AppHaptics.success`), le même que pour une modification ou une mise en attente hors ligne.
- **Inversion de dépendance entre features** : la fiche (`spot`) et la carte (`map`) affichent des widgets de `spot_editor` sans l'importer, et inversement. `SpotDetailPage` reçoit un `actionsBuilder` et `MapPage` un `notice` ; c'est le routeur (`core`) qui y branche `SpotOwnerMenu` et `PendingSpotsBanner`. `SettingsPage` reçoit de la même façon `mapZones` (`MapZonesList`, de `map`). De même, `SpotEditorPage` reçoit un `locationPicker` (voir « Lieu »).

### Photos et annotation

- `SpotDraftNotifier.pickPhotos` ouvre l'appareil photo ou la galerie (`imagePickerProvider`), photos réduites à 1600 px à la source : boutons « Appareil » et « Galerie », ou la case « Ajouter » de la grille. Les nouvelles photos restent des chemins locaux (`LocalPhoto`) jusqu'à l'envoi ; les médias déjà publiés (`ExistingMedia`, vidéo comprise via son affiche) s'affichent pareil.
- La première photo est la couverture (grande case, badge « Couverture »). Ordre : appui long puis glisser une case sur une autre (`LongPressDraggable` + `DragTarget`, `ReorderableMediaTile`), qui appelle `SpotDraftNotifier.movePhoto(from, to)` ; au lecteur d'écran, deux actions « Avancer / Reculer la photo ».
- Toucher une photo locale ouvre son annotation.
- Annotation : `AnnotationCanvas` capte le doigt (`GestureDetector`) et `AnnotationPainter` (`CustomPainter`) redessine. Les points d'un trait sont stockés **en proportion de l'image** (0 à 1) : le même trait se redessine à l'écran et, à sa taille d'origine, dans le fichier final. `paintStrokes` (`annotation_renderer.dart`) est la seule fonction qui trace : écran et export ne peuvent pas diverger.
- « Terminer » dessine photo + traits dans un `PictureRecorder`, encode en PNG (seul format que Flutter sait écrire) et remplace la photo dans le brouillon. Seule une photo locale s'annote.

### Lieu

- **Carte à pin fixe** : on déplace la carte sous un pin fixé au centre. La carte vit dans `map` (`LocationPickerMap`, MapLibre vue du dessus, `buildMapStyle`), le formulaire dans `spot_editor` : aucune n'importe l'autre. Le contrat est dans `core/widgets/location_picker.dart` : `LocationPickerBuilder` (fabrique : centre initial, contrôleur, rappel `onMoved`) et `LocationPickerController` (`moveTo`, pour que le formulaire déplace la carte). `map` expose la fabrique par `locationPickerBuilderProvider` (`map/presentation/location_picker.dart`) ; le routeur la passe à `SpotEditorPage`. En test, `pumpApp` la remplace par `FakeLocationPicker`.
- `onMoved` n'est appelé qu'après un **geste** de l'utilisateur (`CameraChangeReason.gesture`), jamais après un `moveTo` : le spot prend le centre de la carte, puis, 400 ms après le dernier arrêt (`addressSearchDelay`), `ReverseGeocode` remplace le texte de l'adresse. Si elle est introuvable (hors ligne), le champ est vidé : l'ancienne adresse ne correspond plus au pin. Le spot n'est jamais placé tout seul à l'ouverture.
- « Ma position » : `getCurrentPositionProvider` (feature `map`), déplace la carte, puis `ReverseGeocode` pour l'adresse. Si l'adresse ne peut pas être trouvée, la position est gardée et l'adresse reste à saisir.
- Choisir une suggestion place le spot, remplit l'adresse et déplace la carte, sans recherche inverse.
- L'étape ne défile pas tant que l'écran est assez haut : la carte reçoit tous les gestes verticaux. Sur un écran trop bas (clavier ouvert, paysage), elle défile, avec une carte de hauteur minimale.
- Hors ligne, les tuiles peuvent manquer, mais l'adresse tapée et « Ma position » suffisent (règles `allOffline`).
- Recherche : `addressSuggestionsProvider((text, languageCode))`, un `FutureProvider.autoDispose.family` qui attend 400 ms avant d'appeler le serveur. Si l'utilisateur tape encore, l'écran n'écoute plus cette recherche : elle est détruite pendant l'attente et n'appelle rien. Sous 3 caractères, `SearchAddress` ne demande rien.
- La clé du service de géocodage n'est jamais dans l'app : voir [backend-firebase.md](backend-firebase.md#cloud-functions).

### Suppression

- `SpotOwnerMenu` n'apparaît que si `SpotPermissions` l'autorise : « Modifier » pour l'auteur, « Supprimer » pour l'auteur ou un administrateur (`isAdminProvider`). Cacher le bouton est du confort : ce sont les règles Firestore qui protègent.
- Le client supprime seulement le document ; la Cloud Function `onSpotDeleted` nettoie sous-collections et photos. Désactivée hors ligne.
- Limite connue : dès la suppression locale, la fiche affiche « Introuvable » un court instant avant le retour à la carte ; si le serveur refuse ensuite (droits retirés entre-temps), le spot réapparaît sans message.

## Carte

Feature `map` : l'accueil. Une carte inclinée avec les bâtiments en relief, les spots proches en marqueurs et en cartes.

```
domain/  entities/map_marker.dart              MapMarker scellé : SpotMarker | ClusterMarker
         entities/search_area.dart             SearchArea : centre + rayon de la recherche
         entities/place_spots_sort.dart        PlaceSpotsSort : recent | mostLiked (liste d'un même endroit)
         repositories/location_repository.dart currentPosition()
         usecases/                             get_current_position, cluster_spots (regroupement),
                                               filter_spots (catégorie + texte),
                                               search_area_for (zone à charger selon la caméra),
                                               choose_cluster_tap (zoomer ou ouvrir la liste d'un groupe),
                                               sort_spots (plus récents / plus aimés)
data/    repositories/geolocator_location_repository.dart  permission + position (geolocator), converties en Failure
         repositories/maplibre_map_zone_repository.dart  zones de carte téléchargées (OfflineManager de MapLibre)
presentation/
         providers/map_providers.dart          providers de la carte (voir ci-dessous)
         providers/map_zone_providers.dart     zones hors ligne : liste, proposition, téléchargement, suppression
         map_style.dart                        buildMapStyle(colors) : style MapLibre depuis les tokens du thème
         maplibre_camera.dart                  MapLibreCamera : implémente MapCamera sur le contrôleur MapLibre
         pages/map_page.dart                   MapPage : carrousel de cartes en bas (téléphone) ou colonne à gauche (écran large)
         widgets/                              un widget par fichier : spot_map (MapLibre), spot_markers_layer,
                                               spot_pin, cluster_pin, user_location_dot/halo, map_search_bar,
                                               map_category_chips, map_spot_count, map_navigation_bar,
                                               map_locate_button, map_tilt_button, map_overlays (haut),
                                               map_bottom_panel (bas), map_overlay_fade, spot_pin_label,
                                               nearby_spots_carousel, spot_carousel, spot_card,
                                               nearby_spots_panel, nearby_spots_list, place_spots_sheet,
                                               place_spots_sort_switch, place_spot_tile,
                                               map_zone_notice (carte), download_zone_sheet,
                                               never_suggest_zones_button,
                                               map_zones_list et map_zone_tile (Réglages)…
```

- **Moteur** : `maplibre` rend la carte dans une `Texture` Flutter. Les marqueurs sont des widgets (`WidgetLayer`), pas des images : même thème, mêmes `Semantics`, mêmes tests que le reste de l'app. Les tuiles vectorielles viennent d'OpenFreeMap (données OpenStreetMap, sans clé d'API) ; l'attribution reste affichée sur la carte (`SourceAttribution`).
- **Style** : `buildMapStyle` écrit le style MapLibre en JSON à partir des tokens `map*` du thème (terrain, rues, grands axes, végétation, eau, bâtiments). Clair et sombre viennent du même code. Les bâtiments sont extrudés à leur hauteur réelle, avec une teinte plus soutenue quand ils sont hauts ; entre les zooms 14 et 15,5 ils sortent progressivement du sol, pour qu'un quartier dense vu de loin reste lisible.
- **2D / 3D** : `MapTiltButton` bascule `mapTiltedProvider`. En 3D la caméra est inclinée et le calque `building-3d` (extrusion) est visible ; en 2D elle repasse à la verticale, nord en haut, et c'est le calque `building-flat` (empreintes à plat) qui s'affiche. Les deux calques sont dans le même style : on ne change que leur visibilité, sans recharger la carte. Un changement de thème recharge le style, d'où le rappel dans `onStyleLoaded`. Le choix n'est pas mémorisé d'un lancement à l'autre.
- **Spots d'une zone** : `SpotRepository.watchNearbySpots(center, radiusInMeters:)` interroge Firestore par plages de `geohash` (une requête par cellule recouvrant le rayon, `core/geo/geohash.dart`), fusionne les résultats, puis refiltre sur la distance réelle et trie du plus proche au plus loin. La précision des cellules s'adapte au rayon (5 caractères pour un quartier, 1 pour un continent) et chaque cellule est limitée à 100 spots, pour borner les lectures quand la carte est très dézoomée. Un spot dont le `geohash` n'est pas encore écrit par la Cloud Function n'apparaît pas.
- **La recherche suit la carte** : au départ, la zone est un disque de 2 km autour de la position. À la fin de chaque mouvement de caméra, `SearchAreaFor` calcule la zone affichée (centre de la caméra, rayon déduit du zoom, 2 km au minimum) ; elle ne remplace la zone chargée que si la carte a glissé de plus de 40 % du rayon ou si le zoom a nettement changé, pour ne pas rouvrir les flux Firestore à chaque petit geste. La pastille du nombre de spots (sous les filtres) passe alors de « autour de toi » à « dans cette zone », et « Recentrer » revient à la recherche autour de la position. Les distances des cartes restent mesurées depuis la position réelle (absentes si elle est inconnue).
- **Regroupement** : `ClusterSpots` projette chaque spot en pixels (Web Mercator) au zoom courant et regroupe ceux qui tombent dans la même case de 56 px. Recalculé seulement quand le zoom change d'un demi-niveau (`mapZoomProvider`). Toucher un groupe zoome dessus (`+1,5`), sauf si zoomer ne le séparerait pas (`ChooseClusterTap`) : tous ses spots à moins de 15 m de son centre (même adresse), ou zoom suivant au-delà de 18 (niveau de la rue). Il ouvre alors la liste de ses spots.
- **Liste d'un même endroit** (`PlaceSpotsSheet`, feuille modale, 75 % de l'écran au plus) : « N spots à cet endroit », tri « Plus récents » / « Plus aimés » (`PlaceSpotsSortSwitch` ; « Plus aimés » = favoris, puis nombre d'avis, puis le plus récent), recherche sur le titre, les tags et l'adresse à partir de 5 spots (`FilterSpots`). Chaque `PlaceSpotTile` montre vignette, catégorie et distance, titre, note et nombre de favoris (cœur en contour gris : un compteur, le cœur rouge plein reste réservé à « mon favori »). Choisir un spot ferme la feuille en le renvoyant (`showPlaceSpotsSheet` → `Spot?`), puis `ClusterPin` ouvre sa fiche (le routeur est lu avant d'attendre : le marqueur peut être reconstruit pendant que la liste est ouverte).
- **Position** : demandée à l'ouverture. Refusée ou introuvable, la carte se centre sur Paris (`defaultMapCenter`) et un bandeau avec « Réessayer » s'affiche au-dessus des cartes (en haut de la colonne sur écran large) ; l'app reste utilisable.
- **Testabilité** : les widgets ne connaissent ni MapLibre ni son contrôleur. Ils passent par `spotMapBuilderProvider` (fabrique de la carte, surchargée en test par `FakeSpotMap`) et par l'interface `MapCamera` (`moveTo`, `setTilted`), dont l'implémentation réelle est `MapLibreCamera`. `moveTo` prend un cadrage `MapFraming` : `visibleArea` (par défaut, centre de la zone laissée libre par le carrousel et la barre) ou `top` (cible vers 22 % du haut de l'écran, au-dessus des cartes de la fiche ; `MapLibreCamera` le traduit en marge basse de `hauteur × (1 − 2 × 0,22)`).

- **Accueil (téléphone)** : en haut, barre de recherche (une croix l'efface et ferme le clavier dès qu'il y a du texte), filtres de catégorie, pastille « N spots autour de toi » (avec le bandeau des spots en attente) et boutons ronds (recentrer, 2D / 3D). En bas, un carrousel de `SpotCard` (`PageView`, une carte de 262 px par page, cadrée à gauche) au-dessus de la barre de navigation (`MapNavigationBar` : Carte, Flux, « + », Favoris et Profil ; `selectedIndex` dit l'onglet affiché, la même barre sert au feed, aux favoris et au profil). Flux ouvre le feed (`AppRoutes.feed`, voir « Feed »). Favoris ouvre `AppRoutes.favorites`. Profil ouvre la page de profil (`AppRoutes.profile`, voir « Profil utilisateur »). Faire glisser jusqu'à une carte sélectionne son spot et y amène la caméra ; toucher un marqueur le sélectionne et fait défiler le carrousel jusqu'à sa carte ; toucher une carte ouvre la fiche (`Hero` sur la vignette). Chargement, erreur (« Réessayer »), aucun spot et aucun résultat s'affichent à la place du carrousel. Le marqueur sélectionné est plus grand, avec le titre du spot dans une bulle à sa gauche (`SpotPinLabel`). Toucher un marqueur, un groupe, une pastille de catégorie ou un bouton rond, et passer d'une carte à l'autre, donnent un léger retour haptique (`HapticFeedback.selectionClick`).
- **Fiche par-dessus la carte** : les commandes de l'accueil (haut, carrousel, barre, colonne de l'écran large) sont enveloppées dans `MapOverlayFade`, qui les estompe et les rend inactives selon `ModalRoute.of(context).secondaryAnimation` : dès qu'une route recouvre l'accueil, seule la carte reste visible.
- **Écran large** (≥ 840) : les mêmes `SpotCard` en colonne (`NearbySpotsPanel`), le spot sélectionné en tête.

### Providers

- **Infrastructure** : `locationRepositoryProvider`, `getCurrentPositionProvider`, `clusterSpotsProvider`, `filterSpotsProvider`, `searchAreaForProvider`, `chooseClusterTapProvider`, `sortSpotsProvider`, `spotMapBuilderProvider`.
- **Données** : `userPositionProvider` (en erreur si la position est refusée), `mapCenterProvider` (position, sinon centre de repli : ne passe jamais en erreur), `movedSearchAreaProvider` (zone choisie en déplaçant la carte, `null` au départ), `searchAreaProvider` (zone effective), `nearbySpotsProvider` (flux des spots de cette zone).
- **Filtres, sélection et vue** (`Notifier`) : `mapCategoryFilterProvider`, `mapSearchQueryProvider`, `selectedSpotIdProvider`, `mapZoomProvider`, `mapTiltedProvider` (3D ou 2D).
- **Dérivés** : `visibleSpotsProvider` (spots proches filtrés, ce que cartes et marqueurs affichent), `mapMarkersProvider` (spots visibles regroupés selon le zoom).
- **Liste d'un même endroit** : `placeSpotsSortProvider` et `placeSpotsQueryProvider` (`Notifier.autoDispose` : remis à zéro à la fermeture), `placeSpotsProvider(cluster)` (les spots du groupe relus dans `visibleSpotsProvider`, donc à jour, puis filtrés et triés).
- **Caméra** : `mapCameraProvider` porte le `MapCamera` de la carte affichée. `MapCanvas` l'écoute pour le garder en vie tant que la page existe.
- **Fiche ouverte** : `spotFocusProvider` (`SpotFocus`) contient l'id du spot dont la fiche est affichée par-dessus la carte. Le routeur appelle `focus(spot)` à l'ouverture (sélection du spot, caméra en `MapFraming.top`) et `release()` à la fermeture (le spot reste sélectionné et revient au centre de la zone libre). `MapCanvas` l'écoute aussi pour le garder en vie.

- **Zones hors ligne** (`map_zone_providers.dart`) : `mapZonesProvider` (zones de l'appareil), `viewedMapCenterProvider` (centre de la carte, suivi à chaque mouvement), `suggestsMapZoneProvider` (faut-il proposer ?), `mapZoneDownloadProvider` et `mapZoneDeletionProvider` (gardés en vie). Voir « Zones de carte hors ligne ».

Rebuilds : `SpotMap` ne dépend que du thème. Seul `SpotMarkersLayer` se reconstruit quand les spots, la sélection ou la position changent ; chaque `SpotCard` n'observe que sa propre sélection (`select`), la pastille du nombre de spots et les états du carrousel observent chacun leur provider.

## Offline et persistance locale

Exigence : consultation hors-ligne des spots déjà chargés, navigation continue sans réseau, capture photo offline avec synchronisation différée.

1. **Lecture** : spots, auteurs et favoris sont lus dans la base locale Drift, que Firestore met à jour (*stale-while-revalidate*, ci-dessous). Les avis et réponses s'appuient sur le cache natif de Firestore.
2. **Images** : `CachedNetworkImage` et le cache disque de l'app, avec téléchargement à l'avance selon les Réglages (voir « Images hors ligne »).
3. **Création hors-ligne** : implémentée par la file d'attente ci-dessous. L'édition et la suppression d'un spot exigent le réseau (bouton désactivé).
4. **Favoris, avis et réponses** : possibles hors ligne, sauf un avis avec une nouvelle photo (voir « Écritures hors ligne »).
5. **Carte** : zones de 2 à 10 km téléchargées à la demande (voir « Zones de carte hors ligne »).

### Base locale (Drift)

- `core/database/app_database.dart` : `AppDatabase`, une base SQLite dans le dossier « documents » de l'app (`spotshare.sqlite`). Les tables sont dans `core/database/` et ne connaissent que des types simples (textes, nombres) : `core` ne dépend d'aucune feature, c'est le mapper de la feature qui convertit une ligne en entité.
- `appDatabaseProvider` ouvre l'unique connexion. Seules les sources de données (`data/datasources/`) s'en servent.
- Une requête `.watch()` émet à nouveau à chaque écriture dans la table : pas de `StreamController` à tenir à jour.
- **Changer une table** : modifier la classe, augmenter `schemaVersion`, écrire la migration (`MigrationStrategy.onUpgrade`), puis lancer `./scripts/generate_theme_and_i18n.sh`. Sans migration, l'app plante sur un téléphone qui a déjà l'ancienne table. `app_database.g.dart` est généré et versionné.

### Lecture locale d'abord

`LocalFirstStream` (`core/database/local_first_stream.dart`) relie une requête Drift et un flux Firestore. L'écran n'écoute que Drift : les données connues s'affichent tout de suite, puis se mettent à jour quand Firestore écrit dans Drift.

- **Enregistrer** : chaque réponse de Firestore est écrite dans Drift ; les spots identiques ne sont pas réécrits, pour ne pas faire relire tous les écrans ouverts.
- **Supprimer** : seulement sur une réponse confirmée par le serveur (`isFromCache` faux), et seulement dans la partie que cette réponse décrit en entier : la période couverte par une page de spots récents, ou une cellule de geohash complète. Un spot absent parce que la limite de la requête l'a écarté est gardé.
- **Résultat vide** (`EmptyMeaning`) : confirmé par le serveur, la liste est vraiment vide ; venu du cache, on n'en sait rien, donc `NetworkFailure` après 2 s (le temps que le serveur réponde). L'écran dit alors « aucun spot enregistré sur ton appareil » (`errors.notLoaded`, `failure.loadMessage`) au lieu de « Aucun spot » ou « Spot indisponible ».
- **Erreur du serveur** : ignorée à l'écran si des données locales sont affichées.
- **Favori** : `setFavorite` écrit d'abord dans Drift, puis dans Firestore, et revient en arrière si le serveur refuse. Tant que le serveur n'a pas fixé la date d'un favori, Drift garde sa date locale (`savePending`) : l'ordre de la liste ne change pas.
- `includeMetadataChanges: true` est nécessaire sur les flux Firestore : sans lui, une réponse identique au cache ne prévient pas que le serveur l'a confirmée.

### Écritures hors ligne

Mettre un favori, écrire, modifier ou supprimer son avis, répondre ou supprimer sa réponse : ce ne sont que des documents, donc la file d'attente de Firestore suffit. Elle est gardée sur l'appareil, survit à la fermeture de l'app et part au retour du réseau, dès que l'app est ouverte.

- **Problème réglé par `OfflineWriter`** : le `Future` d'une écriture Firestore ne se termine qu'à la réponse du serveur, donc jamais sans réseau. Hors ligne, on ne l'attend pas ; en ligne, on l'attend 5 s au plus (Wi-Fi sans internet). Les repositories `FirebaseFavoriteRepository` et `FirebaseReviewRepository` passent toutes leurs écritures par lui.
- **Refus du serveur** : en ligne, une `Failure` s'affiche comme avant. Après coup (retour du réseau), Firestore annule l'écriture et `undo` remet Drift dans l'état précédent, sans message.
- **Avis avec une nouvelle photo** : impossible hors ligne, la photo doit d'abord partir dans Storage. L'ajout de photo est désactivé et « Publier » se bloque si `ReviewDraft.hasNewPhotos` ; les photos déjà en ligne ne gênent pas.
- **Limite** : un avis déjà écrit depuis un autre appareil et jamais chargé ici n'est pas connu hors ligne. L'app propose alors d'en écrire un nouveau, que les règles Firestore refusent au retour du réseau : l'ancien avis reste.
- **Compteurs** (`favoriteCount`, `ratingCount`…) : calculés par les Functions, ils ne bougent qu'après l'envoi. Exception : le nombre de favoris du feed compte tout de suite mon favori (`favoriteCountProvider`).

### Images hors ligne

- **Cache** (`core/images/app_image_cache.dart`) : `useAppImageCache()`, appelé dans `main.dart`, donne à tous les `CachedNetworkImage` un même cache de 500 images (environ 200 Mo) gardées 90 jours, au lieu de 200 images et 30 jours par défaut. Au-delà, les plus anciennement vues sont effacées.
- **Téléchargement à l'avance** : `spotCoversPreloadProvider`, gardé en vie par `SpotShareApp`, télécharge la première photo (ou l'aperçu de la vidéo) des 200 spots les plus récents de la base locale, une à la fois. Le réglage « Photos hors ligne » décide quand : en Wi-Fi seulement (par défaut), toujours ou jamais. Il recommence quand la liste change ou quand le réseau revient ; une image déjà gardée n'est pas retéléchargée.
- **Pas gardés à l'avance** : les autres photos d'un spot, celles des avis et les avatars restent disponibles s'ils ont déjà été affichés. Les vidéos ne sont jamais gardées.
- **Limite** : ce cache est dans le dossier temporaire de l'app ; le système peut le vider s'il manque de place.

### Zones de carte hors ligne

- **Où** : dans la feature `map`. `MapZoneRepository` (domaine) liste, télécharge et supprime des `MapZone` ; `MapLibreMapZoneRepository` s'appuie sur l'`OfflineManager` de MapLibre. Les zones vivent dans la base de MapLibre, celle que la carte lit déjà : rien à changer pour les afficher, et Drift n'en garde pas de copie.
- **Avec l'accord de l'utilisateur** : en Wi-Fi, si le réglage est « Me proposer » et qu'aucune zone ne couvre le centre de la carte (zoom 12 au moins), `MapZoneNotice` affiche une pastille. Elle ouvre `DownloadZoneSheet` (rayon, taille annoncée, nom, « Télécharger », « Ne plus me proposer »). Refermer la feuille fait taire la proposition jusqu'au prochain lancement. Les Réglages (`MapZonesList`) listent et suppriment les zones, et permettent d'en ajouter une à tout moment, y compris en données mobiles (la feuille le signale).
- **Contenu** : un carré autour du centre, dont l'utilisateur choisit le rayon (`MapZoneRadius` : 2, 3, 5, 8 ou 10 km, 5 par défaut), zooms 8 à 14 (la carte agrandit le niveau 14 au-delà). À Paris : 18 Mo pour 5 km, 40 Mo pour 10 km. OpenFreeMap est un service gratuit qui demande des téléchargements de 50 Mo au plus, lancés par l'utilisateur : ni zone plus grande, ni téléchargement automatique. Le rayon d'une zone n'est pas enregistré à part : il se déduit de son carré.
- **Adresse des tuiles** : `https://tiles.openfreemap.org/planet/latest/…`. MapLibre retrouve une tuile par son adresse ; celle que publie OpenFreeMap porte une date et change chaque semaine, donc une zone deviendrait introuvable. Limite : `latest` répond, mais OpenFreeMap ne le documente pas.
- **Style** : MapLibre exige un style en https pour télécharger. `hosting/map-style.json` ne contient que la source de tuiles, sans calque ; les couleurs restent celles de `buildMapStyle`. Un test vérifie que les deux sources sont identiques. Tant que ce fichier n'est pas déployé (`./scripts/deploy-hosting.sh`), un téléchargement échoue avec « Zone non téléchargée ».
- **Échecs** : `MapZoneDownloader` (`mapZoneDownloadProvider`, un téléchargement à la fois, qui continue si on change d'écran) passe à `MapZoneFailed` si rien n'avance pendant 30 s, et le morceau est effacé. Une tuile en échec ou une coupure passagère n'arrête rien : MapLibre réessaie seul. Le nom et la taille ne sont écrits qu'à la fin : une zone sans eux (app fermée en cours de route) est supprimée à la lecture suivante.
- **Limite** : supprimer une zone prend quelques secondes, et ses tuiles peuvent rester un temps dans le cache courant de MapLibre.

### Bandeau hors ligne

`OfflineBanner` (pastille « Hors ligne », `core/widgets/`) s'affiche en haut de la carte, du feed et du profil quand `isOnlineNowProvider` est faux. Il partage le style de `PendingSpotsBanner` grâce à `NoticePill` : une icône, un texte court et, si besoin, une action.

### File d'attente des spots créés hors ligne

Le cache de Firestore sait mettre un document en attente, pas un fichier : une photo ne peut pas partir dans Storage sans réseau. D'où une file gérée par l'app (*outbox*).

- **Mise en attente** : hors ligne, le bouton du formulaire devient « Enregistrer hors ligne ». `QueueSpot` valide le brouillon avec `SpotDraftRules.allOffline`, fixe l'id du futur spot et l'ajoute à la file. Sans réseau on ne peut ni chercher une adresse ni trouver celle d'une position : il suffit donc de l'une des deux. Avec une position (« Utiliser ma position ») le spot est `waiting` ; avec une simple adresse tapée il est `needsLocation`.
- **Placer un spot enregistré avec une adresse tapée** : au retour du réseau, `SyncPendingSpots` cherche cette adresse. `AddressSuggestion.clearChoice` ne tranche à la place de l'utilisateur que si c'est sûr à 100 % : exactement une suggestion est `isExact`, c'est-à-dire que le service a reconnu toute l'adresse et qu'elle désigne un lieu précis (un bâtiment, pas une rue ni une ville : « rue de Rivoli » sans numéro ne suffit pas). C'est la Cloud Function qui en décide (`isExactMatch`), parce que c'est elle qui voit la réponse complète du service. Dans tous les autres cas, y compris un résultat unique mais incertain, le spot reste `needsLocation` et l'utilisateur choisit dans `ConfirmAddressSheet` (`ConfirmPendingLocation`). Un spot mal placé en silence serait pire qu'un spot publié avec un geste de plus.
- **Stockage** (`PendingSpotLocalDataSource`) : une ligne par spot dans la table `pending_spots`, et une copie des photos dans `<documents>/pending_spots/<spotId>/` (`path_provider`). Une photo reste un fichier : la base ne garde que son nom, car sur iOS le chemin complet du dossier change à chaque mise à jour de l'app. Les photos choisies vivent dans le cache de l'app, que le système peut vider : la copie les met à l'abri. Chaque écriture SQLite est entière ou absente, même si l'app est tuée au milieu. L'ancien fichier `queue.json` n'est pas importé.
- **Publication** (`SyncPendingSpots`) : du plus ancien au plus récent. Si l'adresse manquait, elle est cherchée à partir de la position. Pas de réseau (`NetworkFailure`) : on s'arrête, tout reste en attente. Autre refus : le spot passe en échec et les suivants continuent.
- **Envoi direct qui échoue** (Wi-Fi sans internet, coupure pendant l'envoi) : `PublishSpot` essaie de publier ; sur `NetworkFailure`, il met le spot en file avec le **même id**. Un refus du serveur (droits, contenu) reste une erreur affichée. L'écriture Firestore est bornée à 15 s (`SpotEditorRemoteDataSource`), sinon elle attendrait le serveur sans fin.
- **Rejouer sans doublon** : l'id est fixé à la mise en attente et les photos portent des noms stables (`photo_<n>`), donc un envoi rejoué réécrit les mêmes fichiers et le même document. Si le spot existe déjà (`spotExists`, essai coupé juste avant le retrait de la file), il sort simplement de la file. `spotExists` interroge le serveur, jamais le cache, après avoir laissé partir les écritures Firestore en attente : une création coupée par le délai peut encore être en route.
- **Déclenchement** : `pendingSpotsSyncProvider`, gardé en vie par `SpotShareApp` (`ref.listen`), relance la publication au démarrage, à chaque retour du réseau (`isOnlineProvider`) et à chaque changement d'utilisateur. Un seul passage à la fois. Un Wi-Fi sans internet ne signale pas le retour d'internet : tant qu'un spot est `waiting` et que l'appareil se dit connecté, un nouvel essai part toutes les minutes (`PendingSpotsSync.retryDelay`).
- **Écran** : `PendingSpotsBanner` (pastille sur la carte) compte les spots en attente de l'utilisateur connecté et ouvre `PendingSpotsSheet`, où l'on peut retirer un spot, renvoyer un spot refusé ou confirmer l'adresse d'un spot à placer.
- **Limite** : la publication n'a lieu que lorsque l'app est ouverte (pas de tâche de fond).
