import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:spotshare/core/router/app_redirect.dart';
import 'package:spotshare/core/router/not_found_page.dart';
import 'package:spotshare/core/theme/app_theme.dart';
import 'package:spotshare/features/auth/presentation/pages/email_page.dart';
import 'package:spotshare/features/auth/presentation/pages/forgot_password_page.dart';
import 'package:spotshare/features/auth/presentation/pages/password_page.dart';
import 'package:spotshare/features/auth/presentation/pages/welcome_page.dart';
import 'package:spotshare/features/auth/presentation/providers/auth_providers.dart';
import 'package:spotshare/features/feed/presentation/pages/feed_page.dart';
import 'package:spotshare/features/feed/presentation/pages/feed_spot_post_page.dart';
import 'package:spotshare/features/map/presentation/location_picker.dart';
import 'package:spotshare/features/map/presentation/pages/map_page.dart';
import 'package:spotshare/features/map/presentation/providers/map_providers.dart';
import 'package:spotshare/features/map/presentation/widgets/map_navigation_bar.dart';
import 'package:spotshare/features/map/presentation/widgets/map_zones_list.dart';
import 'package:spotshare/features/onboarding/presentation/pages/location_permission_page.dart';
import 'package:spotshare/features/profile/domain/entities/user_profile.dart';
import 'package:spotshare/features/profile/presentation/pages/favorites_page.dart';
import 'package:spotshare/features/profile/presentation/pages/profile_edit_page.dart';
import 'package:spotshare/features/profile/presentation/pages/profile_loading_page.dart';
import 'package:spotshare/features/profile/presentation/pages/profile_page.dart';
import 'package:spotshare/features/profile/presentation/pages/profile_setup_page.dart';
import 'package:spotshare/features/profile/presentation/pages/tastes_page.dart';
import 'package:spotshare/features/profile/presentation/providers/profile_providers.dart';
import 'package:spotshare/features/settings/presentation/pages/settings_page.dart';
import 'package:spotshare/features/spot/domain/entities/spot.dart';
import 'package:spotshare/features/spot/presentation/pages/review_composer_page.dart';
import 'package:spotshare/features/spot/presentation/pages/spot_detail_page.dart';
import 'package:spotshare/features/spot/presentation/pages/spot_media_viewer_page.dart';
import 'package:spotshare/features/spot/presentation/pages/spot_reviews_page.dart';
import 'package:spotshare/features/spot_editor/presentation/pages/photo_annotation_page.dart';
import 'package:spotshare/features/spot_editor/presentation/pages/spot_editor_page.dart';
import 'package:spotshare/features/spot_editor/presentation/widgets/pending_spots_banner.dart';
import 'package:spotshare/features/spot_editor/presentation/widgets/spot_owner_menu.dart';

abstract final class AppRoutes {
  static const home = '/';
  static const feed = '/$_feedSegment';
  static const _feedSegment = 'feed';
  static const favorites = '/$_favoritesSegment';
  static const _favoritesSegment = 'favorites';
  static const welcome = '/welcome';
  // Les étapes suivantes reçoivent l'e-mail saisi en `extra`.
  static const auth = '/auth';
  static const authPassword = '$auth/$_passwordSegment';
  static const _passwordSegment = 'password';
  static const authSignUp = '$auth/$_signUpSegment';
  static const _signUpSegment = 'sign-up';
  static const forgotPassword = '$authPassword/$_forgotSegment';
  static const _forgotSegment = 'forgot';
  static const profileLoading = '/loading';
  static const _onboardingPrefix = '/onboarding';
  static const onboardingProfile = '$_onboardingPrefix/profile';
  static const onboardingTastes = '$_onboardingPrefix/tastes';
  static const onboardingLocation = '$_onboardingPrefix/location';

  // Mon profil (onglet de la barre), sa modification et les réglages.
  static const profile = '/$_profileSegment';
  static const _profileSegment = 'profile';
  static const profileEdit = '$profile/$_editSegment';
  static const profileSettings = '$profile/$_settingsSegment';
  static const _settingsSegment = 'settings';

  // Profil d'un autre utilisateur, ouvert depuis une fiche ou un avis.
  static String userProfile(String userId) => '/$_usersSegment/$userId';
  static const _usersSegment = 'users';

  static const _spotsSegment = 'spots';
  static const _spotsPrefix = '/$_spotsSegment';

  static const spotCreate = '$_spotsPrefix/$_newSegment';
  static const _spotCreateSegment = '$_spotsSegment/$_newSegment';
  static const _newSegment = 'new';
  static const _editSegment = 'edit';

  static String spotEdit(String spotId) =>
      '${spotDetail(spotId)}/$_editSegment';

