# Flavors

L'app existe en deux variantes, ou *flavors*, qui partagent le même code mais pas les mêmes données. Chaque flavor a son identifiant d'app et son projet Firebase, donc les deux s'installent côte à côte sur un téléphone et un compte de test ne touche jamais la prod.

| Flavor | Usage | Bundle id / applicationId | Nom affiché | Projet Firebase | Point d'entrée |
|---|---|---|---|---|---|
| `dev` | développement, tests, démo | `com.almey.spotshare.dev` | SpotShare Dev | `spotshare-dev-b6185` | `lib/main_dev.dart` |
| `prod` | stores, correcteur | `com.almey.spotshare` | SpotShare | `spotshare-b7f94` | `lib/main_prod.dart` |

## Lancer et builder

Il n'y a pas de build « sans flavor » : on précise toujours le flavor **et** son point d'entrée, qui doivent correspondre.

```bash
fvm flutter run --flavor dev -t lib/main_dev.dart
fvm flutter build appbundle --release --flavor prod -t lib/main_prod.dart
./scripts/build_ipa_release_prod.sh   # IPA prod pour App Store Connect
```

Le script définit `BYPASS_PERMISSION_LOCATION_ALWAYS=1` avant le build. Cette variable retire de `geolocator` la demande de localisation permanente, que l'app n'utilise pas. Sans elle, App Store Connect refuse l'IPA (erreur 90683, `NSLocationAlwaysAndWhenInUseUsageDescription` manquante).

`--flavor` choisit la configuration native (identifiant, nom, fichier Firebase natif). `-t` choisit le code Dart lancé, donc les options Firebase. Un mélange des deux (`--flavor prod -t lib/main_dev.dart`) donnerait une app prod branchée sur le Firebase de dev.

Quand des valeurs par environnement apparaîtront, elles iront dans `env/<flavor>.json`, injectées avec `--dart-define-from-file` (voir [backend-firebase.md](backend-firebase.md)).

## Comment c'est câblé

### Dart

- `lib/main.dart` contient `runMainApp(FirebaseOptions)` : le démarrage commun (Firebase, langue, `ProviderScope`, `runApp`). Il n'a pas de `main()`.
- `lib/main_<flavor>.dart` n'a qu'une instruction : il appelle `runMainApp` avec le `DefaultFirebaseOptions` de son fichier `lib/firebase_options_<flavor>.dart`. C'est le seul endroit où le flavor est choisi côté Dart.
- `main_dev.dart` passe aussi `showDebugTools: true`, qui affiche la section Debug des réglages (erreur de test Crashlytics).
- Pour connaître le flavor au runtime, la constante `appFlavor` de `package:flutter/services.dart` vaut `'dev'` ou `'prod'`. Ne pas s'en servir pour brancher de la logique métier : une différence de comportement entre environnements passe par la config (`env/<flavor>.json`).

### Android

Dans `android/app/build.gradle.kts`, `productFlavors` déclare `dev` (suffixe `.dev`) et `prod`. Chaque flavor définit la ressource `app_name`, utilisée comme label dans `AndroidManifest.xml`. Avec AGP 9, ça suppose `buildFeatures { resValues = true }`.

Le plugin `com.google.gms.google-services` lit automatiquement `android/app/src/<flavor>/google-services.json` selon le flavor buildé.

### iOS

iOS ne connaît pas les flavors : Flutter les associe à un **scheme** et à des **build configurations** nommées `<Build>-<flavor>`.

