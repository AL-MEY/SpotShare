import 'package:flutter_test/flutter_test.dart';
import 'package:spotshare/features/spot/domain/entities/review_highlight.dart';
import 'package:spotshare/features/spot/domain/entities/spot_category.dart';
import 'package:spotshare/features/spot/domain/entities/spot_review.dart';

void main() {
  test(
    'chaque catégorie propose des suggestions sans doublon, dans la limite',
    () {
      for (final category in SpotCategory.values) {
        final suggestions = ReviewHighlight.suggestionsFor(category);
        expect(suggestions, isNotEmpty, reason: category.name);
        expect(suggestions.toSet(), hasLength(suggestions.length));
        expect(suggestions.length, lessThanOrEqualTo(SpotReview.maxHighlights));
      }
    },
  );

  test('fromId retrouve une valeur, null pour un id inconnu', () {
    expect(ReviewHighlight.fromId('goodCoffee'), ReviewHighlight.goodCoffee);
    expect(ReviewHighlight.fromId('nope'), isNull);
  });
}