  // Annoter la photo n° [index] du brouillon ; [spotId] null pendant une création.
  static String spotAnnotate(String? spotId, int index) {
    final editor = spotId == null ? spotCreate : spotEdit(spotId);
    return '$editor/$_annotateSegment?index=$index';
  }

  static const _annotateSegment = 'annotate';
  static String spotDetail(String spotId) => '$_spotsPrefix/$spotId';
  static String spotMedia(
    String spotId,
    int index, {
    bool fromReviews = false,
  }) =>
      '${spotDetail(spotId)}/$_mediaSegment?index=$index'
      '${fromReviews ? '&$_fromParam=$_reviewsSegment' : ''}';

  // Le spot seul, en plein écran comme dans le feed.
  static String spotPost(String spotId, {bool fromDetail = false}) =>
      '${spotDetail(spotId)}/$_postSegment'
      '${fromDetail ? '?$_fromParam=$_spotsSegment' : ''}';

  static String spotReviews(String spotId) =>
      '${spotDetail(spotId)}/$_reviewsSegment';

  static String spotReviewCompose(String spotId) =>
      '${spotDetail(spotId)}/$_reviewSegment';

  static const _mediaSegment = 'media';
  static const _postSegment = 'post';
  static const _reviewsSegment = 'reviews';
  static const _reviewSegment = 'review';
  static const _fromParam = 'from';

  static const public = {
    welcome,
    auth,
    authPassword,
    authSignUp,
    forgotPassword,
  };
}

// Sans e-mail (lien direct, app relancée), retour à sa saisie.
String? _requireEmail(BuildContext context, GoRouterState state) =>
    state.extra is String ? null : AppRoutes.auth;

// Route enfant du formulaire (création et édition) : le formulaire reste dessous, son brouillon reste vivant.
final _annotateRoute = GoRoute(
  path: AppRoutes._annotateSegment,
  builder: (context, state) => PhotoAnnotationPage(
    spotId: state.pathParameters['spotId'],
    index: int.tryParse(state.uri.queryParameters['index'] ?? '') ?? 0,
  ),
);

CustomTransitionPage<Object?> _overlayPage(
  GoRouterState state,
  Widget child, {
  bool slide = true,
}) => CustomTransitionPage(
  key: state.pageKey,
  opaque: false,
  child: child,
  transitionsBuilder: (_, animation, secondaryAnimation, child) {
    final curved = animation.drive(CurveTween(curve: Curves.easeOutCubic));
    return FadeTransition(
      opacity: ReverseAnimation(secondaryAnimation),
      child: FadeTransition(
        opacity: curved,
        child: slide
            ? SlideTransition(
                position: Tween(
                  begin: const Offset(0, 0.08),
                  end: Offset.zero,
                ).animate(curved),
                child: child,
              )
            : child,
      ),
    );
  },
);

// Page classique : animation du système et, sur iOS, retour en glissant depuis la gauche.
// Avec `builder:`, go_router 18 cherche le MaterialApp du package material_ui, pas celui de
// flutter/material : il ne le trouve pas et ouvre la page sans animation ni geste.
MaterialPage<Object?> _standardPage(GoRouterState state, Widget child) =>
    MaterialPage(key: state.pageKey, child: child);

CustomTransitionPage<Object?> _sheetPage(GoRouterState state, Widget child) =>
    CustomTransitionPage(
      key: state.pageKey,
      child: child,
      transitionDuration: const Duration(milliseconds: 400),
      transitionsBuilder: (_, animation, _, child) => SlideTransition(
        position: Tween(begin: const Offset(0, 1), end: Offset.zero).animate(
          CurvedAnimation(
            parent: animation,
            curve: Curves.easeOutCubic,
            reverseCurve: Curves.easeInCubic,
          ),
        ),
        child: child,
      ),
    );

// Feuille par-dessus la page courante (les avis) : elle monte du bas, la page
// dessous s'assombrit et reste visible en haut.
CustomTransitionPage<Object?> _bottomSheetPage(
  BuildContext context,
  GoRouterState state,
  Widget child,
) => CustomTransitionPage(
  key: state.pageKey,
  opaque: false,
  barrierColor: context.appTheme.colors.scrim,
  child: child,
  transitionDuration: const Duration(milliseconds: 400),
  transitionsBuilder: (_, animation, _, child) => SlideTransition(
    position: Tween(begin: const Offset(0, 1), end: Offset.zero).animate(
      CurvedAnimation(
        parent: animation,
        curve: Curves.easeOutCubic,
        reverseCurve: Curves.easeInCubic,
      ),
    ),
    child: child,
  ),
);

