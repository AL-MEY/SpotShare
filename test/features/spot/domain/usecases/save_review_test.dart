import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:spotshare/features/spot/domain/entities/rating.dart';
import 'package:spotshare/features/spot/domain/entities/review_highlight.dart';
import 'package:spotshare/features/spot/domain/entities/review_photo_draft.dart';
import 'package:spotshare/features/spot/domain/repositories/review_repository.dart';
import 'package:spotshare/features/spot/domain/usecases/save_review.dart';

class _MockReviewRepository extends Mock implements ReviewRepository {}

void main() {
  late _MockReviewRepository repository;

  setUp(() {
    repository = _MockReviewRepository();
    when(
      () => repository.saveReview(
        spotId: any(named: 'spotId'),
        userId: any(named: 'userId'),
        rating: any(named: 'rating'),
        text: any(named: 'text'),
        isNew: any(named: 'isNew'),
        highlights: any(named: 'highlights'),
        photos: any(named: 'photos'),
      ),
    ).thenAnswer((_) async {});
  });

  setUpAll(() => registerFallbackValue(Rating(1)));

  test('SaveReview retire les espaces et garde la note et isNew', () async {
    await SaveReview(repository)(
      spotId: 's1',
      userId: 'u1',
      rating: Rating(4),
      text: '  Top  ',
      isNew: true,
    );

    verify(
      () => repository.saveReview(
        spotId: 's1',
        userId: 'u1',
        rating: Rating(4),
        text: 'Top',
        isNew: true,
      ),
    ).called(1);
  });

  test('SaveReview accepte un avis sans message', () async {
    await SaveReview(repository)(
      spotId: 's1',
      userId: 'u1',
      rating: Rating(2),
      text: '   ',
      isNew: false,
    );

    verify(
      () => repository.saveReview(
        spotId: 's1',
        userId: 'u1',
        rating: Rating(2),
        text: '',
        isNew: false,
      ),
    ).called(1);
  });

  test(
    'SaveReview retire les points forts en double et transmet les photos',
    () async {
      await SaveReview(repository)(
        spotId: 's1',
        userId: 'u1',
        rating: Rating(5),
        text: '',
        isNew: true,
        highlights: const [
          ReviewHighlight.calm,
          ReviewHighlight.view,
          ReviewHighlight.calm,
        ],
        photos: const [NewReviewPhoto('/tmp/a.jpg')],
      );

      verify(
        () => repository.saveReview(
          spotId: 's1',
          userId: 'u1',
          rating: Rating(5),
          text: '',
          isNew: true,
          highlights: const [ReviewHighlight.calm, ReviewHighlight.view],
          photos: const [NewReviewPhoto('/tmp/a.jpg')],
        ),
      ).called(1);
    },
  );

  test('SaveReview refuse plus de photos que la limite', () {
    expect(
      () => SaveReview(repository)(
        spotId: 's1',
        userId: 'u1',
        rating: Rating(5),
        text: '',
        isNew: true,
        photos: List.filled(5, const NewReviewPhoto('/tmp/a.jpg')),
      ),
      throwsArgumentError,
    );
  });
}
