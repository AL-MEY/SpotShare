import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:spotshare/core/error/failure.dart';
import 'package:spotshare/features/auth/presentation/providers/auth_providers.dart';
import 'package:spotshare/features/spot/domain/entities/review_query.dart';
import 'package:spotshare/features/spot/domain/entities/spot_media.dart';
import 'package:spotshare/features/spot/presentation/providers/spot_providers.dart';

import '../../../../helpers/fake_review_repository.dart';
import '../../../../helpers/fake_spot_repository.dart';
import '../../../../helpers/spot_fixtures.dart';

void main() {
  late FakeReviewRepository reviews;
  late FakeSpotRepository spots;

  setUp(() {
    reviews = FakeReviewRepository([
      buildReview(authorId: 'a', rating: 5),
      buildReview(authorId: 'b', rating: 3),
      buildReview(authorId: 'c'),
    ]);
    spots = FakeSpotRepository(spot: buildSpot());
  });

  tearDown(() async {
    await reviews.dispose();
    await spots.dispose();
  });

  ProviderContainer makeContainer() {
    final container = ProviderContainer(
      overrides: [
        reviewRepositoryProvider.overrideWithValue(reviews),
        spotRepositoryProvider.overrideWithValue(spots),
        currentUserIdProvider.overrideWithValue('u1'),
      ],
    );
    addTearDown(container.dispose);
    return container;
  }

  group('reviewQueryProvider', () {
    test('un filtre relance la lecture avec ce filtre', () async {
      final container = makeContainer();
      container.listen(reviewsProvider(spotId), (_, _) {});
      await container.read(reviewsProvider(spotId).future);

      container
          .read(reviewQueryProvider(spotId).notifier)
          .setFilter(ReviewFilter.threeOrLess);
      final filtered = await container.read(reviewsProvider(spotId).future);

      expect(
        reviews.requestedQueries.last,
        const ReviewQuery(filter: ReviewFilter.threeOrLess),
      );
      expect(filtered.map((r) => r.authorId), ['b']);
    });

    test('le tri Mieux notés classe les avis par note', () async {
      final container = makeContainer();
      container.listen(reviewsProvider(spotId), (_, _) {});
      await container.read(reviewsProvider(spotId).future);

      container
          .read(reviewQueryProvider(spotId).notifier)
          .setSort(ReviewSort.best);
      final sorted = await container.read(reviewsProvider(spotId).future);

      expect(sorted.map((r) => r.authorId), ['a', 'c', 'b']);
    });

    test('changer de filtre repart de la première page', () async {
      final container = makeContainer();
      container.listen(reviewsProvider(spotId), (_, _) {});
      container.read(reviewsLimitProvider(spotId).notifier).showMore();
      expect(container.read(reviewsLimitProvider(spotId)), 40);

      container
          .read(reviewQueryProvider(spotId).notifier)
          .setFilter(ReviewFilter.fiveStars);

      expect(container.read(reviewsLimitProvider(spotId)), 20);
    });
  });

  group('spotGalleryProvider', () {
    test('les médias du spot puis les photos des avis', () async {
      reviews.emit([
        buildReview(authorId: 'a', photos: const ['https://example.com/a.jpg']),
        buildReview(authorId: 'b'),
      ]);
      final container = makeContainer();
      container.listen(spotGalleryProvider(spotId), (_, _) {});
      await container.read(spotProvider(spotId).future);
      await container.read(reviewsWithPhotosProvider(spotId).future);

      final gallery = container.read(spotGalleryProvider(spotId)).value!;

      expect(gallery.map((item) => item.media.url), [
        'https://example.com/photo1.jpg',
        'https://example.com/photo2.jpg',
        'https://example.com/a.jpg',
      ]);
      expect(gallery.last.authorId, 'a');
      expect(gallery.last.isFromReview, isTrue);
      expect(gallery.first.media, isA<SpotPhoto>());
      expect(reviews.requestedLimits, contains(galleryReviewLimit));
    });

    test('les avis en erreur laissent les médias du spot', () async {
      final container = makeContainer();
      reviews.failure = const NetworkFailure();
      container.listen(spotGalleryProvider(spotId), (_, _) {});
      await container.read(spotProvider(spotId).future);
      await pumpEventQueue();

      final gallery = container.read(spotGalleryProvider(spotId)).value;

      expect(gallery, hasLength(2));
    });
  });
}
