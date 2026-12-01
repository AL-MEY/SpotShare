import 'package:cloud_firestore/cloud_firestore.dart';

class ReviewDto {
  const ReviewDto({
    required this.authorId,
    required this.rating,
    required this.text,
    required this.createdAt,
    required this.updatedAt,
    required this.replyCount,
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
    );
  }

  final String authorId;
  final int? rating;
  final String text;
  final DateTime createdAt;
  final DateTime updatedAt;
  final int replyCount;
}
