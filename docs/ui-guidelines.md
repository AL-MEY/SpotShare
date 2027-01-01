# UI et widgets

## Découpage de l'arbre

- Toute méthode `build()` de plus de 80 lignes est découpée en widgets dédiés (critère éliminatoire de la grille).
- Extraire en **classes** `StatelessWidget`, pas en méthodes `_buildXxx()` : les classes permettent `const` et des rebuilds isolés.
- Un widget par fichier, nommé d'après lui (`BioField` → `bio_field.dart`), même pour un widget qui ne sert qu'à un seul parent. Seule la classe `State` d'un `StatefulWidget` reste dans le fichier de son widget.
- `StatelessWidget` / `ConsumerWidget` par défaut. `StatefulWidget` seulement pour un état visuel local (contrôleurs d'animation, de texte, de scroll).
- `const` sur tout constructeur et tout sous-arbre statique. L'analyseur le signale (`prefer_const_constructors`).

## Thème Material 3

- Dans un widget, tout passe par `context.appTheme` : `colors`, `textStyles`, `spacing`, `radius`, `stroke`, `shadows`, `opacity`.
- Aucune couleur, taille de texte, marge ou rayon en dur dans un widget.
- `accent` (la couleur des marqueurs : encre en clair, orange en sombre) est réservé au favori, aux étoiles de note, aux marqueurs et au spot sélectionné : jamais sur un bouton d'action, qui utilise `action`. Ce qui se pose dessus (icône d'un marqueur) utilise `onAccent`.
- La carte suit le thème : ses couleurs sont les tokens `map*` du thème (terrain, rues, grands axes, végétation, eau, bâtiments), injectés dans le style par `buildMapStyle` (`features/map/presentation/map_style.dart`). Aucune couleur n'est écrite dans un fichier de style à part.
- Fonctionnement du thème (fichiers, primitives et alias, correspondance Material 3, police) et ajout d'un token : [theme.md](theme.md).
- Respecter les zones sécurisées : `SafeArea` sur chaque page (ou `Scaffold` qui la gère correctement).

## Responsive

- Layout adaptatif téléphone et tablette via `LayoutBuilder`, `OrientationBuilder` ou `MediaQuery.sizeOf(context)`.
- Breakpoints centralisés dans `core/layout/breakpoints.dart` : `WindowSize.fromWidth(constraints.maxWidth)` (largeur disponible via `LayoutBuilder`), jamais de seuil en dur dans une page.
  - `compact` : largeur < 600 (téléphone)
  - `medium` : 600 ≤ largeur < 840
  - `expanded` : largeur ≥ 840 (tablette), plus de contenu côte à côte (ex. fiche spot : les trois cartes Aperçu / Lieu / Avis en ligne au lieu du carrousel)
- Tester au moins un écran clé en largeur tablette.

## Animations et fluidité

- Transitions `Hero` entre une carte du feed / de la carte et la fiche détaillée (même `tag` unique, `spotMediaHeroTag(spotId, index)`, soit `spot-media-$spotId-$index`).
- `AnimatedSwitcher` pour les transitions d'état (loading → data, favori on/off).
- Objectif 60/120 fps : listes avec `ListView.builder` / `PageView.builder`, pas de travail lourd dans `build`, pas de rebuild global.

## Images

- `CachedNetworkImage` pour toute image distante, avec `memCacheWidth`/`memCacheHeight` adaptés à la taille affichée et un placeholder. Pas de `cacheManager` à préciser : le cache de l'app est réglé une fois dans `main.dart` (voir « Images hors ligne » dans `docs/architecture.md`).
- Image d'arrivée d'un `Hero` (fiche, plein écran) : `SpotPreviewImage`, sans fondu, qui affiche d'abord la version déjà décodée par l'écran précédent (même URL et même largeur de décodage, ex. `spotListThumbnailSize`) puis la remplace par la version nette.
- Plein écran d'un média : route en fondu (`CustomTransitionPage`), pour que seul le `Hero` bouge ; une vidéo vole sous forme d'affiche (`SpotVideoPoster`, cadrée comme le lecteur).
- Fiche spot, liste des avis et formulaire d'avis : routes transparentes posées sur la carte (`opaque: false`, `Scaffold` au fond transparent) ; la carte reste visible et on ne quitte jamais le contexte du spot. Plein écran d'un média : fond noir dans les deux thèmes.

## Localisation FR / EN

- slang : clés dans `lib/i18n/fr.i18n.yaml` (langue de base) et `en.i18n.yaml`, config dans `slang.yaml`, génération via `./scripts/generate_theme_and_i18n.sh` (qui lance `fvm dart run slang`) (fichiers `strings*.g.dart` versionnés, jamais édités à la main).
- Accès dans un widget : `context.t.welcome.tagline` (import `package:spotshare/i18n/strings.g.dart`).
- Aucun texte visible en dur : toujours une clé, ajoutée dans **les deux** fichiers.
- Langue d'un format (`intl`) : toujours `t.$meta.locale.languageCode`. Nombre à une décimale (note moyenne, kilomètres) : `formatOneDecimal(t, value)` (`core/format/one_decimal.dart`).
- La langue choisie par l'utilisateur est persistée localement et restaurée au démarrage.

