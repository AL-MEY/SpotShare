import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:spotshare/core/error/failure.dart';
import 'package:spotshare/core/router/app_router.dart';
import 'package:spotshare/features/feed/presentation/pages/feed_spot_post_page.dart';
import 'package:spotshare/features/map/presentation/pages/map_page.dart';
import 'package:spotshare/features/profile/domain/entities/user_profile.dart';
import 'package:spotshare/features/profile/presentation/pages/favorites_page.dart';
import 'package:spotshare/features/profile/presentation/pages/profile_edit_page.dart';
import 'package:spotshare/features/profile/presentation/pages/profile_page.dart';
import 'package:spotshare/features/settings/domain/entities/app_preferences.dart';
import 'package:spotshare/features/settings/presentation/pages/settings_page.dart';
import 'package:spotshare/features/spot/presentation/pages/spot_detail_page.dart';
import 'package:spotshare/features/spot/presentation/providers/spot_providers.dart';
import 'package:spotshare/features/spot/presentation/widgets/spot_back_button.dart';

import '../../../../helpers/fake_auth_repository.dart';
import '../../../../helpers/fake_favorite_repository.dart';
import '../../../../helpers/fake_preferences_repository.dart';
import '../../../../helpers/fake_profile_repository.dart';
import '../../../../helpers/fake_review_repository.dart';
import '../../../../helpers/fake_spot_author_repository.dart';
import '../../../../helpers/fake_spot_repository.dart';
import '../../../../helpers/pump_app.dart';
import '../../../../helpers/spot_fixtures.dart';

