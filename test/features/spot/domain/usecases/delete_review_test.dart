import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:spotshare/features/spot/domain/repositories/review_repository.dart';
import 'package:spotshare/features/spot/domain/usecases/delete_review.dart';

class _MockReviewRepository extends Mock implements ReviewRepository {}

void main() {
  test('DeleteReview supprime l\'avis demandé', () async {
    final repository = _MockReviewRepository();
    when(
      () => repository.deleteReview(
        spotId: any(named: 'spotId'),
        userId: any(named: 'userId'),
      ),
    ).thenAnswer((_) async {});

    await DeleteReview(repository)(spotId: 's1', userId: 'u1');

    verify(() => repository.deleteReview(spotId: 's1', userId: 'u1')).called(1);
  });
}
