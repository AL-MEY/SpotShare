import 'package:spotshare/features/spot/domain/entities/rating.dart';

class SpotReview {
  const SpotReview({
    required this.authorId,
    required this.rating,
    required this.text,
    required this.createdAt,
    required this.updatedAt,
    this.replyCount = 0,
  });

  static const maxLength = 500;

  final String authorId;
  final Rating rating;
  final String text;
  final DateTime createdAt;
  final DateTime updatedAt;
  final int replyCount;

  bool get hasText => text.isNotEmpty;

  bool get isEdited => updatedAt.isAfter(createdAt);

  @override
  bool operator ==(Object other) =>
      other is SpotReview &&
      other.authorId == authorId &&
      other.rating == rating &&
      other.text == text &&
      other.createdAt == createdAt &&
      other.updatedAt == updatedAt &&
      other.replyCount == replyCount;

  @override
  int get hashCode =>
      Object.hash(authorId, rating, text, createdAt, updatedAt, replyCount);
}
