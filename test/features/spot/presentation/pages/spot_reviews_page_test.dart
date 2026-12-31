import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:spotshare/core/router/app_router.dart';
import 'package:spotshare/features/spot/domain/entities/rating_distribution.dart';
import 'package:spotshare/features/spot/domain/entities/review_query.dart';
import 'package:spotshare/features/spot/presentation/pages/review_composer_page.dart';
import 'package:spotshare/features/spot/presentation/pages/spot_detail_page.dart';
import 'package:spotshare/features/spot/presentation/pages/spot_media_viewer_page.dart';
import 'package:spotshare/features/spot/presentation/pages/spot_reviews_page.dart';
import 'package:spotshare/features/spot/presentation/widgets/my_review_tile.dart';
import 'package:spotshare/features/spot/presentation/widgets/review_tile.dart';
import 'package:spotshare/features/spot/presentation/widgets/reviews_header.dart';

import '../../../../helpers/fake_review_repository.dart';
import '../../../../helpers/spot_fixtures.dart';
import '../pump_spot.dart';

void main() {
  final reviewsRoute = AppRoutes.spotReviews(spotId);
  final spot = buildSpot(averageRating: 4.3, ratingCount: 3).copyWith(
    ratingDistribution: const RatingDistribution(
      threeStars: 1,
      fourStars: 1,
      fiveStars: 1,
    ),
  );

  Future<SpotTestBed> pumpReviews(
    WidgetTester tester, {
    bool mine = false,
    String authorId = 'author',
  }) async {
    setSurface(tester, const Size(390, 844));
    final all = [
      buildReview(authorId: 'a', rating: 5, text: 'Parfait'),
      buildReview(authorId: 'b', rating: 3, text: 'Correct sans plus'),
      if (mine) buildReview(authorId: 'uid', text: 'Mon avis'),
    ];
    final repository = FakeReviewRepository(all)
      ..emitMyReview(mine ? all.last : null);
    final bed = SpotTestBed(
      spot: buildSpot(
        authorId: authorId,
        averageRating: 4.3,
        ratingCount: 3,
      ).copyWith(ratingDistribution: spot.ratingDistribution),
      reviews: repository,
    );
    await bed.pump(tester, location: AppRoutes.spotDetail(spotId));
    await bed.go(tester, reviewsRoute);
    return bed;
  }

  Finder inReviews(Finder finder) => inPage<SpotReviewsPage>(finder);

  testWidgets('affiche le résumé, les filtres et les avis', (tester) async {
    await pumpReviews(tester);

    expect(inReviews(find.text('4,3')), findsOneWidget);
    expect(inReviews(find.text('Tous')), findsOneWidget);
    expect(inReviews(find.text('3 ★ et moins')), findsOneWidget);
    expect(inReviews(find.text('3 avis')), findsWidgets);
    expect(find.byType(ReviewTile), findsNWidgets(2));
  });

  testWidgets('un filtre relance la requête et réduit la liste', (
    tester,
  ) async {
    final bed = await pumpReviews(tester);

    await tester.tap(inReviews(find.text('5 ★')));
    await tester.pumpAndSettle();

    expect(
      bed.reviews.requestedQueries.last,
      const ReviewQuery(filter: ReviewFilter.fiveStars),
    );
    expect(inReviews(find.text('Parfait')), findsOneWidget);
    expect(inReviews(find.text('Correct sans plus')), findsNothing);
    expect(inReviews(find.text('1 avis')), findsOneWidget);
  });

  testWidgets('le tri Mieux notés relance la requête', (tester) async {
    final bed = await pumpReviews(tester);

    await tester.tap(inReviews(find.text('Plus récents')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Mieux notés').last);
    await tester.pumpAndSettle();

    expect(bed.reviews.requestedQueries.last.sort, ReviewSort.best);
  });

  testWidgets('un filtre sans résultat affiche un message', (tester) async {
    await pumpReviews(tester);

    await tester.tap(inReviews(find.text('4 ★')));
    await tester.pumpAndSettle();

    expect(find.text('Aucun avis avec cette note.'), findsOneWidget);
  });

  testWidgets('mon avis est épinglé en haut avec Modifier', (tester) async {
    await pumpReviews(tester, mine: true);

    expect(find.byType(MyReviewTile), findsOneWidget);
    expect(inReviews(find.text('Toi')), findsOneWidget);
    expect(find.byType(ReviewTile), findsNWidgets(2));
    expect(inReviews(find.text('Donner mon avis')), findsNothing);
    expect(inReviews(find.text('Retour à la fiche')), findsOneWidget);

    await tester.tap(inReviews(find.text('Modifier')));
    await tester.pumpAndSettle();

    expect(find.byType(ReviewComposerPage), findsOneWidget);
    expect(find.text('Enregistrer mon avis'), findsOneWidget);
  });

  testWidgets('Donner mon avis ouvre le formulaire', (tester) async {
    await pumpReviews(tester);

    await tester.tap(inReviews(find.text('Donner mon avis')));
    await tester.pumpAndSettle();

    expect(find.byType(ReviewComposerPage), findsOneWidget);
  });

  testWidgets('l’auteur du spot voit un message et pas de bouton d’avis', (
    tester,
  ) async {
    await pumpReviews(tester, authorId: 'uid');

    expect(find.textContaining('C’est ton spot'), findsOneWidget);
    expect(inReviews(find.text('Donner mon avis')), findsNothing);

    await tester.tap(inReviews(find.text('Retour à la fiche')));
    await tester.pumpAndSettle();
    expect(find.byType(SpotReviewsPage), findsNothing);
    expect(find.byType(SpotDetailPage), findsOneWidget);
  });

  testWidgets('20 avis proposent Voir plus d’avis qui demande 40', (
    tester,
  ) async {
    setSurface(tester, const Size(390, 844));
    final bed = SpotTestBed(
      spot: spot,
      reviews: FakeReviewRepository([
        for (var i = 0; i < 20; i++) buildReview(authorId: 'a$i'),
      ]),
    );
    await bed.pump(tester, location: reviewsRoute);

    final more = inReviews(find.text('Voir plus d’avis'));
    await tester.scrollUntilVisible(
      more,
      300,
      scrollable: inReviews(find.byType(Scrollable)).first,
    );
    await tester.tap(more);
    await tester.pumpAndSettle();

    expect(bed.reviews.requestedLimits, containsAllInOrder([20, 40]));
  });

  testWidgets('une photo d’avis ouvre la visionneuse sur cette photo', (
    tester,
  ) async {
    setSurface(tester, const Size(390, 844));
    final bed = SpotTestBed(
      spot: spot,
      reviews: FakeReviewRepository([
        buildReview(
          authorId: 'a',
          photos: const [
            'https://example.com/r1.jpg',
            'https://example.com/r2.jpg',
          ],
        ),
      ]),
    );
    await bed.pump(tester, location: AppRoutes.spotDetail(spotId));
    await bed.go(tester, reviewsRoute);

    await tester.tap(
      find.byWidgetPredicate(
        (w) => w is Semantics && w.properties.label == 'Agrandir la photo 2',
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(SpotMediaViewerPage), findsOneWidget);
    expect(find.text('4 / 4'), findsOneWidget);

    await tester.tap(find.text('Voir l’avis'));
    await tester.pumpAndSettle();
    expect(find.byType(SpotMediaViewerPage), findsNothing);
    expect(find.byType(SpotReviewsPage), findsOneWidget);
  });

  testWidgets('glisser l’en-tête vers le bas ferme la feuille', (tester) async {
    await pumpReviews(tester);

    await tester.dragFrom(
      tester.getCenter(find.byType(ReviewsHeader)),
      const Offset(0, 300),
    );
    await tester.pumpAndSettle();

    expect(find.byType(SpotReviewsPage), findsNothing);
    expect(find.byType(SpotDetailPage), findsOneWidget);
  });

  testWidgets('un petit glissement remet la feuille en place', (tester) async {
    await pumpReviews(tester);
    final before = tester.getTopLeft(find.byType(ReviewsHeader));

    await tester.dragFrom(
      tester.getCenter(find.byType(ReviewsHeader)),
      const Offset(0, 60),
    );
    await tester.pumpAndSettle();

    expect(tester.getTopLeft(find.byType(ReviewsHeader)), before);
  });

  testWidgets('glisser la liste la fait défiler sans fermer la feuille', (
    tester,
  ) async {
    await pumpReviews(tester);

    await tester.drag(
      inReviews(find.byType(CustomScrollView)),
      const Offset(0, 300),
    );
    await tester.pumpAndSettle();

    expect(find.byType(SpotReviewsPage), findsOneWidget);
  });

  testWidgets('un avis avec message a Répondre', (tester) async {
    await pumpReviews(tester);

    expect(inReviews(find.text('Répondre')), findsNWidgets(2));
  });

  testWidgets('un long message sans espace ne déborde pas à 320 px', (
    tester,
  ) async {
    setSurface(tester, const Size(320, 700));
    final bed = SpotTestBed(
      spot: spot,
      reviews: FakeReviewRepository([buildReview(text: 'a' * 500)]),
    );
    await bed.pump(tester, location: reviewsRoute);

    expect(tester.takeException(), isNull);
  });
}
