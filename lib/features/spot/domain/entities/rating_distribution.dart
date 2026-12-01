class RatingDistribution {
  const RatingDistribution({
    this.oneStar = 0,
    this.twoStars = 0,
    this.threeStars = 0,
    this.fourStars = 0,
    this.fiveStars = 0,
  });

  final int oneStar;
  final int twoStars;
  final int threeStars;
  final int fourStars;
  final int fiveStars;

  int countOf(int stars) => switch (stars) {
    1 => oneStar,
    2 => twoStars,
    3 => threeStars,
    4 => fourStars,
    5 => fiveStars,
    _ => throw ArgumentError.value(stars, 'stars', 'doit être entre 1 et 5'),
  };

  int get total => oneStar + twoStars + threeStars + fourStars + fiveStars;

  double shareOf(int stars) => total == 0 ? 0 : countOf(stars) / total;

  @override
  bool operator ==(Object other) =>
      other is RatingDistribution &&
      other.oneStar == oneStar &&
      other.twoStars == twoStars &&
      other.threeStars == threeStars &&
      other.fourStars == fourStars &&
      other.fiveStars == fiveStars;

  @override
  int get hashCode =>
      Object.hash(oneStar, twoStars, threeStars, fourStars, fiveStars);
}