- 6 configurations : `Debug`, `Profile` et `Release`, chacune en `-dev` et `-prod`. Les configurations d'origine (`Debug`, `Release`, `Profile`) et le scheme `Runner` ont été supprimés : un build sans flavor échoue au lieu de produire une app hybride.
- 2 schemes partagés, `dev` et `prod`, dans `ios/Runner.xcodeproj/xcshareddata/xcschemes/`.
- Par configuration : `PRODUCT_BUNDLE_IDENTIFIER`, `APP_DISPLAY_NAME` (lu par `CFBundleDisplayName` dans `Info.plist`) et un fichier `ios/Flutter/<Build>-<flavor>.xcconfig` qui inclut `Generated.xcconfig`.
- Par configuration aussi : `GOOGLE_CLIENT_ID` et `REVERSED_CLIENT_ID` (connexion Google), lus par `GIDClientID` et l'URL scheme de `Info.plist`. Ils recopient `CLIENT_ID` et `REVERSED_CLIENT_ID` du `GoogleService-Info.plist` du flavor : à remettre à jour dans Xcode si ce fichier est régénéré avec un autre client OAuth.
- L'icône est la même pour les deux flavors : `ios/Runner/AppIcon.icon`, à modifier avec Icon Composer (fourni avec Xcode 26+, nécessaire pour compiler). Ses calques SVG ont une version claire, sombre et teintée. iOS 26+ y applique l'effet Liquid Glass ; pour les versions plus anciennes, Xcode en génère des images fixes. Il n'y a pas d'`AppIcon.appiconset` : Xcode l'ignorerait.
- Les plugins passent par Swift Package Manager (pas de `Podfile`). La version iOS minimale est 15.0, imposée par Firebase.
- Chaque xcconfig exclut les architectures Intel du simulateur (`EXCLUDED_ARCHS[sdk=iphonesimulator*] = i386 x86_64`) : le moteur de carte (`maplibre_native`) n'est publié que pour le simulateur arm64. Conséquence : le simulateur iOS ne fonctionne que sur un Mac Apple Silicon ; sur un Mac Intel, utiliser un iPhone ou l'émulateur Android.

