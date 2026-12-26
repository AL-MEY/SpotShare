import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:spotshare/core/error/failure.dart';
import 'package:spotshare/core/providers/share_provider.dart';
import 'package:spotshare/core/router/app_router.dart';
import 'package:spotshare/core/router/not_found_page.dart';
import 'package:spotshare/core/widgets/share_link_button.dart';
import 'package:spotshare/features/feed/presentation/pages/feed_spot_post_page.dart';
import 'package:spotshare/features/map/presentation/providers/map_providers.dart';
import 'package:spotshare/features/spot/domain/entities/geo_position.dart';
import 'package:spotshare/features/spot/domain/entities/rating_distribution.dart';
import 'package:spotshare/features/spot/domain/entities/spot_author.dart';
import 'package:spotshare/features/spot/presentation/pages/spot_detail_page.dart';
import 'package:spotshare/features/spot/presentation/pages/spot_reviews_page.dart';
import 'package:spotshare/features/spot/presentation/widgets/spot_back_button.dart';
import 'package:spotshare/features/spot/presentation/widgets/spot_cover_photo.dart';
import 'package:spotshare/features/spot/presentation/widgets/spot_detail_skeleton.dart';
import 'package:spotshare/features/spot/presentation/widgets/spot_detail_view.dart';
import 'package:spotshare/features/spot/presentation/widgets/spot_overview_card.dart';
import 'package:spotshare/features/spot/presentation/widgets/spot_place_card.dart';
import 'package:spotshare/features/spot/presentation/widgets/spot_reviews_card.dart';
import 'package:spotshare/features/spot/presentation/widgets/spot_section_tabs.dart';

import '../../../../helpers/fake_location_repository.dart';
import '../../../../helpers/fake_review_repository.dart';
import '../../../../helpers/haptics.dart';
import '../../../../helpers/spot_fixtures.dart';
import '../pump_spot.dart';