void main() {
  const me = 'uid';
  final terrace = buildSpot(
    id: 'terrace',
    title: 'Terrasse cachée',
    authorId: me,
    favoriteCount: 3,
    ratingCount: 2,
    createdAt: DateTime(2026, 11, 2),
  );
  final bakery = buildSpot(
    id: 'bakery',
    title: 'Boulangerie',
    authorId: me,
    favoriteCount: 1,
    ratingCount: 4,
    createdAt: DateTime(2026, 11, 3),
  );
  final garden = buildSpot(id: 'garden', title: 'Jardin secret');

  String currentPath(ProviderContainer container) => container
      .read(routerProvider)
      .routerDelegate
      .currentConfiguration
      .uri
      .path;

  Future<ProviderContainer> pumpProfile(
    WidgetTester tester, {
    FakeSpotRepository? spots,
    FakeProfileRepository? profile,
    FakePreferencesRepository? preferences,
    FakeFavoriteRepository? favorites,
  }) async {
    await tester.binding.setSurfaceSize(const Size(400, 900));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final authors = FakeSpotAuthorRepository();
    addTearDown(authors.dispose);
    final container = await pumpApp(
      tester,
      auth: FakeAuthRepository(FakeAuthRepository.user),
      profile: profile,
      spots:
          spots ??
          FakeSpotRepository(spot: garden, recent: [terrace, bakery, garden]),
      favorites: favorites ?? FakeFavoriteRepository({garden.id}),
      preferences: preferences,
      overrides: [
        reviewRepositoryProvider.overrideWithValue(FakeReviewRepository()),
        spotAuthorRepositoryProvider.overrideWithValue(authors),
      ],
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Profil'));
    await tester.pumpAndSettle();
    return container;
  }

  testWidgets('l’onglet Profil montre mon nom, ma bio, mes chiffres et mes '
      'spots', (tester) async {
    final container = await pumpProfile(tester);

    expect(currentPath(container), AppRoutes.profile);
    expect(find.text('Camille'), findsOneWidget);
    expect(find.text('Amatrice de cafés'), findsOneWidget);
    // 2 spots, 3 + 1 favoris reçus, 2 + 4 avis reçus.
    expect(find.text('2'), findsOneWidget);
    expect(find.text('4'), findsOneWidget);
    expect(find.text('6'), findsOneWidget);
    // Le plus récent d'abord ; pas le spot d'un autre.
    final titles = tester
        .widgetList<Semantics>(find.byType(Semantics))
        .map((s) => s.properties.label)
        .where((l) => l == 'Boulangerie' || l == 'Terrasse cachée')
        .toList();
    expect(titles, ['Boulangerie', 'Terrasse cachée']);
    expect(find.bySemanticsLabel('Jardin secret'), findsNothing);
  });

  testWidgets('l’onglet Favoris liste mes favoris', (tester) async {
    await pumpProfile(tester);

    await tester.tap(find.byTooltip('Favoris'));
    await tester.pumpAndSettle();

    expect(find.byType(FavoritesPage), findsOneWidget);
    expect(find.bySemanticsLabel('Jardin secret'), findsOneWidget);
    expect(find.bySemanticsLabel('Boulangerie'), findsNothing);
  });

  for (final (tab, page, title) in [
    ('Profil', ProfilePage, 'Boulangerie'),
    ('Favoris', FavoritesPage, 'Jardin secret'),
  ]) {
    testWidgets('$tab : une vignette ouvre le spot en plein écran, son titre '
        'ouvre la fiche sur la carte', (tester) async {
      await pumpProfile(
        tester,
        spots: FakeSpotRepository(
          spot: tab == 'Profil' ? bakery : garden,
          recent: [terrace, bakery, garden],
        ),
      );
      await tester.tap(find.byTooltip(tab));
      await tester.pumpAndSettle();

      await tester.tap(find.bySemanticsLabel(title));
      await tester.pumpAndSettle();
      expect(find.byType(FeedSpotPostPage), findsOneWidget);
      expect(find.byType(SpotDetailPage), findsNothing);

      await tester.tap(find.byType(SpotBackButton));
      await tester.pumpAndSettle();
      expect(find.byType(FeedSpotPostPage), findsNothing);
      expect(find.byType(page), findsOneWidget);

      await tester.tap(find.bySemanticsLabel(title));
      await tester.pumpAndSettle();
      await tester.tap(find.text(title).hitTestable());
      await tester.pumpAndSettle();
      expect(find.byType(SpotDetailPage), findsOneWidget);
      expect(find.byType(MapPage), findsOneWidget);
      expect(find.byType(page), findsNothing);
    });
  }

  testWidgets('favoris en erreur : un message et « Réessayer », pas un '
      'chargement sans fin', (tester) async {
    final favorites = FakeFavoriteRepository({garden.id})
      ..failure = const PermissionFailure();
    await pumpProfile(tester, favorites: favorites);

    await tester.tap(find.byTooltip('Favoris'));
    await tester.pumpAndSettle();
    expect(find.text('Impossible de charger les spots.'), findsOneWidget);
    expect(find.byType(CircularProgressIndicator), findsNothing);

    favorites.failure = null;
    await tester.tap(find.text('Réessayer'));
    await tester.pumpAndSettle();

    expect(find.bySemanticsLabel('Jardin secret'), findsOneWidget);
  });

  testWidgets('hors ligne, un spot jamais chargé n\'est pas dit supprimé', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await pumpProfile(
      tester,
      spots: FakeSpotRepository()..failure = const NetworkFailure(),
    );
    expect(
      find.text(
        'Tu es hors ligne, aucun de ces spots n’est enregistré sur ton appareil.',
      ),
      findsOneWidget,
    );

    await tester.tap(find.byTooltip('Favoris'));
    await tester.pumpAndSettle();

    expect(
      find.bySemanticsLabel(
        'Tu es hors ligne, ce spot n’est pas enregistré sur ton appareil',
      ),
      findsOneWidget,
    );
    expect(find.bySemanticsLabel('Spot indisponible'), findsNothing);
    handle.dispose();
  });

  testWidgets('sans spot publié : une invitation à en ajouter un', (
    tester,
  ) async {
    await pumpProfile(tester, spots: FakeSpotRepository());

    expect(find.textContaining('pas encore partagé de spot'), findsOneWidget);
  });

  testWidgets('Modifier le profil : pré-rempli, enregistre et revient', (
    tester,
  ) async {
    final profile = FakeProfileRepository();
    await pumpProfile(tester, profile: profile);

    await tester.tap(find.text('Modifier le profil'));
    await tester.pumpAndSettle();
    expect(find.byType(ProfileEditPage), findsOneWidget);
    final nameField = find.byType(TextFormField).first;
    expect(tester.widget<TextFormField>(nameField).controller?.text, 'Camille');

    await tester.enterText(nameField, 'Camille D.');
    await tester.tap(find.text('Enregistrer'));
    await tester.pumpAndSettle();

    expect(profile.saved?.displayName, 'Camille D.');
    expect(profile.saved?.bio, 'Amatrice de cafés');
    expect(find.byType(ProfileEditPage), findsNothing);
    expect(find.text('Profil enregistré'), findsOneWidget);
    expect(find.text('Camille D.'), findsOneWidget);
  });

  testWidgets('Réglages : le thème sombre s’applique et reste enregistré', (
    tester,
  ) async {
    final preferences = FakePreferencesRepository();
    await pumpProfile(tester, preferences: preferences);

    await tester.tap(find.byTooltip('Réglages'));
    await tester.pumpAndSettle();
    expect(find.byType(SettingsPage), findsOneWidget);

    await tester.tap(find.text('Sombre'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('English'));
    await tester.pumpAndSettle();

    final app = tester.widget<MaterialApp>(find.byType(MaterialApp));
    expect(app.themeMode, ThemeMode.dark);
    expect(
      preferences.stored,
      const AppPreferences(
        theme: ThemePreference.dark,
        language: LanguagePreference.english,
      ),
    );
  });

  testWidgets('le profil d’un autre : ses spots, sans réglages', (
    tester,
  ) async {
    final profile = FakeProfileRepository()
      ..others['author'] = const UserProfile(
        id: 'author',
        displayName: 'Léa',
        bio: 'Street art',
      );
    final container = await pumpProfile(tester, profile: profile);

    unawaitedPush(container, AppRoutes.userProfile('author'));
    await tester.pumpAndSettle();

    expect(find.text('Léa'), findsOneWidget);
    expect(find.bySemanticsLabel('Jardin secret'), findsOneWidget);
    // Mon profil reste dessous : on ne regarde que ce qui est touchable.
    expect(find.text('Modifier le profil').hitTestable(), findsNothing);

    await tester.tap(find.byTooltip('Fermer'));
    await tester.pumpAndSettle();
    expect(find.text('Léa'), findsNothing);
    expect(find.byType(ProfilePage), findsOneWidget);
  });

  testWidgets(
    'sur une fiche, toucher « par Nom » ouvre le profil de l’auteur',
    (tester) async {
      final container = await pumpProfile(tester);

      unawaitedPush(container, AppRoutes.spotDetail(garden.id));
      await tester.pumpAndSettle();
      await tester.tap(find.textContaining('par Camille').hitTestable());
      await tester.pumpAndSettle();

      // Ouvert par push : on cherche la page, l'URL de base ne change pas.
      expect(
        find.byWidgetPredicate(
          (w) => w is ProfilePage && w.userId == garden.authorId,
        ),
        findsOneWidget,
      );
    },
  );
}

// La page s'ouvre par-dessus ; on n'attend pas son résultat.
void unawaitedPush(ProviderContainer container, String location) {
  container.read(routerProvider).push<void>(location).ignore();
}
