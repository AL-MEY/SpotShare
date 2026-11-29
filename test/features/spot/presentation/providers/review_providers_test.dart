import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:spotshare/features/auth/presentation/providers/auth_providers.dart';
import 'package:spotshare/features/spot/presentation/providers/spot_providers.dart';

import '../../../../helpers/fake_review_repository.dart';
import '../../../../helpers/spot_fixtures.dart';

void main() {
  late FakeReviewRepository reviews;

  setUp(() => reviews = FakeReviewRepository());

  tearDown(() => reviews.dispose());

  ProviderContainer makeContainer({String? userId = 'u1'}) {
    final container = ProviderContainer(
      overrides: [
        reviewRepositoryProvider.overrideWithValue(reviews),
        currentUserIdProvider.overrideWithValue(userId),
      ],
    );
    addTearDown(container.dispose);
    return container;
  }

  Future<void> loadPage(ProviderContainer container) async {
    container.listen(reviewPageProvider(spotId), (_, _) {});
    await container.read(reviewsProvider(spotId).future);
    await pumpEventQueue();
  }

  group('reviewPageProvider', () {
    test('exclut mon avis de la liste', () async {
      reviews.emit([
        buildReview(authorId: 'a'),
        buildReview(authorId: 'u1'),
        buildReview(authorId: 'b'),
      ]);
      final container = makeContainer();
      await loadPage(container);

      final page = container.read(reviewPageProvider(spotId)).value;

      expect(page?.ids, ['a', 'b']);
      expect(page?.hasMore, isFalse);
    });

    test(
      'hasMore reste vrai quand la page brute fait 20 avis dont le mien',
      () async {
        reviews.emit([
          buildReview(authorId: 'u1'),
          for (var i = 0; i < 19; i++) buildReview(authorId: 'a$i'),
        ]);
        final container = makeContainer();
        await loadPage(container);

        final page = container.read(reviewPageProvider(spotId)).value;

        expect(page?.ids, hasLength(19));
        expect(page?.hasMore, isTrue);
      },
    );

    test('showMore demande une limite de 40', () async {
      final container = makeContainer();
      await loadPage(container);

      container.read(reviewsLimitProvider(spotId).notifier).showMore();
      await pumpEventQueue();
      await container.read(reviewsProvider(spotId).future);

      expect(reviews.requestedLimits, [20, 40]);
    });

    test(
      'garde la page précédente pendant le chargement de la suivante',
      () async {
        reviews.emit([
          for (var i = 0; i < 25; i++) buildReview(authorId: 'a$i'),
        ]);
        final container = makeContainer();
        await loadPage(container);

        container.read(reviewsLimitProvider(spotId).notifier).showMore();
        final reloading = container.read(reviewPageProvider(spotId));

        expect(container.read(reviewsProvider(spotId)).isLoading, isTrue);
        expect(reloading.hasValue, isTrue);
        expect(reloading.value?.ids, hasLength(20));

        await container.read(reviewsProvider(spotId).future);
        await pumpEventQueue();

        expect(
          container.read(reviewPageProvider(spotId)).value?.ids,
          hasLength(25),
        );
      },
    );

    test('ne notifie pas quand seul le replyCount d\'un avis change', () async {
      reviews.emit([buildReview(authorId: 'a'), buildReview(authorId: 'b')]);
      final container = makeContainer();
      var notified = 0;
      container.listen(reviewPageProvider(spotId), (_, _) => notified++);
      await container.read(reviewsProvider(spotId).future);
      await pumpEventQueue();
      notified = 0;

      reviews.emit([
        buildReview(authorId: 'a', replyCount: 1),
        buildReview(authorId: 'b'),
      ]);
      await pumpEventQueue();

      expect(notified, 0);
    });

    test('notifie quand un avis est ajouté', () async {
      reviews.emit([buildReview(authorId: 'a')]);
      final container = makeContainer();
      var notified = 0;
      container.listen(reviewPageProvider(spotId), (_, _) => notified++);
      await container.read(reviewsProvider(spotId).future);
      await pumpEventQueue();
      notified = 0;

      reviews.emit([buildReview(authorId: 'a'), buildReview(authorId: 'b')]);
      await pumpEventQueue();

      expect(notified, 1);
      expect(container.read(reviewPageProvider(spotId)).value?.ids, ['a', 'b']);
    });
  });

  test('reviewProvider renvoie l\'avis à jour après un changement', () async {
    reviews.emit([buildReview(authorId: 'a')]);
    final container = makeContainer();
    const key = (spotId: spotId, reviewId: 'a');
    container.listen(reviewProvider(key), (_, _) {});
    await container.read(reviewsProvider(spotId).future);
    await pumpEventQueue();

    reviews.emit([buildReview(authorId: 'a', replyCount: 3)]);
    await pumpEventQueue();

    expect(container.read(reviewProvider(key))?.replyCount, 3);
  });

  test('repliesProvider demande une limite de 20', () async {
    final container = makeContainer();
    const key = (spotId: spotId, reviewId: 'a');
    container.listen(repliesProvider(key), (_, _) {});

    await container.read(repliesProvider(key).future);

    expect(reviews.requestedReplyLimits, [20]);
  });

  test(
    'deux replyControllerProvider d\'avis différents sont indépendants',
    () async {
      final gate = Completer<void>();
      reviews.gate = gate;
      final container = makeContainer();
      const a = (spotId: spotId, reviewId: 'a');
      const b = (spotId: spotId, reviewId: 'b');
      container.listen(replyControllerProvider(a), (_, _) {});
      container.listen(replyControllerProvider(b), (_, _) {});

      final sending = container
          .read(replyControllerProvider(a).notifier)
          .submit(
            () => container
                .read(addReplyProvider)
                .call(
                  spotId: spotId,
                  reviewId: 'a',
                  authorId: 'u1',
                  text: 'Merci',
                ),
          );

      expect(container.read(replyControllerProvider(a)).isLoading, isTrue);
      expect(container.read(replyControllerProvider(b)).isLoading, isFalse);

      gate.complete();
      await sending;

      expect(container.read(replyControllerProvider(a)).hasError, isFalse);
      expect(reviews.addedReplies.single.reviewId, 'a');
    },
  );

  test(
    'le même auteur sur deux spots a deux replyControllerProvider distincts',
    () async {
      final gate = Completer<void>();
      reviews.gate = gate;
      final container = makeContainer();
      const first = (spotId: 's1', reviewId: 'u2');
      const second = (spotId: 's2', reviewId: 'u2');
      container.listen(replyControllerProvider(first), (_, _) {});
      container.listen(replyControllerProvider(second), (_, _) {});

      final sending = container
          .read(replyControllerProvider(first).notifier)
          .submit(
            () => container
                .read(addReplyProvider)
                .call(
                  spotId: 's1',
                  reviewId: 'u2',
                  authorId: 'u1',
                  text: 'Merci',
                ),
          );

      expect(container.read(replyControllerProvider(first)).isLoading, isTrue);
      expect(
        container.read(replyControllerProvider(second)).isLoading,
        isFalse,
      );

      gate.complete();
      await sending;
    },
  );
}