void main() {
  Finder inFiche(String text) => find.descendant(
    of: find.byType(SpotDetailPage),
    matching: find.text(text),
  );

  final detail = AppRoutes.spotDetail(spotId);
  const nearby = GeoPosition(latitude: 48.8606, longitude: 2.3522);

  int currentTab(WidgetTester tester) =>
      tester.widget<SpotSectionTabs>(find.byType(SpotSectionTabs)).current;

  testWidgets('affiche le squelette pendant le chargement d’un lien direct', (
    tester,
  ) async {
    final bed = SpotTestBed();
    bed.spots.spot = null;
    await bed.pump(tester);
    bed.container.read(routerProvider).go(detail);
    await tester.pump();
    await tester.pump();

    expect(find.byType(SpotDetailPage), findsOneWidget);
    expect(find.byType(SpotDetailSkeleton), findsOneWidget);
  });

  testWidgets(
    'pendant le chargement, affiche le spot transmis sans compteurs',
    (tester) async {
      final bed = SpotTestBed();
      bed.spots.spot = null;
      await bed.pump(tester);
      unawaited(
        bed.container
            .read(routerProvider)
            .push(detail, extra: buildSpot(averageRating: 4, ratingCount: 3)),
      );
      await tester.pump();
      await tester.pump();

      expect(find.byType(SpotDetailSkeleton), findsNothing);
      final view = tester.widget<SpotDetailView>(find.byType(SpotDetailView));
      expect(view.spot, buildSpot());
    },
  );

  testWidgets('affiche les trois cartes et le titre une fois chargé', (
    tester,
  ) async {
    await SpotTestBed().pump(tester, location: detail);

    expect(find.text('Café du coin'), findsOneWidget);
    expect(find.byType(SpotOverviewCard), findsOneWidget);
    expect(find.byType(SpotPlaceCard), findsOneWidget);
    expect(currentTab(tester), 0);
  });

  testWidgets('le sélecteur Aperçu / Lieu / Avis suit le carrousel', (
    tester,
  ) async {
    setSurface(tester, const Size(390, 844));
    await SpotTestBed().pump(tester, location: detail);

    await tester.tap(inPage<SpotSectionTabs>(find.text('Lieu')));
    await tester.pumpAndSettle();
    expect(currentTab(tester), 1);

    await tester.fling(find.byType(PageView), const Offset(-300, 0), 800);
    await tester.pumpAndSettle();
    expect(currentTab(tester), 2);
  });

  testWidgets('le cœur ajoute puis retire le spot des favoris', (tester) async {
    final bed = SpotTestBed();
    await bed.pump(tester, location: detail);
    final haptics = recordHaptics(tester);

    await tester.tap(find.byTooltip('Ajouter aux favoris'));
    await tester.pumpAndSettle();
    expect(haptics, ['HapticFeedbackType.lightImpact']);
    expect(bed.favorites.writes.single, (spotId: spotId, favorite: true));
    expect(find.byTooltip('Retirer des favoris'), findsOneWidget);

    await tester.tap(find.byTooltip('Retirer des favoris'));
    await tester.pumpAndSettle();
    expect(bed.favorites.writes.last, (spotId: spotId, favorite: false));
  });

  testWidgets('hors ligne, le cœur marche aussi', (tester) async {
    final bed = SpotTestBed();
    await bed.pump(tester, location: detail, online: false);

    await tester.tap(find.byTooltip('Ajouter aux favoris'));
    await tester.pumpAndSettle();
    expect(bed.favorites.writes.single, (spotId: spotId, favorite: true));
    expect(find.byTooltip('Retirer des favoris'), findsOneWidget);
  });

  testWidgets('Y aller affiche le temps à pied et ouvre l’itinéraire', (
    tester,
  ) async {
    final bed = SpotTestBed(spot: buildSpot(location: nearby));
    await bed.pump(tester, location: detail);

    expect(find.text('Y aller · 6 min'), findsOneWidget);
    await tester.tap(find.text('Y aller · 6 min'));
    await tester.pumpAndSettle();

    final url = bed.launched.single;
    expect(url.host, 'www.google.com');
    expect(url.queryParameters['travelmode'], 'walking');
    expect(url.queryParameters['destination'], '48.8606,2.3522');
  });

  testWidgets('la carte Lieu affiche les temps de trajet estimés', (
    tester,
  ) async {
    setSurface(tester, const Size(390, 844));
    final bed = SpotTestBed(spot: buildSpot(location: nearby));
    await bed.pump(tester, location: detail);
    await tester.tap(inPage<SpotSectionTabs>(find.text('Lieu')));
    await tester.pumpAndSettle();

    expect(find.text('6 min à pied'), findsOneWidget);
    expect(find.text('440 m de toi'), findsOneWidget);
    expect(find.text('2 min à vélo · 1 min en voiture'), findsOneWidget);
    await tester.tap(find.text('Ouvrir dans Plans'));
    await tester.pumpAndSettle();
    expect(bed.launched.single.path, '/maps/search/');
  });

  testWidgets('sans position, ni distance ni temps de trajet', (tester) async {
    final bed = SpotTestBed(
      location: FakeLocationRepository(failure: const LocationDeniedFailure()),
    );
    await bed.pump(tester, location: detail);

    expect(find.text('Y aller'), findsOneWidget);
    expect(find.textContaining('à pied'), findsNothing);
  });

  testWidgets('sur iOS, Y aller ouvre Apple Plans', (tester) async {
    final bed = SpotTestBed();
    await bed.pump(tester, location: detail);

    await tester.tap(find.textContaining('Y aller'));
    await tester.pumpAndSettle();

    expect(bed.launched.single.host, 'maps.apple.com');
  }, variant: TargetPlatformVariant.only(TargetPlatform.iOS));

  testWidgets('la carte Avis résume les notes et ouvre la liste', (
    tester,
  ) async {
    setSurface(tester, const Size(390, 844));
    final spot = buildSpot(averageRating: 4.5, ratingCount: 2).copyWith(
      ratingDistribution: const RatingDistribution(fourStars: 1, fiveStars: 1),
    );
    final bed = SpotTestBed(
      spot: spot,
      reviews: FakeReviewRepository([
        buildReview(text: 'Très calme le matin'),
        buildReview(authorId: 'b', rating: 5),
      ]),
    );
    await bed.pump(tester, location: detail);
    await tester.tap(inPage<SpotSectionTabs>(find.text('Avis')));
    await tester.pumpAndSettle();

    expect(find.text('Très calme le matin'), findsOneWidget);
    expect(find.text('Donner mon avis'), findsOneWidget);
    await tester.tap(find.text('Voir les 2 avis'));
    await tester.pumpAndSettle();

    expect(find.byType(SpotReviewsPage), findsOneWidget);
  });

  testWidgets('l’auteur du spot ne peut pas donner d’avis', (tester) async {
    setSurface(tester, const Size(390, 844));
    final bed = SpotTestBed(spot: buildSpot(authorId: 'uid'));
    await bed.pump(tester, location: detail);
    await tester.tap(inPage<SpotSectionTabs>(find.text('Avis')));
    await tester.pumpAndSettle();

    expect(find.text('Aucun avis pour le moment.'), findsOneWidget);
    expect(find.text('Donner mon avis'), findsNothing);
  });

  testWidgets('la fiche centre la carte sur le spot et la libère en partant', (
    tester,
  ) async {
    final bed = SpotTestBed();
    await bed.pump(tester);
    bed.container.listen(spotFocusProvider, (_, _) {});
    bed.container.listen(selectedSpotIdProvider, (_, _) {});

    await bed.go(tester, detail);
    expect(bed.container.read(spotFocusProvider), spotId);
    expect(bed.container.read(selectedSpotIdProvider), spotId);

    await bed.go(tester, AppRoutes.home);
    expect(bed.container.read(spotFocusProvider), isNull);
  });

  group('quitter la fiche par la carte', () {
    Future<SpotTestBed> openFromMap(WidgetTester tester) async {
      setSurface(tester, const Size(390, 844));
      final bed = SpotTestBed();
      await bed.pump(tester);
      bed.container.listen(spotFocusProvider, (_, _) {});
      unawaited(bed.container.read(routerProvider).push(detail));
      await tester.pumpAndSettle();
      expect(bed.container.read(spotFocusProvider), spotId);
      return bed;
    }

    testWidgets('toucher la carte derrière la fiche la ferme', (tester) async {
      final bed = await openFromMap(tester);

      await tester.tapAt(const Offset(195, 180));
      await tester.pumpAndSettle();

      expect(find.byType(SpotDetailPage), findsNothing);
      expect(bed.container.read(spotFocusProvider), isNull);
    });

    testWidgets('glisser la fiche vers le bas la ferme', (tester) async {
      final bed = await openFromMap(tester);

      // Sur la photo : le texte de la carte défile quand il dépasse, il garde le geste.
      await tester.drag(find.byType(SpotCoverPhoto), const Offset(0, 300));
      await tester.pumpAndSettle();

      expect(find.byType(SpotDetailPage), findsNothing);
      expect(bed.container.read(spotFocusProvider), isNull);
    });

    testWidgets('un petit glissement remet la fiche en place', (tester) async {
      await openFromMap(tester);

      await tester.timedDrag(
        find.byType(SpotOverviewCard),
        const Offset(0, 60),
        const Duration(seconds: 1),
      );
      await tester.pumpAndSettle();

      expect(find.byType(SpotDetailPage), findsOneWidget);
    });
  });

  testWidgets('affiche l’erreur et réessaie au tap sur Réessayer', (
    tester,
  ) async {
    final bed = SpotTestBed();
    bed.spots.failure = const NetworkFailure();
    await bed.pump(tester, location: detail);

    expect(inFiche('Pas de connexion'), findsOneWidget);
    expect(find.byType(SpotBackButton), findsOneWidget);

    bed.spots.failure = null;
    await tester.tap(inFiche('Réessayer'));
    await tester.pumpAndSettle();

    expect(find.text('Café du coin'), findsOneWidget);
  });

  testWidgets('bascule sur Introuvable quand le spot est supprimé', (
    tester,
  ) async {
    final bed = SpotTestBed();
    await bed.pump(tester, location: detail);

    bed.spots.emitFailure(const NotFoundFailure());
    await tester.pumpAndSettle();

    expect(inFiche('Introuvable'), findsOneWidget);
    expect(find.byType(SpotOverviewCard), findsNothing);
  });

  testWidgets('une route /spots/ inconnue affiche la page introuvable', (
    tester,
  ) async {
    await SpotTestBed().pump(tester, location: '/spots/$spotId/inconnu');

    expect(find.byType(NotFoundPage), findsOneWidget);
  });

  testWidgets('la fiche est posée sur la carte, sans fond opaque', (
    tester,
  ) async {
    await SpotTestBed().pump(tester, location: detail);

    final scaffold = tester.widget<Scaffold>(
      inPage<SpotDetailPage>(find.byType(Scaffold)).first,
    );
    expect(scaffold.backgroundColor, Colors.transparent);
  });

  testWidgets('à 1024 px : les trois cartes côte à côte, sans sélecteur', (
    tester,
  ) async {
    setSurface(tester, const Size(1024, 768));
    await SpotTestBed().pump(tester, location: detail);

    final overview = tester.getTopLeft(find.byType(SpotOverviewCard));
    final place = tester.getTopLeft(find.byType(SpotPlaceCard));
    final reviews = tester.getTopLeft(find.byType(SpotReviewsCard));
    expect(overview.dx, lessThan(place.dx));
    expect(place.dx, lessThan(reviews.dx));
    expect(overview.dy, place.dy);
    expect(find.byType(SpotSectionTabs), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'l’aperçu résume, et un tap sur son texte ouvre le post en plein écran',
    (tester) async {
      setSurface(tester, const Size(390, 844));
      final longText = List.filled(
        12,
        'Une très longue description du lieu.',
      ).join(' ');
      final spot = buildSpot(
        description: longText,
        averageRating: 4,
        ratingCount: 3,
      );
      final bed = SpotTestBed(spot: spot);
      bed.authors.emit(
        const SpotAuthor(
          id: 'author',
          displayName: 'Léa Martin-Dubois de la Fontaine',
        ),
      );
      await bed.pump(tester, location: detail);

      // Le nom complet de l'auteur passe à la ligne ; la description est résumée.
      final author = tester.widget<Text>(
        find.textContaining('par Léa Martin-Dubois de la Fontaine'),
      );
      expect(author.maxLines, isNull);
      expect(tester.widget<Text>(find.text(longText)).maxLines, 3);

      await tester.tap(inPage<SpotOverviewCard>(find.text(longText)));
      await tester.pumpAndSettle();

      expect(find.byType(FeedSpotPostPage), findsOneWidget);
      expect(tester.takeException(), isNull);

      // Le titre du post ramène à la fiche.
      await tester.tap(
        inPage<FeedSpotPostPage>(find.text(spot.title)).hitTestable(),
      );
      await tester.pumpAndSettle();
      expect(find.byType(FeedSpotPostPage), findsNothing);
      expect(find.byType(SpotDetailPage), findsOneWidget);
    },
  );

  testWidgets('partage le lien https du spot avec son titre', (tester) async {
    recordHaptics(tester);
    final shared = <String>[];
    await SpotTestBed().pump(
      tester,
      location: detail,
      overrides: [
        firebaseProjectIdProvider.overrideWithValue('spotshare-dev-b6185'),
        shareTextProvider.overrideWithValue(
          (text, _) async => shared.add(text),
        ),
      ],
    );

    await tester.tap(inPage<SpotDetailPage>(find.byType(ShareLinkButton)));

    expect(shared, [
      'Découvre Café du coin sur SpotShare : '
          'https://spotshare-dev-b6185.web.app/spots/$spotId',
    ]);
  });

  for (final size in const [Size(320, 640), Size(390, 844), Size(700, 900)]) {
    testWidgets('à ${size.width.toInt()} px : carrousel sans débordement', (
      tester,
    ) async {
      setSurface(tester, size);
      await SpotTestBed().pump(tester, location: detail);

      expect(find.byType(SpotSectionTabs), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }
}
