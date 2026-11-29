import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:spotshare/features/spot/domain/entities/rating.dart';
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
}
