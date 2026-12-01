import 'package:spotshare/core/collection/list_equals.dart';
import 'package:spotshare/features/spot/domain/entities/rating.dart';
import 'package:spotshare/features/spot/domain/entities/review_highlight.dart';

class SpotReview {
  const SpotReview({
    required this.authorId,
    required this.rating,
    required this.text,
    required this.createdAt,
    required this.updatedAt,
    this.replyCount = 0,
    this.highlights = const [],
    this.photos = const [],
  });

  static const maxLength = 500;
  static const maxHighlights = 6;
  static const maxPhotos = 4;

  final String authorId;
  final Rating rating;
  final String text;
  final DateTime createdAt;
  final DateTime updatedAt;
  final int replyCount;
  final List<ReviewHighlight> highlights;
  final List<String> photos;

  bool get hasText => text.isNotEmpty;

  bool get hasPhotos => photos.isNotEmpty;

  bool get isEdited => updatedAt.isAfter(createdAt);

  @override
  bool operator ==(Object other) =>
      other is SpotReview &&
      other.authorId == authorId &&
      other.rating == rating &&
      other.text == text &&
      other.createdAt == createdAt &&
      other.updatedAt == updatedAt &&
      other.replyCount == replyCount &&
      listEquals(other.highlights, highlights) &&
      listEquals(other.photos, photos);

  @override
  int get hashCode => Object.hash(
    authorId,
    rating,
    text,
    createdAt,
    updatedAt,
    replyCount,
    Object.hashAll(highlights),
    Object.hashAll(photos),
  );
}
