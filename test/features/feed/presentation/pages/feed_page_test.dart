import 'dart:async';

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:spotshare/core/error/failure.dart';
import 'package:spotshare/core/providers/video_player_provider.dart';
import 'package:spotshare/core/router/app_router.dart';
import 'package:spotshare/features/feed/domain/entities/feed_zone.dart';
import 'package:spotshare/features/feed/presentation/pages/feed_page.dart';
import 'package:spotshare/features/feed/presentation/providers/feed_providers.dart';
import 'package:spotshare/features/feed/presentation/widgets/feed_category_chips.dart';
import 'package:spotshare/features/feed/presentation/widgets/feed_favorite_action.dart';
import 'package:spotshare/features/feed/presentation/widgets/feed_heart_burst.dart';
import 'package:spotshare/features/map/presentation/pages/map_page.dart';
import 'package:spotshare/features/map/presentation/providers/map_providers.dart';
import 'package:spotshare/features/profile/presentation/pages/profile_page.dart';
import 'package:spotshare/features/spot/domain/entities/geo_position.dart';
import 'package:spotshare/features/spot/domain/entities/spot_category.dart';
import 'package:spotshare/features/spot/domain/entities/spot_media.dart';
import 'package:spotshare/features/spot/presentation/pages/spot_detail_page.dart';
import 'package:spotshare/features/spot/presentation/pages/spot_reviews_page.dart';
import 'package:spotshare/features/spot/presentation/providers/spot_providers.dart';

import '../../../../helpers/fake_auth_repository.dart';
import '../../../../helpers/fake_favorite_repository.dart';
import '../../../../helpers/fake_location_picker.dart';
import '../../../../helpers/fake_location_repository.dart';
import '../../../../helpers/fake_review_repository.dart';
import '../../../../helpers/fake_spot_author_repository.dart';
import '../../../../helpers/fake_spot_repository.dart';
import '../../../../helpers/fake_video_player_controller.dart';
import '../../../../helpers/haptics.dart';
import '../../../../helpers/pump_app.dart';
import '../../../../helpers/spot_fixtures.dart';

