import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:spotshare/core/error/failure.dart';
import 'package:spotshare/core/router/spot_media_transition.dart';
import 'package:spotshare/features/map/presentation/pages/map_page.dart';
import 'package:spotshare/features/map/presentation/providers/map_providers.dart';
import 'package:spotshare/features/map/presentation/widgets/cluster_pin.dart';
import 'package:spotshare/features/map/presentation/widgets/nearby_spot_tile.dart';
import 'package:spotshare/features/map/presentation/widgets/nearby_spots_panel.dart';
import 'package:spotshare/features/map/presentation/widgets/nearby_spots_sheet.dart';
import 'package:spotshare/features/map/presentation/widgets/spot_pin.dart';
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
import '../../../../helpers/pump_app.dart';
import '../../../../helpers/spot_fixtures.dart';

void main() {
  // À ~110 m et ~560 m au nord de la position simulée (Paris).
  final cafe = buildSpot(
    id: 'a',
    location: const GeoPosition(latitude: 48.8576, longitude: 2.3522),
  );
  final park = buildSpot(
    id: 'b',
    title: 'Jardin des Plantes',
    category: SpotCategory.park,
    location: const GeoPosition(latitude: 48.8616, longitude: 2.3522),
    media: const [],
  );

  Future<FakeMapCamera> pumpMap(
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
    return camera;
  }

  testWidgets('affiche le nombre de spots, leur distance et leurs marqueurs', (
    tester,
  ) async {
    await pumpMap(tester);

    expect(find.text('2 spots autour de toi'), findsOneWidget);
    expect(find.text('Café · 110 m'), findsOneWidget);
    expect(find.text('Parc · 560 m'), findsOneWidget);
    expect(find.byType(SpotPin), findsNWidgets(2));
  });

  testWidgets('une pastille de catégorie filtre la liste et les marqueurs', (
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
    expect(find.byType(NearbySpotTile), findsOneWidget);
    expect(find.text('Jardin des Plantes'), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'introuvable');
    await tester.pumpAndSettle();
    expect(find.text('Aucun spot autour de toi'), findsOneWidget);
    expect(
      find.text('Aucun spot ne correspond à ta recherche.'),
      findsOneWidget,
    );
  });

  testWidgets('toucher un marqueur sélectionne le spot et recentre la carte', (
    tester,
  ) async {
    final camera = await pumpMap(tester);

    await tester.tap(find.bySemanticsLabel('Jardin des Plantes, Parc'));
    await tester.pumpAndSettle();

    expect(camera.moves.single.target, park.location);
    final tiles = tester.widgetList<NearbySpotTile>(
      find.byType(NearbySpotTile),
    );
    expect(tiles.first.spot, park);
    expect(tiles.first.selected, isTrue);
    expect(tiles.last.selected, isFalse);
  });

  testWidgets('des spots au même endroit forment un groupe qui zoome au tap', (
    tester,
  ) async {
    final twin = buildSpot(
      id: 'c',
      title: 'Bar voisin',
      location: cafe.location,
    );
    final camera = await pumpMap(
      tester,
      spots: FakeSpotRepository(nearby: [cafe, twin]),
    );

    expect(find.byType(SpotPin), findsNothing);
    expect(find.bySemanticsLabel('2 spots regroupés'), findsOneWidget);

    await tester.tap(find.byType(ClusterPin));
    await tester.pump();

    expect(camera.moves.single.target, cafe.location);
    expect(camera.moves.single.zoom, greaterThan(initialMapZoom));
  });

  testWidgets('ouvre la fiche au tap, avec le même Hero que la vignette', (
    tester,
  ) async {
    await pumpMap(tester);

    expect(
      find.byWidgetPredicate(
        (w) => w is Hero && w.tag == spotMediaHeroTag('a', 0),
      ),
      findsOneWidget,
    );

    await tester.tap(find.text('Café du coin'));
    await tester.pumpAndSettle();

    expect(find.byType(SpotDetailPage), findsOneWidget);
    expect(
      find.descendant(
        of: find.byType(SpotDetailPage),
        matching: find.byWidgetPredicate(
          (w) => w is Hero && w.tag == spotMediaHeroTag('a', 0),
        ),
      ),
      findsOneWidget,
    );
  });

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

  testWidgets('sans position, les lignes n’affichent pas de distance', (
    tester,
  ) async {
    await pumpMap(
      tester,
      spots: FakeSpotRepository(nearby: [cafe]),
      location: FakeLocationRepository(failure: const LocationDeniedFailure()),
      // Écran haut : le bandeau de localisation ne pousse pas la ligne hors du panneau.
      size: const Size(400, 1400),
    );

    expect(find.byType(NearbySpotTile), findsOneWidget);
    // « Café » seul : la pastille de filtre et la ligne, sans « · 110 m ».
    expect(find.text('Café'), findsNWidgets(2));
    expect(find.textContaining(RegExp(r'\d m$')), findsNothing);
  });

  testWidgets(
    'carte déplacée : le titre parle de la zone, Recentrer y revient',
    (tester) async {
      await pumpMap(tester);
      final container = ProviderScope.containerOf(
        tester.element(find.byType(MapPage)),
      );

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

    spots.failure = null;
    await tester.tap(find.text('Réessayer'));
    await tester.pumpAndSettle();

    expect(find.text('Café du coin'), findsOneWidget);
  });

  testWidgets('sans spot, annonce une liste vide', (tester) async {
    await pumpMap(tester, spots: FakeSpotRepository());

    expect(find.text('Aucun spot autour de toi'), findsOneWidget);
    expect(find.byType(NearbySpotTile), findsNothing);
  });

  testWidgets(
    'la poignée annonce Réduire la liste une fois le panneau déplié',
    (tester) async {
      await pumpMap(tester);

      expect(find.bySemanticsLabel('Voir la liste'), findsOneWidget);

      await tester.tap(find.bySemanticsLabel('Voir la liste'));
      await tester.pumpAndSettle();

      expect(find.bySemanticsLabel('Réduire la liste'), findsOneWidget);
      expect(find.bySemanticsLabel('Voir la liste'), findsNothing);
    },
  );

  testWidgets('écran large : la liste passe en colonne à côté de la carte', (
    tester,
  ) async {
    await pumpMap(tester, size: const Size(1100, 800));

    expect(find.byType(NearbySpotsPanel), findsOneWidget);
    expect(find.byType(NearbySpotsSheet), findsNothing);
    expect(find.text('Café du coin'), findsOneWidget);
  });

  testWidgets('le bouton 2D / 3D bascule la vue et change de libellé', (
    tester,
  ) async {
    final camera = await pumpMap(tester);

    expect(find.text('2D'), findsOneWidget);
    await tester.tap(find.byTooltip('Passer en vue 2D'));
    await tester.pumpAndSettle();

    expect(camera.tilts, [false]);
    expect(find.text('3D'), findsOneWidget);
    expect(find.byTooltip('Passer en vue 3D'), findsOneWidget);
  });

  testWidgets('Recentrer ramène la carte sur la position', (tester) async {
    final camera = await pumpMap(tester);

    await tester.tap(find.byTooltip('Recentrer sur ma position'));
    await tester.pump();

    expect(camera.moves.single.target, FakeLocationRepository.paris);
  });

  testWidgets('le bouton + ouvre le formulaire de création', (tester) async {
    await pumpMap(tester);

    await tester.tap(find.byTooltip('Ajouter un spot'));
    await tester.pumpAndSettle();

    expect(find.byType(SpotEditorPage), findsOneWidget);
    expect(find.text('Nouveau spot'), findsOneWidget);
  });
}
