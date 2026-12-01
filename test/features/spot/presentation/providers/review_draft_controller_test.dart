import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image_picker/image_picker.dart';
import 'package:mocktail/mocktail.dart';
import 'package:spotshare/core/providers/image_picker_provider.dart';
import 'package:spotshare/features/auth/presentation/providers/auth_providers.dart';
import 'package:spotshare/features/spot/domain/entities/review_highlight.dart';
import 'package:spotshare/features/spot/domain/entities/review_photo_draft.dart';
import 'package:spotshare/features/spot/domain/entities/spot_review.dart';
import 'package:spotshare/features/spot/presentation/providers/spot_providers.dart';

import '../../../../helpers/fake_review_repository.dart';
import '../../../../helpers/spot_fixtures.dart';

class _MockImagePicker extends Mock implements ImagePicker {}

void main() {
  late FakeReviewRepository reviews;
  late _MockImagePicker picker;

  setUp(() {
    reviews = FakeReviewRepository();
    picker = _MockImagePicker();
  });

  tearDown(() => reviews.dispose());

  Future<ProviderContainer> makeContainer() async {
    final container = ProviderContainer(
      overrides: [
        reviewRepositoryProvider.overrideWithValue(reviews),
        currentUserIdProvider.overrideWithValue('uid'),
        imagePickerProvider.overrideWithValue(picker),
      ],
    );
    addTearDown(container.dispose);
    container.listen(myReviewProvider(spotId), (_, _) {});
    await container.read(myReviewProvider(spotId).future);
    container.listen(reviewDraftProvider(spotId), (_, _) {});
    return container;
  }

  test('sans avis, le brouillon est vide', () async {
    final container = await makeContainer();

    final draft = container.read(reviewDraftProvider(spotId));

    expect(draft.rating, 0);
    expect(draft.hasRating, isFalse);
  });

  test('pré-rempli depuis mon avis, ses photos restent en ligne', () async {
    reviews.emitMyReview(
      buildReview(
        authorId: 'uid',
        highlights: const [ReviewHighlight.calm],
        photos: const ['https://example.com/p.jpg'],
      ),
    );
    final container = await makeContainer();

    final draft = container.read(reviewDraftProvider(spotId));

    expect(draft.rating, 4);
    expect(draft.highlights, [ReviewHighlight.calm]);
    expect(draft.photos, const [
      PublishedReviewPhoto('https://example.com/p.jpg'),
    ]);
  });

  test('les points forts se cochent, se décochent et sont plafonnés', () async {
    final container = await makeContainer();
    final notifier = container.read(reviewDraftProvider(spotId).notifier);

    for (final h in ReviewHighlight.values.take(SpotReview.maxHighlights + 1)) {
      notifier.toggleHighlight(h);
    }
    expect(
      container.read(reviewDraftProvider(spotId)).highlights,
      hasLength(SpotReview.maxHighlights),
    );

    notifier.toggleHighlight(ReviewHighlight.values.first);
    expect(
      container.read(reviewDraftProvider(spotId)).highlights,
      isNot(contains(ReviewHighlight.values.first)),
    );
  });

  test('les photos de la galerie sont limitées aux places restantes', () async {
    when(
      () => picker.pickMultiImage(
        maxWidth: any(named: 'maxWidth'),
        maxHeight: any(named: 'maxHeight'),
        imageQuality: any(named: 'imageQuality'),
        limit: any(named: 'limit'),
      ),
    ).thenAnswer(
      (_) async => [for (var i = 0; i < 6; i++) XFile('/tmp/$i.jpg')],
    );
    final container = await makeContainer();

    await container
        .read(reviewDraftProvider(spotId).notifier)
        .pickPhotos(ImageSource.gallery);

    expect(
      container.read(reviewDraftProvider(spotId)).photos,
      hasLength(SpotReview.maxPhotos),
    );
    verify(
      () => picker.pickMultiImage(
        maxWidth: any(named: 'maxWidth'),
        maxHeight: any(named: 'maxHeight'),
        imageQuality: any(named: 'imageQuality'),
        limit: SpotReview.maxPhotos,
      ),
    ).called(1);
  });

  test('matches reconnaît un avis inchangé', () async {
    final mine = buildReview(authorId: 'uid', text: 'Bien');
    reviews.emitMyReview(mine);
    final container = await makeContainer();
    final draft = container.read(reviewDraftProvider(spotId));

    expect(draft.matches(mine, 'Bien'), isTrue);
    expect(draft.matches(mine, 'Très bien'), isFalse);
    expect(draft.copyWith(rating: 5).matches(mine, 'Bien'), isFalse);
  });
}
