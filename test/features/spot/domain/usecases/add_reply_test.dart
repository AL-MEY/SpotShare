import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:spotshare/features/spot/domain/repositories/review_repository.dart';
import 'package:spotshare/features/spot/domain/usecases/add_reply.dart';

class _MockReviewRepository extends Mock implements ReviewRepository {}

void main() {
  test('AddReply retire les espaces autour du texte', () async {
    final repository = _MockReviewRepository();
    when(
      () => repository.addReply(
        spotId: any(named: 'spotId'),
        reviewId: any(named: 'reviewId'),
        authorId: any(named: 'authorId'),
        text: any(named: 'text'),
      ),
    ).thenAnswer((_) async {});

    await AddReply(repository)(
      spotId: 's1',
      reviewId: 'u2',
      authorId: 'u1',
      text: '  Oui  ',
    );

    verify(
      () => repository.addReply(
        spotId: 's1',
        reviewId: 'u2',
        authorId: 'u1',
        text: 'Oui',
      ),
    ).called(1);
  });
}
