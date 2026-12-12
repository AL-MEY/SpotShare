import 'package:cloud_firestore/cloud_firestore.dart';

class ReviewDto {
  const ReviewDto({
    required this.authorId,
    required this.rating,
    required this.text,
    required this.createdAt,
    required this.updatedAt,
    required this.replyCount,
    this.highlights = const [],
    this.photoUrls = const [],
  });

  factory ReviewDto.fromFirestore(
    DocumentSnapshot<Map<String, dynamic>> snapshot,
  ) {
    final data = snapshot.data()!;
    // Un seul "now" : sinon l'avis en attente d'écriture paraîtrait modifié.
    final now = DateTime.now();
    return ReviewDto(
      authorId: snapshot.id,
      rating: data['rating'] as int?,
      text: data['text'] as String? ?? '',
      createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? now,
      updatedAt: (data['updatedAt'] as Timestamp?)?.toDate() ?? now,
      replyCount: data['replyCount'] as int? ?? 0,
      highlights: _list(data['highlights']).whereType<String>().toList(),
      photoUrls: [
        for (final photo in _list(data['photos']))
          if (photo is Map && photo['url'] is String) photo['url'] as String,
      ],
    );
  }

  final String authorId;
  final int? rating;
  final String text;
  final DateTime createdAt;
  final DateTime updatedAt;
  final int replyCount;
  final List<String> highlights;
  final List<String> photoUrls;

  static Map<String, Object> content({
    required int rating,
    required String text,
    required List<String> highlights,
    required List<String> photoUrls,
  }) => {
    'rating': rating,
    'text': text,
    'highlights': highlights,
    'photos': [
      for (final url in photoUrls) {'url': url},
    ],
  };
}

List<Object?> _list(Object? value) => value is List ? value : const [];
