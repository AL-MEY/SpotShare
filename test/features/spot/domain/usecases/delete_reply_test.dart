import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:spotshare/features/spot/domain/repositories/review_repository.dart';
import 'package:spotshare/features/spot/domain/usecases/delete_reply.dart';

class _MockReviewRepository extends Mock implements ReviewRepository {}

void main() {
  test('DeleteReply supprime la réponse demandée', () async {
    final repository = _MockReviewRepository();
    when(
      () => repository.deleteReply(
        spotId: any(named: 'spotId'),
        reviewId: any(named: 'reviewId'),
        replyId: any(named: 'replyId'),
      ),
    ).thenAnswer((_) async {});

    await DeleteReply(repository)(spotId: 's1', reviewId: 'u2', replyId: 'r1');

    verify(
      () => repository.deleteReply(spotId: 's1', reviewId: 'u2', replyId: 'r1'),
    ).called(1);
  });
}
