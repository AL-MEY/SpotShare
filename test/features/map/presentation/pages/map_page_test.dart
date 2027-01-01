import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:spotshare/core/error/failure.dart';
import 'package:spotshare/core/router/app_router.dart';
import 'package:spotshare/core/router/spot_media_transition.dart';
import 'package:spotshare/features/feed/presentation/pages/feed_page.dart';
import 'package:spotshare/features/map/presentation/providers/map_providers.dart';
import 'package:spotshare/features/map/presentation/widgets/cluster_pin.dart';
import 'package:spotshare/features/map/presentation/widgets/map_overlay_fade.dart';
import 'package:spotshare/features/map/presentation/widgets/map_search_bar.dart';
import 'package:spotshare/features/map/presentation/widgets/nearby_spots_panel.dart';
import 'package:spotshare/features/map/presentation/widgets/place_spot_tile.dart';
import 'package:spotshare/features/map/presentation/widgets/place_spots_sheet.dart';
import 'package:spotshare/features/map/presentation/widgets/spot_card.dart';
import 'package:spotshare/features/map/presentation/widgets/spot_carousel.dart';
import 'package:spotshare/features/map/presentation/widgets/spot_pin.dart';
import 'package:spotshare/features/map/presentation/widgets/spot_pin_label.dart';
import 'package:spotshare/features/profile/presentation/pages/profile_page.dart';
import 'package:spotshare/features/spot/domain/entities/geo_position.dart';
import 'package:spotshare/features/spot/domain/entities/spot_category.dart';
import 'package:spotshare/features/spot/presentation/pages/spot_detail_page.dart';
import 'package:spotshare/features/spot/presentation/providers/spot_providers.dart';
import 'package:spotshare/features/spot_editor/presentation/pages/spot_editor_page.dart';

import '../../../../helpers/fake_auth_repository.dart';
import '../../../../helpers/fake_location_repository.dart';
import '../../../../helpers/fake_review_repository.dart';
import '../../../../helpers/fake_spot_author_repository.dart';
import '../../../../helpers/fake_spot_map.dart';
import '../../../../helpers/fake_spot_repository.dart';
import '../../../../helpers/haptics.dart';
import '../../../../helpers/pump_app.dart';
import '../../../../helpers/spot_fixtures.dart';

