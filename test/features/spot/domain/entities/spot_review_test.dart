import 'package:flutter_test/flutter_test.dart';
import 'package:spotshare/features/spot/domain/entities/rating.dart';
import 'package:spotshare/features/spot/domain/entities/spot_review.dart';

SpotReview _review({String text = 'Top', DateTime? updatedAt}) => SpotReview(
  authorId: 'u1',
  rating: Rating(4),
  text: text,
  createdAt: DateTime(2026, 11),
  updatedAt: updatedAt ?? DateTime(2026, 11),
);

void main() {
  test('SpotReview n\'est pas modifié si updatedAt égale createdAt', () {
    expect(_review().isEdited, isFalse);
  });

  test('SpotReview est modifié si updatedAt est après createdAt', () {
    expect(_review(updatedAt: DateTime(2026, 11, 2)).isEdited, isTrue);
  });

  test('SpotReview sans message n\'a pas de texte', () {
    expect(_review(text: '').hasText, isFalse);
    expect(_review().hasText, isTrue);
  });
}