void main() {
  final now = DateTime.now();
  // « Jardin » est le plus récent : il ouvre « Pour toi ».
  final garden = buildSpot(
    id: 'garden',
    title: 'Jardin des Plantes',
    category: SpotCategory.park,
    createdAt: now.subtract(const Duration(hours: 1)),
  );
  final cafe = buildSpot(
    id: 'cafe',
    createdAt: now.subtract(const Duration(days: 3)),
  );
  final videoSpot = buildSpot(
    id: 'video',
    title: 'Vue sur les toits',
    category: SpotCategory.viewpoint,
    createdAt: now.subtract(const Duration(minutes: 5)),
    media: const [
      SpotVideo(
        url: 'https://example.com/clip.mp4',
        thumbnailUrl: 'https://example.com/clip.jpg',
        duration: Duration(seconds: 12),
      ),
    ],
  );

  String currentPath(ProviderContainer container) => container
      .read(routerProvider)
      .routerDelegate
      .currentConfiguration
      .uri
      .path;

  Future<ProviderContainer> pumpFeed(
    WidgetTester tester, {
    FakeSpotRepository? spots,
    FakeFavoriteRepository? favorites,
    FakeLocationRepository? location,
    FakeVideoPlayerController? video,
    List<String>? preloaded,
    bool online = true,
  }) async {
    await tester.binding.setSurfaceSize(const Size(400, 900));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final authors = FakeSpotAuthorRepository();
    addTearDown(authors.dispose);
    final container = await pumpApp(
      tester,
      spots:
          spots ?? FakeSpotRepository(recent: [cafe, garden], nearby: [cafe]),
      favorites: favorites,
      location: location,
      auth: FakeAuthRepository(FakeAuthRepository.user),
      online: online,
      overrides: [
        reviewRepositoryProvider.overrideWithValue(FakeReviewRepository()),
        spotAuthorRepositoryProvider.overrideWithValue(authors),
        videoControllerFactoryProvider.overrideWithValue(
          (_) => video ?? FakeVideoPlayerController(),
        ),
        // Pas de téléchargement en test : on note les images demandées.
        feedPhotoPreloaderProvider.overrideWithValue(
          (_, url) => preloaded?.add(url),
        ),
      ],
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Flux'));
    await tester.pumpAndSettle();
    return container;
  }

  Future<void> doubleTapMedia(WidgetTester tester) async {
    final center = tester.getCenter(find.byType(FeedPage));
    await tester.tapAt(center);
    await tester.pump(kDoubleTapMinTime);
    await tester.tapAt(center);
    await tester.pump();
  }

  testWidgets(
    'l’onglet Flux ouvre le feed, le spot le mieux classé en premier',
    (tester) async {
      final container = await pumpFeed(tester);

      expect(currentPath(container), AppRoutes.feed);
      expect(find.text('Jardin des Plantes').hitTestable(), findsOneWidget);
      expect(find.text('Café du coin').hitTestable(), findsNothing);
    },
  );

  testWidgets('glisser vers le haut passe au spot suivant', (tester) async {
    final container = await pumpFeed(tester);

    await tester.fling(find.byType(FeedPage), const Offset(0, -600), 2000);
    await tester.pumpAndSettle();

    expect(find.text('Café du coin').hitTestable(), findsOneWidget);
    expect(container.read(feedActiveIndexProvider), 1);
  });

  testWidgets(
    'télécharge à l’avance les images du spot affiché et des suivants',
    (tester) async {
      final preloaded = <String>[];
      final spots = [
        for (var i = 0; i < 6; i++)
          buildSpot(
            id: 's$i',
            title: 'Spot $i',
            createdAt: now.subtract(Duration(hours: i)),
            media: [
              SpotPhoto(url: 'https://example.com/s$i-1.jpg'),
              SpotPhoto(url: 'https://example.com/s$i-2.jpg'),
            ],
          ),
      ];
      await pumpFeed(
        tester,
        spots: FakeSpotRepository(recent: spots),
        preloaded: preloaded,
      );

      expect(preloaded, [
        'https://example.com/s0-2.jpg',
        'https://example.com/s1-1.jpg',
        'https://example.com/s2-1.jpg',
        'https://example.com/s3-1.jpg',
      ]);

      await tester.fling(find.byType(FeedPage), const Offset(0, -600), 2000);
      await tester.pumpAndSettle();

      // Seules les nouvelles images sont demandées.
      expect(preloaded.skip(4), [
        'https://example.com/s1-2.jpg',
        'https://example.com/s4-1.jpg',
      ]);
    },
  );

  for (final (online, message) in [
    (true, 'Merci, ton avis est publié !'),
    (false, 'Avis enregistré. Il sera publié au retour du réseau.'),
  ]) {
    testWidgets('noter depuis le feed annonce « $message »', (tester) async {
      await pumpFeed(
        tester,
        spots: FakeSpotRepository(recent: [garden], spot: garden),
        online: online,
      );

      await tester.tap(find.byTooltip('Noter').hitTestable());
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Donner 4 étoiles'));
      await tester.pumpAndSettle();
      final haptics = recordHaptics(tester);
      await tester.tap(find.text('Publier mon avis'));
      await tester.pumpAndSettle();

      expect(find.text(message), findsOneWidget);
      expect(haptics, contains('HapticFeedbackType.mediumImpact'));
    });
  }

  testWidgets('les icônes de la barre d’état foncent en allant au profil', (
    tester,
  ) async {
    await pumpFeed(tester);
    expect(SystemChrome.latestStyle, SystemUiOverlayStyle.light);

    await tester.tap(find.byTooltip('Profil'));
    await tester.pumpAndSettle();

    expect(SystemChrome.latestStyle, SystemUiOverlayStyle.dark);
  });

  testWidgets('l’onglet Carte revient à la carte', (tester) async {
    final container = await pumpFeed(tester);

    await tester.tap(find.byTooltip('Carte'));
    await tester.pumpAndSettle();

    expect(currentPath(container), AppRoutes.home);
    expect(find.byType(FeedPage), findsNothing);
    expect(find.byType(MapPage), findsOneWidget);
  });

  testWidgets(
    'le double-tap met le spot en favori et fait apparaître un cœur',
    (tester) async {
      final favorites = FakeFavoriteRepository();
      final haptics = recordHaptics(tester);
      await pumpFeed(tester, favorites: favorites);

      await doubleTapMedia(tester);

      expect(find.byType(FeedHeartBurst), findsOneWidget);
      expect(haptics, contains('HapticFeedbackType.mediumImpact'));
      await tester.pumpAndSettle();
      expect(favorites.writes, [(spotId: 'garden', favorite: true)]);
    },
  );

  testWidgets('le double-tap ne retire jamais un favori', (tester) async {
    final favorites = FakeFavoriteRepository({'garden'});
    await pumpFeed(tester, favorites: favorites);

    await doubleTapMedia(tester);
    await tester.pumpAndSettle();

    expect(favorites.writes, isEmpty);
  });

  testWidgets('le cœur de la colonne ajoute puis retire le favori', (
    tester,
  ) async {
    final favorites = FakeFavoriteRepository();
    await pumpFeed(tester, favorites: favorites);

    await tester.tap(find.byTooltip('Ajouter aux favoris').hitTestable());
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Retirer des favoris').hitTestable());
    await tester.pumpAndSettle();

    expect(favorites.writes, [
      (spotId: 'garden', favorite: true),
      (spotId: 'garden', favorite: false),
    ]);
  });

  testWidgets('sans réponse du serveur, le cœur est rouge, le compteur bouge '
      'et le bouton reste actif', (tester) async {
    final favorites = FakeFavoriteRepository()..gate = Completer<void>();
    await pumpFeed(tester, favorites: favorites);
    final action = find.byType(FeedFavoriteAction).hitTestable();
    Finder count(String value) =>
        find.descendant(of: action, matching: find.text(value));
    expect(count('0'), findsOneWidget);

    await tester.tap(find.byTooltip('Ajouter aux favoris').hitTestable());
    await tester.pumpAndSettle();

    final button = tester.widget<IconButton>(
      find.descendant(of: action, matching: find.byType(IconButton)),
    );
    expect(button.onPressed, isNotNull);
    expect(count('1'), findsOneWidget);

    await tester.tap(find.byTooltip('Retirer des favoris').hitTestable());
    await tester.pumpAndSettle();

    expect(count('0'), findsOneWidget);
    favorites.gate!.complete();
    await tester.pumpAndSettle();
  });

  testWidgets('la fiche s’ouvre sur la carte, puis on retrouve la même carte '
      'du feed', (tester) async {
    final container = await pumpFeed(tester);
    await tester.fling(find.byType(FeedPage), const Offset(0, -600), 2000);
    await tester.pumpAndSettle();

    await tester.tap(find.text('Café du coin').hitTestable());
    await tester.pumpAndSettle();

    // La fiche est transparente : dessous, la carte et plus le feed.
    expect(find.byType(SpotDetailPage), findsOneWidget);
    expect(find.byType(MapPage), findsOneWidget);
    expect(find.byType(FeedPage), findsNothing);

    container.read(routerProvider).pop();
    await tester.pumpAndSettle();

    expect(currentPath(container), AppRoutes.feed);
    expect(find.byType(SpotDetailPage), findsNothing);
    expect(find.text('Café du coin').hitTestable(), findsOneWidget);
  });

  testWidgets(
    'toucher la description la déplie sur place, sans ouvrir la fiche',
    (tester) async {
      final longText = List.filled(
        10,
        'Une très longue description.',
      ).join(' ');
      final spot = buildSpot(id: 'long', title: 'Long', description: longText);
      await pumpFeed(tester, spots: FakeSpotRepository(recent: [spot]));
      Text description() => tester.widget<Text>(find.text(longText));
      expect(description().maxLines, 2);

      await tester.tap(find.text(longText).hitTestable());
      await tester.pumpAndSettle();

      expect(description().maxLines, isNull);
      expect(find.byType(SpotDetailPage), findsNothing);

      await tester.tap(find.text(longText).hitTestable());
      await tester.pumpAndSettle();
      expect(description().maxLines, 2);
    },
  );

  testWidgets('les avis montent du bas, en feuille par-dessus le feed', (
    tester,
  ) async {
    await pumpFeed(tester);

    await tester.tap(find.byTooltip('Voir les avis').hitTestable());
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    final midway = tester.getTopLeft(find.byType(SpotReviewsPage)).dy;
    await tester.pumpAndSettle();

    expect(midway, greaterThan(0));
    expect(tester.getTopLeft(find.byType(SpotReviewsPage)).dy, 0);
    expect(find.byType(FeedPage), findsOneWidget);
  });

  testWidgets('le nom de l’auteur s’affiche et ouvre son profil', (
    tester,
  ) async {
    await pumpFeed(tester);

    await tester.tap(find.text('Camille').hitTestable());
    await tester.pumpAndSettle();

    expect(
      find.byWidgetPredicate(
        (widget) => widget is ProfilePage && widget.userId == garden.authorId,
      ),
      findsOneWidget,
    );
  });

  group('vidéo', () {
    // Créé dans le test (pas dans setUp) : son initialisation suit l'horloge simulée de testWidgets.
    late FakeVideoPlayerController video;

    Future<ProviderContainer> pumpVideo(WidgetTester tester) {
      video = FakeVideoPlayerController();
      return pumpFeed(
        tester,
        spots: FakeSpotRepository(recent: [videoSpot, cafe]),
        video: video,
      );
    }

    testWidgets('démarre seule, sans le son et en boucle', (tester) async {
      await pumpVideo(tester);

      video.completeInitialization();
      await tester.pumpAndSettle();

      expect(video.value.isPlaying, isTrue);
      expect(video.value.volume, 0);
      expect(video.value.isLooping, isTrue);
    });

    testWidgets('le bouton son rétablit le son', (tester) async {
      await pumpVideo(tester);
      video.completeInitialization();
      await tester.pumpAndSettle();

      await tester.tap(find.byTooltip('Activer le son').hitTestable());
      await tester.pumpAndSettle();

      expect(video.value.volume, 1);
    });

    testWidgets('se met en pause quand la fiche s’ouvre par-dessus', (
      tester,
    ) async {
      await pumpVideo(tester);
      video.completeInitialization();
      await tester.pumpAndSettle();

      await tester.tap(find.text('Vue sur les toits').hitTestable());
      await tester.pumpAndSettle();

      expect(video.value.isPlaying, isFalse);
    });

    testWidgets('se met en pause quand on passe au spot suivant', (
      tester,
    ) async {
      await pumpVideo(tester);
      video.completeInitialization();
      await tester.pumpAndSettle();

      await tester.fling(find.byType(FeedPage), const Offset(0, -600), 2000);
      await tester.pumpAndSettle();

      expect(video.value.isPlaying, isFalse);
    });
  });

  testWidgets('le filtre de catégorie ne garde que les parcs', (tester) async {
    final container = await pumpFeed(
      tester,
      spots: FakeSpotRepository(recent: [cafe, garden]),
    );
    // La carte affiche aussi « Parc » (catégorie du spot) : viser la pastille.
    final parkChip = find.descendant(
      of: find.byType(FeedCategoryChips),
      matching: find.text('Parc'),
    );

    // Les pastilles défilent à l'horizontale : amener « Parc » à l'écran.
    await tester.scrollUntilVisible(
      parkChip,
      200,
      scrollable: find.descendant(
        of: find.byType(FeedCategoryChips),
        matching: find.byType(Scrollable),
      ),
    );
    await tester.ensureVisible(parkChip);
    await tester.pumpAndSettle();
    await tester.tap(parkChip);
    await tester.pumpAndSettle();

    expect(container.read(feedCategoryProvider), SpotCategory.park);
    expect(find.byType(SpotDetailPage), findsNothing);
    expect(find.text('Jardin des Plantes').hitTestable(), findsOneWidget);
    await tester.fling(find.byType(FeedPage), const Offset(0, -600), 2000);
    await tester.pumpAndSettle();
    // Un seul parc : le flux ne défile pas jusqu'au café.
    expect(find.text('Café du coin'), findsNothing);
    expect(container.read(feedActiveIndexProvider), 0);
  });

  testWidgets('un flux vide invite à ajouter le premier spot', (tester) async {
    await pumpFeed(tester, spots: FakeSpotRepository());

    expect(
      find.text('Aucun spot pour l’instant. Ajoute le premier !'),
      findsOneWidget,
    );
  });

  testWidgets(
    'hors ligne et rien d\'enregistré : le dit, sans parler de flux vide',
    (tester) async {
      await pumpFeed(
        tester,
        spots: FakeSpotRepository()..failure = const NetworkFailure(),
      );

      expect(
        find.text(
          'Tu es hors ligne, aucun de ces spots n’est enregistré sur ton appareil.',
        ),
        findsOneWidget,
      );
    },
  );

  group('À proximité', () {
    testWidgets('cherche autour de ma position, sur 2 km par défaut', (
      tester,
    ) async {
      final spots = FakeSpotRepository(recent: [garden], nearby: [cafe]);
      await pumpFeed(tester, spots: spots);

      await tester.tap(find.text('À proximité'));
      await tester.pumpAndSettle();

      expect(find.text('Autour de moi · 2 km'), findsOneWidget);
      expect(find.text('Café du coin').hitTestable(), findsOneWidget);
      expect(spots.requestedNearbyCenters.last, FakeLocationRepository.paris);
    });

    testWidgets('un point choisi sur la carte devient le centre de la zone', (
      tester,
    ) async {
      final spots = FakeSpotRepository(recent: [garden], nearby: [cafe]);
      await pumpFeed(tester, spots: spots);
      await tester.tap(find.text('À proximité'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Autour de moi · 2 km'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Point choisi'));
      await tester.pumpAndSettle();
      const lyon = GeoPosition(latitude: 45.764, longitude: 4.8357);
      tester
          .widget<FakeLocationPicker>(find.byType(FakeLocationPicker))
          .onMoved(lyon);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Voir les spots'));
      await tester.pumpAndSettle();

      expect(find.text('Point choisi · 2 km'), findsOneWidget);
      expect(spots.requestedNearbyCenters.last, lyon);
    });

    testWidgets(
      'sans position : Choisir un point ouvre le réglage de la zone',
      (tester) async {
        final container = await pumpFeed(
          tester,
          location: FakeLocationRepository()
            ..failure = const LocationDeniedFailure(),
        );

        await tester.tap(find.text('À proximité'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Choisir un point sur la carte'));
        await tester.pumpAndSettle();

        expect(find.byType(FakeLocationPicker), findsOneWidget);
        expect(
          container.read(feedZoneProvider).center,
          const ChosenPlace(defaultMapCenter),
        );
      },
    );
  });
}
