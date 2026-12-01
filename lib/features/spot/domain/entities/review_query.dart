enum ReviewFilter {
  all,
  fiveStars,
  fourStars,
  threeOrLess;

  List<int> get ratings => switch (this) {
    all => const [1, 2, 3, 4, 5],
    fiveStars => const [5],
    fourStars => const [4],
    threeOrLess => const [1, 2, 3],
  };
}

enum ReviewSort { recent, best }

class ReviewQuery {
  const ReviewQuery({
    this.filter = ReviewFilter.all,
    this.sort = ReviewSort.recent,
  });

  final ReviewFilter filter;
  final ReviewSort sort;

  ReviewQuery copyWith({ReviewFilter? filter, ReviewSort? sort}) =>
      ReviewQuery(filter: filter ?? this.filter, sort: sort ?? this.sort);

  @override
  bool operator ==(Object other) =>
      other is ReviewQuery && other.filter == filter && other.sort == sort;

  @override
  int get hashCode => Object.hash(filter, sort);
}