// Page imposée par l'état du profil : à créer, en chargement, ou aucune (prêt).
String? _profileGate(AsyncValue<UserProfile?> profile) => switch (profile) {
  AsyncData(value: null) => AppRoutes.onboardingProfile,
  AsyncData() => null,
  _ => AppRoutes.profileLoading,
};

final routerProvider = Provider<GoRouter>((ref) {
  final sessionChanges = ValueNotifier(0);
  ref.listen(authStateProvider, (_, _) => sessionChanges.value++);
  // Seul le changement de page imposée relance le redirect : modifier son nom ou
  // sa bio ne doit pas relancer la navigation (la page « Modifier le profil » se refermerait mal).
  ref.listen(
    currentProfileProvider.select(_profileGate),
    (_, _) => sessionChanges.value++,
  );
  ref.onDispose(sessionChanges.dispose);
  final appRedirect = AppRedirect();

  final router = GoRouter(
    initialLocation: AppRoutes.home,
    refreshListenable: sessionChanges,
    redirect: (context, state) => appRedirect(
      signedIn: ref.read(authRepositoryProvider).currentUser != null,
      gate: _profileGate(ref.read(currentProfileProvider)),
      uri: state.uri,
    ),
    routes: [
      GoRoute(
        path: AppRoutes.home,
        // Le bandeau des spots en attente vient de spot_editor : la carte l'affiche sans connaître cette feature.
        builder: (context, state) =>
            const MapPage(notice: PendingSpotsBanner()),
        // Routes des spots sous l'accueil : la carte reste dessous, la fiche s'affiche par-dessus.
        routes: [
          // Le feed recouvre la carte (opaque). La fiche, les avis et le formulaire s'ouvrent
          // par-dessus lui avec context.push : go_router n'empile que la page demandée.
          GoRoute(
            path: AppRoutes._feedSegment,
            pageBuilder: (context, state) => CustomTransitionPage(
              key: state.pageKey,
              child: FeedPage(
                navigationBar: const MapNavigationBar(
                  selectedIndex: MapNavigationBar.feedIndex,
                ),
                locationPicker: ref.read(locationPickerBuilderProvider),
              ),
              transitionsBuilder: (_, animation, _, child) =>
                  FadeTransition(opacity: animation, child: child),
            ),
          ),
          GoRoute(
            path: AppRoutes._favoritesSegment,
            pageBuilder: (context, state) => CustomTransitionPage(
              key: state.pageKey,
              child: const FavoritesPage(
                navigationBar: MapNavigationBar(
                  selectedIndex: MapNavigationBar.favoritesIndex,
                ),
              ),
              transitionsBuilder: (_, animation, _, child) =>
                  FadeTransition(opacity: animation, child: child),
            ),
          ),
          // Mon profil, comme le feed : il recouvre la carte, la barre vient d'ici.
          GoRoute(
            path: AppRoutes._profileSegment,
            pageBuilder: (context, state) => CustomTransitionPage(
              key: state.pageKey,
              child: ProfilePage(
                // Le redirect garantit une session ici.
                userId: ref.read(currentUserIdProvider) ?? '',
                navigationBar: const MapNavigationBar(
                  selectedIndex: MapNavigationBar.profileIndex,
                ),
              ),
              transitionsBuilder: (_, animation, _, child) =>
                  FadeTransition(opacity: animation, child: child),
            ),
            routes: [
              GoRoute(
                path: AppRoutes._editSegment,
                pageBuilder: (context, state) =>
                    _standardPage(state, const ProfileEditPage()),
              ),
              GoRoute(
                path: AppRoutes._settingsSegment,
                // La liste des zones vient de map : settings l'affiche sans connaître cette feature.
                pageBuilder: (context, state) => _standardPage(
                  state,
                  const SettingsPage(mapZones: MapZonesList()),
                ),
              ),
            ],
          ),
          GoRoute(
            path: '${AppRoutes._usersSegment}/:userId',
            pageBuilder: (context, state) => _overlayPage(
              state,
              ProfilePage(userId: state.pathParameters['userId']!),
            ),
          ),
          // Avant « /spots/:spotId » : sinon go_router prendrait « new » pour l'id d'un spot.
          GoRoute(
            path: AppRoutes._spotCreateSegment,
            pageBuilder: (context, state) => _sheetPage(
              state,
              SpotEditorPage(
                locationPicker: ref.read(locationPickerBuilderProvider),
              ),
            ),
            routes: [_annotateRoute],
          ),
          GoRoute(
            path:
                '${AppRoutes._spotsSegment}/:spotId/${AppRoutes._editSegment}',
            pageBuilder: (context, state) => _sheetPage(
              state,
              SpotEditorPage(
                spotId: state.pathParameters['spotId'],
                locationPicker: ref.read(locationPickerBuilderProvider),
              ),
            ),
            routes: [_annotateRoute],
          ),
          GoRoute(
            path: '${AppRoutes._spotsSegment}/:spotId',
            pageBuilder: (context, state) => _overlayPage(
              state,
              SpotDetailPage(
                spotId: state.pathParameters['spotId']!,
                // Spot de la liste d'origine, absent sur un lien direct.
                initialSpot: switch (state.extra) {
                  final Spot spot => spot,
                  _ => null,
                },
                // Modifier / supprimer : apportés par spot_editor, que la fiche ne connaît pas.
                actionsBuilder: (context, spot) => SpotOwnerMenu(spot: spot),
                onSpotShown: (spot) {
                  if (ref.mounted) {
                    ref.read(spotFocusProvider.notifier).focus(spot);
                  }
                },
                onClosed: () {
                  if (ref.mounted) {
                    ref.read(spotFocusProvider.notifier).release();
                  }
                },
              ),
            ),
            routes: [
              GoRoute(
                path: AppRoutes._mediaSegment,
                // Fondu plutôt que glissement : seule l'image en Hero bouge à l'écran.
                pageBuilder: (context, state) => CustomTransitionPage(
                  key: state.pageKey,
                  child: SpotMediaViewerPage(
                    spotId: state.pathParameters['spotId']!,
                    initialIndex:
                        int.tryParse(
                          state.uri.queryParameters['index'] ?? '',
                        ) ??
                        0,
                    fromReviews:
                        state.uri.queryParameters[AppRoutes._fromParam] ==
                        AppRoutes._reviewsSegment,
                  ),
                  transitionsBuilder: (_, animation, _, child) =>
                      FadeTransition(opacity: animation, child: child),
                ),
              ),
              // Fondu : la photo de l'aperçu vole jusqu'au plein écran (Hero).
              GoRoute(
                path: AppRoutes._postSegment,
                pageBuilder: (context, state) => CustomTransitionPage(
                  key: state.pageKey,
                  child: FeedSpotPostPage(
                    spotId: state.pathParameters['spotId']!,
                    fromDetail:
                        state.uri.queryParameters[AppRoutes._fromParam] ==
                        AppRoutes._spotsSegment,
                  ),
                  transitionsBuilder: (_, animation, _, child) =>
                      FadeTransition(opacity: animation, child: child),
                ),
              ),
              GoRoute(
                path: AppRoutes._reviewsSegment,
                pageBuilder: (context, state) => _bottomSheetPage(
                  context,
                  state,
                  SpotReviewsPage(spotId: state.pathParameters['spotId']!),
                ),
              ),
              GoRoute(
                path: AppRoutes._reviewSegment,
                pageBuilder: (context, state) => _overlayPage(
                  state,
                  ReviewComposerPage(spotId: state.pathParameters['spotId']!),
                  slide: false,
                ),
              ),
            ],
          ),
        ],
      ),
      GoRoute(
        path: AppRoutes.welcome,
        builder: (context, state) => const WelcomePage(),
      ),
      GoRoute(
        path: AppRoutes.auth,
        pageBuilder: (context, state) =>
            _standardPage(state, const EmailPage()),
        routes: [
          GoRoute(
            path: AppRoutes._passwordSegment,
            redirect: _requireEmail,
            pageBuilder: (context, state) => _standardPage(
              state,
              PasswordPage(email: state.extra! as String),
            ),
            routes: [
              GoRoute(
                path: AppRoutes._forgotSegment,
                pageBuilder: (context, state) => _standardPage(
                  state,
                  ForgotPasswordPage(initialEmail: state.extra! as String),
                ),
              ),
            ],
          ),
          GoRoute(
            path: AppRoutes._signUpSegment,
            redirect: _requireEmail,
            pageBuilder: (context, state) => _standardPage(
              state,
              PasswordPage(email: state.extra! as String, isNewAccount: true),
            ),
          ),
        ],
      ),
      GoRoute(
        path: AppRoutes.profileLoading,
        builder: (context, state) => const ProfileLoadingPage(),
      ),
      GoRoute(
        path: AppRoutes.onboardingProfile,
        builder: (context, state) => const ProfileSetupPage(),
      ),
      GoRoute(
        path: AppRoutes.onboardingTastes,
        builder: (context, state) => const TastesPage(),
      ),
      GoRoute(
        path: AppRoutes.onboardingLocation,
        builder: (context, state) => const LocationPermissionPage(),
      ),
    ],
    errorBuilder: (context, state) => const NotFoundPage(),
  );
  ref.onDispose(router.dispose);
  return router;
});