void main() {
  final cafe = buildSpot(
    id: 'a',
    location: const GeoPosition(latitude: 48.8576, longitude: 2.3522),
    averageRating: 4.6,
    ratingCount: 28,
  );
  final park = buildSpot(
    id: 'b',
    title: 'Jardin des Plantes',
    category: SpotCategory.park,
    location: const GeoPosition(latitude: 48.8616, longitude: 2.3522),
    media: const [],
  );

  Future<({FakeMapCamera camera, ProviderContainer container})> pumpMap(
    WidgetTester tester, {
    FakeSpotRepository? spots,
    FakeLocationRepository? location,
    Size size = const Size(400, 900),
  }) async {
    await tester.binding.setSurfaceSize(size);
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final authors = FakeSpotAuthorRepository();
    addTearDown(authors.dispose);
    final container = await pumpApp(
      tester,
      spots: spots ?? FakeSpotRepository(nearby: [cafe, park]),
      location: location,
      auth: FakeAuthRepository(FakeAuthRepository.user),
      overrides: [
        reviewRepositoryProvider.overrideWithValue(FakeReviewRepository()),
        spotAuthorRepositoryProvider.overrideWithValue(authors),
      ],
    );
    await tester.pumpAndSettle();
    final camera = FakeMapCamera();
    container.read(mapCameraProvider.notifier).attach(camera);
    return (camera: camera, container: container);
  }

  String currentPath(ProviderContainer container) => container
      .read(routerProvider)
      .routerDelegate
      .currentConfiguration
      .uri
      .path;

  int? carouselPage(WidgetTester tester) =>
      tester.widget<PageView>(find.byType(PageView)).controller!.page?.round();

  testWidgets('affiche le nombre de spots, leurs cartes et leurs marqueurs', (
    tester,
  ) async {
    await pumpMap(tester);

    expect(find.text('2 spots autour de toi'), findsOneWidget);
    expect(find.byType(SpotCarousel), findsOneWidget);
    expect(find.byType(SpotCard), findsNWidgets(2));
    expect(find.text('Café · 110 m'), findsOneWidget);
    expect(find.text('Parc · 560 m'), findsOneWidget);
    expect(find.text('4,6'), findsOneWidget);
    expect(find.text('· 28 avis'), findsOneWidget);
    expect(find.text('Pas encore d’avis'), findsOneWidget);
    expect(find.byType(SpotPin), findsNWidgets(2));
  });

  testWidgets('une pastille de catégorie filtre les cartes et les marqueurs', (
    tester,
  ) async {
    await pumpMap(tester);

    await tester.tap(find.text('Café'));
    await tester.pumpAndSettle();

    expect(find.text('1 spot autour de toi'), findsOneWidget);
    expect(find.text('Jardin des Plantes'), findsNothing);
    expect(find.byType(SpotPin), findsOneWidget);
  });

  testWidgets('la recherche filtre, puis signale qu’aucun spot ne correspond', (
    tester,
  ) async {
    await pumpMap(tester);

    await tester.enterText(find.byType(TextField), 'jardin');
    await tester.pumpAndSettle();
    expect(find.byType(SpotCard), findsOneWidget);
    expect(find.text('Jardin des Plantes'), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'introuvable');
    await tester.pumpAndSettle();
    expect(find.text('Aucun spot autour de toi'), findsOneWidget);
    expect(
      find.text('Aucun spot ne correspond à ta recherche.'),
      findsOneWidget,
    );
    expect(find.byType(SpotCard), findsNothing);
  });

  testWidgets('la croix vide la recherche, ferme le clavier et disparaît', (
    tester,
  ) async {
    await pumpMap(tester);
    expect(find.byTooltip('Effacer la recherche'), findsNothing);

    await tester.enterText(find.byType(TextField), 'jardin');
    await tester.pumpAndSettle();
    expect(tester.testTextInput.isVisible, isTrue);

    await tester.tap(find.byTooltip('Effacer la recherche'));
    await tester.pumpAndSettle();

    final field = tester.widget<EditableText>(find.byType(EditableText));
    expect(field.controller.text, isEmpty);
    expect(field.focusNode.hasFocus, isFalse);
    expect(tester.testTextInput.isVisible, isFalse);
    expect(find.text('2 spots autour de toi'), findsOneWidget);
    expect(find.byTooltip('Effacer la recherche'), findsNothing);
  });

  testWidgets(
    'toucher un marqueur le sélectionne, recentre la carte et fait défiler les cartes',
    (tester) async {
      final (:camera, :container) = await pumpMap(tester);
      final haptics = recordHaptics(tester);
      expect(carouselPage(tester), 0);

      await tester.tap(find.bySemanticsLabel('Jardin des Plantes, Parc'));
      await tester.pumpAndSettle();

      expect(haptics, ['HapticFeedbackType.selectionClick']);
      expect(camera.moves.single.target, park.location);
      expect(container.read(selectedSpotIdProvider), 'b');
      expect(carouselPage(tester), 1);
    },
  );

  testWidgets('le marqueur sélectionné affiche le titre du spot à côté', (
    tester,
  ) async {
    await pumpMap(tester);
    expect(find.byType(SpotPinLabel), findsNothing);

    await tester.tap(find.bySemanticsLabel('Jardin des Plantes, Parc'));
    await tester.pumpAndSettle();

    expect(
      find.descendant(
        of: find.byType(SpotPinLabel),
        matching: find.text('Jardin des Plantes'),
      ),
      findsOneWidget,
    );
    final pins = tester.widgetList<SpotPin>(find.byType(SpotPin));
    expect(pins.where((pin) => pin.selected).single.spot, park);
  });

  testWidgets(
    'faire glisser les cartes sélectionne le spot et y amène la carte',
    (tester) async {
      final (:camera, :container) = await pumpMap(tester);
      final haptics = recordHaptics(tester);

      await tester.drag(find.byType(PageView), const Offset(-300, 0));
      await tester.pumpAndSettle();

      expect(haptics, ['HapticFeedbackType.selectionClick']);
      expect(carouselPage(tester), 1);
      expect(container.read(selectedSpotIdProvider), 'b');
      expect(camera.moves.single.target, park.location);
      expect(camera.moves.single.framing, MapFraming.visibleArea);
    },
  );

  testWidgets('des spots proches forment un groupe qui zoome au tap', (
    tester,
  ) async {
    // À une trentaine de mètres à l’est du café : regroupé au zoom de départ, séparable en zoomant.
    final neighbour = buildSpot(
      id: 'c',
      title: 'Bar voisin',
      location: GeoPosition(
        latitude: cafe.location.latitude,
        longitude: cafe.location.longitude + 0.00045,
      ),
    );
    final (:camera, container: _) = await pumpMap(
      tester,
      spots: FakeSpotRepository(nearby: [cafe, neighbour]),
    );

    expect(find.byType(SpotPin), findsNothing);
    expect(find.bySemanticsLabel('2 spots regroupés'), findsOneWidget);

    await tester.tap(find.byType(ClusterPin));
    await tester.pump();

    expect(find.byType(PlaceSpotsSheet), findsNothing);
    expect(camera.moves.single.zoom, greaterThan(initialMapZoom));
  });

  group('plusieurs spots au même endroit', () {
    final older = buildSpot(
      id: 'c',
      title: 'Bar voisin',
      location: cafe.location,
      createdAt: DateTime(2026),
      favoriteCount: 12,
    );
    final newer = buildSpot(
      id: 'd',
      title: 'Librairie du coin',
      location: cafe.location,
      createdAt: DateTime(2026, 12),
      favoriteCount: 1,
    );

    Future<FakeMapCamera> openList(WidgetTester tester) async {
      final (:camera, container: _) = await pumpMap(
        tester,
        spots: FakeSpotRepository(nearby: [older, newer]),
      );
      await tester.tap(find.byType(ClusterPin));
      await tester.pumpAndSettle();
      return camera;
    }

    List<String> listedTitles(WidgetTester tester) => [
      for (final tile in tester.widgetList<PlaceSpotTile>(
        find.byType(PlaceSpotTile),
      ))
        tile.spot.title,
    ];

    testWidgets('toucher le groupe ouvre leur liste, sans zoomer', (
      tester,
    ) async {
      final camera = await openList(tester);

      expect(camera.moves, isEmpty);
      expect(find.text('2 spots à cet endroit'), findsOneWidget);
      // Plus récents d'abord.
      expect(listedTitles(tester), ['Librairie du coin', 'Bar voisin']);
      // Peu de spots : pas de recherche.
      expect(find.text('Rechercher dans ces spots'), findsNothing);
    });

    testWidgets('« Plus aimés » trie par nombre de favoris', (tester) async {
      await openList(tester);

      await tester.tap(find.text('Plus aimés'));
      await tester.pumpAndSettle();

      expect(listedTitles(tester), ['Bar voisin', 'Librairie du coin']);
      expect(find.bySemanticsLabel(RegExp('12 favoris')), findsOneWidget);
    });

    testWidgets('choisir un spot ferme la liste et ouvre sa fiche', (
      tester,
    ) async {
      await openList(tester);

      await tester.tap(find.text('Bar voisin').last);
      await tester.pumpAndSettle();

      expect(find.byType(PlaceSpotsSheet), findsNothing);
      expect(find.byType(SpotDetailPage), findsOneWidget);
    });

    testWidgets('au-delà de quelques spots, une recherche filtre la liste', (
      tester,
    ) async {
      final crowd = [
        for (var i = 0; i < PlaceSpotsSheet.searchThreshold; i++)
          buildSpot(
            id: 'p$i',
            title: i == 0 ? 'Galerie Nord' : 'Atelier $i',
            location: cafe.location,
          ),
      ];
      await pumpMap(tester, spots: FakeSpotRepository(nearby: crowd));
      await tester.tap(find.byType(ClusterPin));
      await tester.pumpAndSettle();

      await tester.enterText(
        find.descendant(
          of: find.byType(PlaceSpotsSheet),
          matching: find.byType(TextField),
        ),
        'galerie',
      );
      await tester.pumpAndSettle();

      expect(listedTitles(tester), ['Galerie Nord']);
    });
  });

  testWidgets('toucher une carte ouvre la fiche, avec le Hero de la vignette', (
    tester,
  ) async {
    await pumpMap(tester);

    expect(
      find.descendant(
        of: find.byType(SpotCard),
        matching: find.byWidgetPredicate(
          (w) => w is Hero && w.tag == spotMediaHeroTag('a', 0),
        ),
      ),
      findsOneWidget,
    );

    await tester.tap(find.text('Café du coin'));
    await tester.pumpAndSettle();

    expect(find.byType(SpotDetailPage), findsOneWidget);
  });

  testWidgets(
    'les commandes de l’accueil s’effacent sous la fiche et reviennent après',
    (tester) async {
      final (camera: _, :container) = await pumpMap(tester);
      Iterable<IgnorePointer> blockers() => tester.widgetList<IgnorePointer>(
        find.descendant(
          of: find.byType(MapOverlayFade, skipOffstage: false),
          matching: find.byWidgetPredicate(
            (w) => w is IgnorePointer && w.child is FadeTransition,
            skipOffstage: false,
          ),
        ),
      );
      Iterable<FadeTransition> fades() =>
          blockers().map((b) => b.child! as FadeTransition);
      expect(blockers(), hasLength(2));
      expect(fades().every((f) => f.opacity.value == 1), isTrue);

      unawaited(container.read(routerProvider).push(AppRoutes.spotDetail('a')));
      await tester.pumpAndSettle();

      expect(fades(), isNotEmpty);
      expect(fades().every((f) => f.opacity.value == 0), isTrue);
      expect(blockers().any((b) => b.ignoring), isTrue);

      container.read(routerProvider).pop();
      await tester.pumpAndSettle();

      expect(currentPath(container), AppRoutes.home);
      expect(fades().every((f) => f.opacity.value == 1), isTrue);
      expect(blockers().any((b) => b.ignoring), isFalse);
    },
  );

  testWidgets(
    'fiche ouverte : le spot est sélectionné et placé dans le haut, puis recentré à la fermeture',
    (tester) async {
      final (:camera, :container) = await pumpMap(tester);

      container.read(spotFocusProvider.notifier).focus(park);
      await tester.pumpAndSettle();

      expect(container.read(spotFocusProvider), 'b');
      expect(container.read(selectedSpotIdProvider), 'b');
      expect(carouselPage(tester), 1);
      expect(camera.moves.single.target, park.location);
      expect(camera.moves.single.framing, MapFraming.top);

      container.read(spotFocusProvider.notifier).release();
      await tester.pumpAndSettle();

      expect(container.read(spotFocusProvider), isNull);
      expect(container.read(selectedSpotIdProvider), 'b');
      expect(camera.moves.last.target, park.location);
      expect(camera.moves.last.framing, MapFraming.visibleArea);
    },
  );

  testWidgets('localisation refusée : bandeau, centre de repli, Réessayer', (
    tester,
  ) async {
    final location = FakeLocationRepository(
      failure: const LocationDeniedFailure(),
    );
    final spots = FakeSpotRepository(nearby: [cafe]);
    await pumpMap(tester, spots: spots, location: location);

    expect(find.textContaining('Autorise la localisation'), findsOneWidget);
    expect(spots.requestedNearbyCenters, [defaultMapCenter]);

    location.failure = null;
    await tester.tap(find.text('Réessayer'));
    await tester.pumpAndSettle();

    expect(find.textContaining('Autorise la localisation'), findsNothing);
    expect(spots.requestedNearbyCenters.last, FakeLocationRepository.paris);
  });

  testWidgets('sans position, les cartes n’affichent pas de distance', (
    tester,
  ) async {
    await pumpMap(
      tester,
      spots: FakeSpotRepository(nearby: [cafe]),
      location: FakeLocationRepository(failure: const LocationDeniedFailure()),
    );

    expect(find.byType(SpotCard), findsOneWidget);
    expect(find.text('Café'), findsNWidgets(2));
    expect(find.textContaining(RegExp(r'\d m$')), findsNothing);
  });

  testWidgets(
    'carte déplacée : le compteur parle de la zone, Recentrer y revient',
    (tester) async {
      final (camera: _, :container) = await pumpMap(tester);

      container
          .read(movedSearchAreaProvider.notifier)
          .follow(
            const GeoPosition(latitude: 45.7640, longitude: 4.8357),
            zoom: 16,
          );
      await tester.pumpAndSettle();
      expect(find.text('2 spots dans cette zone'), findsOneWidget);

      await tester.tap(find.byTooltip('Recentrer sur ma position'));
      await tester.pumpAndSettle();
      expect(find.text('2 spots autour de toi'), findsOneWidget);
    },
  );

  testWidgets('erreur de chargement : message et Réessayer', (tester) async {
    final spots = FakeSpotRepository(nearby: [cafe])
      ..failure = const NetworkFailure();
    await pumpMap(tester, spots: spots);

    expect(find.text('Pas de connexion'), findsOneWidget);
    expect(
      find.text(
        'Tu es hors ligne, aucun spot de cette zone n’est enregistré sur ton appareil.',
      ),
      findsOneWidget,
    );
    expect(find.byType(SpotCard), findsNothing);

    spots.failure = null;
    await tester.tap(find.text('Réessayer'));
    await tester.pumpAndSettle();

    expect(find.text('Café du coin'), findsOneWidget);
  });

  testWidgets('sans spot, invite à ajouter le premier', (tester) async {
    await pumpMap(tester, spots: FakeSpotRepository());

    expect(find.text('Aucun spot autour de toi'), findsOneWidget);
    expect(
      find.text('Aucun spot par ici pour l’instant. Ajoute le premier !'),
      findsOneWidget,
    );
    expect(find.byType(SpotCard), findsNothing);
  });

  testWidgets(
    'écran large : les cartes passent en colonne à côté de la carte',
    (tester) async {
      await pumpMap(tester, size: const Size(1100, 800));

      expect(find.byType(NearbySpotsPanel), findsOneWidget);
      expect(find.byType(SpotCarousel), findsNothing);
      expect(
        find.descendant(
          of: find.byType(NearbySpotsPanel),
          matching: find.byType(SpotCard),
        ),
        findsNWidgets(2),
      );
      expect(find.text('Café du coin'), findsOneWidget);
      expect(find.byTooltip('Ajouter un spot'), findsOneWidget);
    },
  );

  testWidgets('le bouton 2D / 3D bascule la vue et change de libellé', (
    tester,
  ) async {
    final (:camera, container: _) = await pumpMap(tester);

    expect(find.text('2D'), findsOneWidget);
    await tester.tap(find.byTooltip('Passer en vue 2D'));
    await tester.pumpAndSettle();

    expect(camera.tilts, [false]);
    expect(find.text('3D'), findsOneWidget);
    expect(find.byTooltip('Passer en vue 3D'), findsOneWidget);
  });

  testWidgets('Recentrer ramène la carte sur la position', (tester) async {
    final (:camera, container: _) = await pumpMap(tester);

    await tester.tap(find.byTooltip('Recentrer sur ma position'));
    await tester.pump();

    expect(camera.moves.single.target, FakeLocationRepository.paris);
  });

  testWidgets('le bouton + ouvre le formulaire de création', (tester) async {
    await pumpMap(tester);

    await tester.tap(find.byTooltip('Ajouter un spot'));
    await tester.pumpAndSettle();

    expect(find.byType(SpotEditorPage), findsOneWidget);
  });

  testWidgets('Flux ouvre le feed', (tester) async {
    final (:container, camera: _) = await pumpMap(tester);

    await tester.tap(find.byTooltip('Flux'));
    await tester.pumpAndSettle();

    expect(currentPath(container), AppRoutes.feed);
    expect(find.byType(FeedPage), findsOneWidget);
  });

  testWidgets('le texte de la recherche est centré dans sa barre', (
    tester,
  ) async {
    await pumpMap(tester);

    final bar = tester.getRect(find.byType(MapSearchBar));
    final text = tester.getRect(
      find.descendant(
        of: find.byType(MapSearchBar),
        matching: find.byType(EditableText),
      ),
    );

    expect(text.center.dy, closeTo(bar.center.dy, 0.5));
  });

  testWidgets('Mon profil est dans la barre du bas, plus dans la recherche', (
    tester,
  ) async {
    await pumpMap(tester);

    expect(
      find.descendant(
        of: find.byType(MapSearchBar),
        matching: find.byTooltip('Profil'),
      ),
      findsNothing,
    );
    await tester.tap(find.byTooltip('Profil'));
    await tester.pumpAndSettle();

    expect(find.byType(ProfilePage), findsOneWidget);
  });
}