## Navigation

- Toujours `context.go(AppRoutes.xxx)` / `context.push(AppRoutes.xxx)` (go_router), jamais `Navigator.push` vers une page ni de chemin en dur. Détails : [architecture.md](architecture.md#navigation).

## Composants de base (`core/widgets/`)

Leur apparence vient des thèmes Material posés dans `app_theme_impl.dart` (`filledButtonTheme`, `outlinedButtonTheme`, `textButtonTheme`, `inputDecorationTheme`, `appBarTheme`, `segmentedButtonTheme`) : un `FilledButton` ou un `TextButton` écrit directement (dialogues) a donc le même style.

- `AppButton` : bouton pilule. `variant` : `filled` (action principale, par défaut), `outlined` (action secondaire), `text` (lien discret), `danger` (lien rouge : supprimer), `dangerFilled` (pilule rouge : confirmer une suppression), `muted` (pilule grise), `onMedia` (pilule translucide sur une photo). `size` : `large` (56 px, par défaut), `medium` (48 px, dans une carte), `small` (32 px à l'écran, zone tactile de 48 px, à côté d'un texte). `icon` ajoute une icône avant le libellé, après avec `iconAtEnd: true`. `onPressed: null` le désactive ; `isLoading: true` le désactive et affiche un indicateur, à utiliser pour toute soumission branchée sur un `AsyncValue`. Chaque appui déclenche un retour haptique léger (comme `AppIconButton`) : préférer ces composants aux boutons Material bruts (seuls les dialogues, `PhotoSourceButton` et `MyPositionButton` en gardent un).
- `AppIconButton` : bouton rond de 44 px sur `surface` (`size` pour un autre diamètre, ex. 48 sur la carte), pour fermer un écran ou revenir en arrière (`tooltip` obligatoire). `onMedia: true` : variante translucide posée sur une photo. `SpotBackButton` s'en sert.
- `AppTopBar(title:, actions:)` : la barre du haut des pages classiques (réglages, modifier le profil…), avec le retour en `AppIconButton`. À utiliser à la place d'une `AppBar`, dont la flèche automatique n'a ni notre style ni le retour haptique.
- `AppMenuButton<T>(tooltip:, options:, onSelected:)` : bouton qui ouvre un menu (actions d'un spot, tri des avis), avec `icon` ou `child`. Chaque `AppMenuOption` a un libellé, une icône facultative, `isDanger` (rouge) et `enabled`. `selected` coche le choix en cours. À utiliser à la place d'un `PopupMenuButton`.
- `ShareLinkButton` : `AppIconButton` qui partage le lien https d'une route (`path`) avec un texte traduit (`message(url)`). Passe la position du bouton à la feuille de partage (exigée sur iPad).
- `AppTextField` : `TextFormField` avec son libellé au-dessus (`label`), `hint`, `leadingIcon` (icône à gauche du texte), `suffix`, compteur via `maxLength`. Bordure fine au repos, plus épaisse en `foreground` au focus, `error` en erreur.
- `StatusBarStyle` : couleur des icônes de la barre d'état. Chaque page **sans** `AppBar` s'enveloppe dans `StatusBarStyle.forBackground(couleurDuFond, child: Scaffold(…))` (icônes claires sur fond sombre, foncées sur fond clair), ou `StatusBarStyle.light` sur une photo. Une `AppBar` pose son propre style et l'emporte : le style par défaut vient de `appBarTheme.systemOverlayStyle` (d'après `background`), une `AppBar` posée sur une photo passe `systemOverlayStyle: SystemUiOverlayStyle.light`.
- `StepPageLayout` : écran d'auth ou d'onboarding sans `AppBar` (pose son `StatusBarStyle`) : en-tête `StepPageHeader` (retour en `AppIconButton`, titre centré, action à droite comme « Passer », tout facultatif), `belowHeader` (ex. stepper), `illustration` au-dessus du titre, titre `h1` + sous-titre, contenu défilant, `bottom` épinglé en bas (action principale). `centered: true` centre le titre.
- `OnboardingStepper(current: …)` : progression Profil → Goûts → Position (`OnboardingStepperStep` : fait, en cours, à venir).
- `AppTextField` accepte aussi `prefixText` (« @ ») et `inputFormatters`.
- `AppChip` : pastille de filtre ou de choix de 44 px (`label`, `selected`, `icon` / `trailingIcon`, `tooltip` facultatifs ; `onTap: null` la désactive). `variant` : `surface` (sur un fond de page, par défaut), `floating` (posée sur la carte, avec ombre), `media` (translucide sur une photo, comme le feed). Choisie : fond `action` (ou blanc en `media`).
- `AppSegmentedControl<T>` : choix exclusif entre quelques options (`segments` : des `ButtonSegment` Material, `selected`, `onChanged`). Style de `segmentedButtonTheme` : segment choisi en `action`.
- `AppCard` : carte blanche flottante (`surface`, coins `rL`, ombre `float`), le bloc de base de la fiche spot.
- `FavoriteHeart(favorite: …)` : cœur plein ou vide qui grossit en changeant d'état, partagé par le bouton favori de la fiche et celui du feed.
- `BottomNavigationSlot(child:)` : place la barre de navigation en bas d'une page en `Stack`. `insetOf(context)` : l'espace à laisser sous le contenu.
- `AppNavigationBar` : barre de navigation flottante en pilule (`navBar`). Prend une liste d'`AppNavigationDestination` (icône, libellé) : toutes sont des icônes de même taille (libellé en tooltip), la sélectionnée est posée sur un rond clair, donc aucun bouton ne bouge en changeant d'onglet. `isPrimary: true` : action centrale cerclée (ajouter un spot), jamais affichée comme sélectionnée. Chaque destination touchée donne un retour haptique (`AppHaptics.selection`).
- `RadiusSlider` : curseur à crans pour choisir un rayon dans une liste (`radiiInMeters`, `index`, `onChanged`, `onChangeEnd`), partagé par la zone du feed et le téléchargement d'une zone de carte.
- `showImageSourceSheet(context)` : feuille « appareil photo / galerie », partagée par l'avatar, les photos d'un avis et celles d'un spot. Renvoie l'`ImageSource`, ou `null` si elle est refermée.
- `MediaTileButton` : petit bouton rond dans le coin d'une photo (la retirer), pour les photos d'un spot et d'un avis.
- `RatingStars` : note en étoiles, en lecture seule. Pour choisir une note : `ReviewRatingPicker` (feature `spot`).
- `NoticePill` : information courte posée sur un écran (spots en attente, téléchargement d'une zone de carte) ; `OfflineBanner` est sa version « Hors ligne ». Fond `surface`, pour se détacher de la page en clair comme en sombre.

## Clavier

Toucher hors d'un champ de saisie ferme le clavier, sur toutes les pages : `app.dart` remplace l'action `EditableTextTapOutsideIntent`, que Flutter n'applique pas au doigt sur mobile. Rien à ajouter dans un nouvel écran.

## Retours haptiques

- Toujours `AppHaptics` (`core/feedback/app_haptics.dart`), jamais `HapticFeedback` directement : une même intention vibre pareil partout. `tap` (bouton, carte ou photo touchés), `selection` (choix, onglet, page, cible), `success` (publication, enregistrement, j'aime), `error` (formulaire incomplet, message d'erreur).
- Les composants de `core/widgets/` (`AppButton`, `AppIconButton`, `AppChip`, `AppSegmentedControl`, `AppNavigationBar`, `NoticePill`, `showConfirmDialog`, `showErrorBottomSheet`) et `FeedActionButton` le font déjà : ne pas en rajouter dans leur `onTap` / `onPressed`.
- Sur un widget Material brut (`InkWell`, `IconButton`, `ListTile`…) : `onTap: AppHaptics.withTap(action)` pour un bouton, `AppHaptics.withSelection(action)` pour un choix. Une action nulle reste nulle, le bouton est donc toujours désactivé.

## Affichage des erreurs

- Erreur suite à une action (soumission, favori, suppression…) : `showErrorBottomSheet(context, failure, onRetry: …)` (`core/widgets/error_bottom_sheet.dart`), déclenchée depuis un `ref.listen`. Icône, titre et message dépendent du type de `Failure`.
- Erreur de chargement d'un écran : état d'erreur affiché dans la page (branche `error` du `.when`), avec `failure.title(t)` / `failure.message(t)`, toujours par `AppMessage(icon:, title:, message:, actions: [...])` (`core/widgets/app_message.dart`) ; même composant pour un état vide. `onMedia: true` sur le fond noir du feed.
- Confirmation avant une action qui fait perdre quelque chose (supprimer, quitter sans enregistrer) : `showConfirmDialog(context, title:, message:, cancelLabel:, confirmLabel:)` (`core/widgets/confirm_dialog.dart`), vrai si l'utilisateur confirme ; bouton de confirmation en rouge. Il affiche `AppDialog(title:, message:, actions:)` (`core/widgets/app_dialog.dart`), la seule boîte de dialogue de l'app : pas d'`AlertDialog`.
- Jamais de `e.toString()` ni de message Firebase affiché à l'utilisateur.

## Accessibilité

- Cibles tactiles ≥ 48 dp, `Semantics`/`tooltip` sur les boutons icônes, contrastes conformes en clair et sombre.
