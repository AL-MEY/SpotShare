import 'package:flutter_test/flutter_test.dart';
import 'package:spotshare/features/spot/domain/entities/rating_distribution.dart';

void main() {
  const distribution = RatingDistribution(
    oneStar: 1,
    threeStars: 1,
    fourStars: 2,
    fiveStars: 6,
  );

  test('compte les avis par note et au total', () {
    expect(distribution.countOf(5), 6);
    expect(distribution.countOf(2), 0);
    expect(distribution.total, 10);
  });

  test('donne la part de chaque note', () {
    expect(distribution.shareOf(5), 0.6);
    expect(distribution.shareOf(2), 0);
  });

  test('sans avis, chaque part vaut 0', () {
    expect(const RatingDistribution().shareOf(5), 0);
  });

  test('refuse une note hors de 1 à 5', () {
    expect(() => distribution.countOf(6), throwsArgumentError);
  });

  test('égalité par valeur', () {
    expect(
      const RatingDistribution(fiveStars: 1),
      const RatingDistribution(fiveStars: 1),
    );
    expect(
      const RatingDistribution(fiveStars: 1),
      isNot(const RatingDistribution(fourStars: 1)),
    );
  });
}