Le SDK Firebase natif cherche aussi un `GoogleService-Info.plist` dans l'app : sans lui, certains cas échouent, comme le démarrage à froid depuis une notification. La build phase `FlutterFire: "flutterfire bundle-service-file"` copie le bon fichier (`ios/flavors/<flavor>/`) dans l'app à chaque build, d'après l'entrée de la configuration courante dans `firebase.json`. La phase suivante, `FlutterFire: "flutterfire upload-crashlytics-symbols"`, envoie les dSYM à Crashlytics en Release (voir [backend-firebase.md](backend-firebase.md#crashlytics)).

### Firebase

`scripts/flutterfire-config.sh <flavor>` (re)génère toute la config d'un flavor : il enregistre les apps dans le projet Firebase si besoin, puis écrit les fichiers ci-dessous. Il complète aussi `firebase.json` pour que `Profile-<flavor>` et `Release-<flavor>` aient leur entrée, sinon l'archive iOS échoue.

| Fichier | Lu par |
|---|---|
| `lib/firebase_options_<flavor>.dart` | Dart (`main_<flavor>.dart`) |
| `android/app/src/<flavor>/google-services.json` | plugin Gradle google-services |
| `ios/flavors/<flavor>/GoogleService-Info.plist` | SDK natif iOS, via la build phase FlutterFire |
| `firebase.json` | build phase FlutterFire et `flutterfire configure` |

Ces fichiers contiennent des identifiants publics : ils sont versionnés. Ne jamais les éditer à la main, relancer le script.

### Liens https (App Links / Universal Links)

Chaque flavor a son domaine de liens, le site Hosting par défaut de son projet Firebase (voir [backend-firebase.md](backend-firebase.md#hosting--liens-https-qui-ouvrent-lapp)). Un lien `https://<domaine>/spots/<id>` ou `/users/<id>` ouvre l'app, et go_router affiche la route du même chemin : aucun package de deep link, Flutter transmet l'URL au routeur.

| Flavor | Domaine |
|---|---|
| `dev` | `spotshare-dev-b6185.web.app` |
| `prod` | `spotshare-b7f94.web.app` |

- Android : la placeholder `appLinkHost` de chaque flavor (`android/app/build.gradle.kts`) est utilisée par l'`intent-filter` `autoVerify` de `AndroidManifest.xml`, limité à `/spots/` et `/users/`.
- iOS : chaque `ios/Flutter/<Build>-<flavor>.xcconfig` définit `APP_LINK_HOST` et `CODE_SIGN_ENTITLEMENTS`. `ios/Runner/Runner.entitlements` déclare `applinks:$(APP_LINK_HOST)`. Il faut un compte Apple Developer payant : Xcode ajoute la capacité Associated Domains à l'App ID au premier build signé.

Tester sans partager de lien :

```bash
adb shell am start -a android.intent.action.VIEW -d https://spotshare-dev-b6185.web.app/spots/<id>
xcrun simctl openurl booted https://spotshare-dev-b6185.web.app/spots/<id>
adb shell pm get-app-links com.almey.spotshare.dev   # « verified » attendu pour le domaine
```

## Règles

- Tout run, build ou configuration d'IDE précise `--flavor` et le `-t` correspondant.
- Le flavor ne se choisit qu'à deux endroits : `--flavor` pour le natif, `main_<flavor>.dart` pour le Dart. Aucun `if (prod)` dispersé dans le code.
- Les développements et tests manuels se font en `dev`. `prod` ne sert qu'aux builds de livraison.
- Toute config Firebase côté console (fournisseurs d'auth, règles, index) se fait **dans les deux projets**. Les réglages liés à l'identifiant se font pour chaque bundle id : empreintes SHA Android, URL scheme Google sur iOS, App ID Apple pour `.dev`.
- Modifier un identifiant, un nom ou un projet Firebase impose de mettre à jour ce tableau, `scripts/flutterfire-config.sh`, puis de relancer le script. Un identifiant ou un domaine de liens modifié impose aussi de mettre à jour `hosting/well-known/` et le domaine du flavor (Android et iOS).

## Prérequis machine

- `fvm` et la version épinglée dans `.fvmrc`.
- Pour builder iOS : Xcode 26.2 ou plus (exigé par Firebase iOS 13), et `fvm dart pub global activate flutterfire_cli`, puisque la build phase FlutterFire l'appelle.
- Pour relancer `scripts/flutterfire-config.sh` : en plus, `firebase login` avec un compte qui a accès aux deux projets.

## Lancer sur un iPhone physique

Le projet ne fixe aucune équipe de signature : chacun signe avec la sienne, sans toucher au `project.pbxproj` partagé.

1. Copier `ios/Flutter/Signing.xcconfig.example` en `ios/Flutter/Signing.xcconfig` (ignoré par git) et y mettre son Team ID Apple (Xcode → Settings → Accounts, ou `security find-identity -v -p codesigning`). Les 6 xcconfig de flavor l'incluent s'il existe.
2. Être connecté à son compte Apple dans Xcode → Settings → Accounts. Au premier build, Xcode crée le certificat de développement, enregistre l'iPhone et l'App ID.
3. Sur l'iPhone : Réglages → Confidentialité et sécurité → Mode développeur activé, et faire confiance au Mac.
4. `fvm flutter run --flavor dev -t lib/main_dev.dart -d <id>` (id donné par `fvm flutter devices`, USB ou Wi-Fi).

## Problèmes connus

| Symptôme | Cause et solution |
|---|---|
| `Product Flavor dev contains custom resource values, but the feature is disabled` | AGP 9 : il manque `buildFeatures { resValues = true }`. |
| `Invalid manifest` sur `firebase-ios-sdk` | Xcode trop ancien : passer en 26.2 ou plus. |
| `no versions of 'firebase-ios-sdk' match the requirement …` alors que la version existe | Cache Swift Package Manager périmé : `git -C ~/Library/Caches/org.swift.swiftpm/repositories/firebase-ios-sdk-<hash> fetch --tags`, puis relancer le build. |
| `'firebase_xxx' depends on 'firebase-ios-sdk' …` incompatible avec un autre plugin | Chaque plugin Firebase fige une version du SDK iOS, et `pub get` ne vérifie pas qu'elles concordent. Mettre à jour tous les plugins Firebase ensemble, jamais un seul (la version est dans le `Package.swift` de chaque plugin). |
| `Requested entity already exists` pendant le script, alors que la console ne liste aucune app | Une app avec ce bundle id a été supprimée il y a moins de 30 jours. La restaurer dans Paramètres du projet → apps supprimées. |
| `429 RESOURCE_EXHAUSTED` pendant le script | Quota de création d'apps Firebase dépassé : attendre une minute et relancer. |
| `could not find a valid GoogleService-Info.plist` dans les logs Xcode | La configuration buildée n'a pas d'entrée dans `firebase.json` : relancer `scripts/flutterfire-config.sh <flavor>`. |
| Build Android qui casse d'un coup (`Unresolved reference 'compilerOptions'`) | Un Flutter global d'une autre version a re-migré `android/`. Pointer l'IDE sur `.fvm/flutter_sdk`, puis `fvm flutter create --platforms=android .`. |

## Ajouter un flavor (ex. `preprod`)

1. Android : un bloc dans `productFlavors`.
2. iOS : les 3 configurations `<Build>-preprod` (dupliquées depuis `-dev`), leurs xcconfig, le scheme `preprod`, le bundle id et `APP_DISPLAY_NAME`.
3. Dart : `lib/main_preprod.dart`.
4. Firebase : un bloc dans `scripts/flutterfire-config.sh`, puis lancer le script.
5. Liens : un domaine (`appLinkHost`, `APP_LINK_HOST`), une cible `hosting` dans `firebase.json` et `.firebaserc`, et ses fichiers `hosting/well-known/preprod/`.
6. Mettre à jour cette doc et le README.
