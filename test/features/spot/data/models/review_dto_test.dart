import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:spotshare/features/spot/data/models/review_dto.dart';
import 'package:spotshare/features/spot/data/models/review_reply_dto.dart';

void main() {
  late FakeFirebaseFirestore firestore;

  setUp(() => firestore = FakeFirebaseFirestore());

  Future<DocumentSnapshot<Map<String, dynamic>>> snapshot(
    String path,
    Map<String, dynamic> data,
  ) async {
    await firestore.doc(path).set(data);
    return firestore.doc(path).get();
  }

  test('lit un avis complet, l’id du document est l’auteur', () async {
    final createdAt = DateTime(2026, 11);
    final updatedAt = DateTime(2026, 11, 2);
    final dto = ReviewDto.fromFirestore(
      await snapshot('spots/s1/reviews/u1', {
        'rating': 4,
        'text': 'Super',
        'createdAt': Timestamp.fromDate(createdAt),
        'updatedAt': Timestamp.fromDate(updatedAt),
        'replyCount': 3,
      }),
    );

    expect(dto.authorId, 'u1');
    expect(dto.rating, 4);
    expect(dto.text, 'Super');
    expect(dto.createdAt, createdAt);
    expect(dto.updatedAt, updatedAt);
    expect(dto.replyCount, 3);
  });

  test('un avis sans texte ni replyCount donne "" et 0', () async {
    final dto = ReviewDto.fromFirestore(
      await snapshot('spots/s1/reviews/u1', {'rating': 5}),
    );

    expect(dto.text, '');
    expect(dto.replyCount, 0);
  });

  test('sans timestamps (écriture locale), createdAt == updatedAt', () async {
    final dto = ReviewDto.fromFirestore(
      await snapshot('spots/s1/reviews/u1', {'rating': 5}),
    );

    expect(dto.createdAt, dto.updatedAt);
  });

  test('sans updatedAt seul, createdAt reste celui stocké', () async {
    final createdAt = DateTime(2026, 11);
    final dto = ReviewDto.fromFirestore(
      await snapshot('spots/s1/reviews/u1', {
        'rating': 5,
        'createdAt': Timestamp.fromDate(createdAt),
      }),
    );

    expect(dto.createdAt, createdAt);
    expect(dto.updatedAt.isAfter(createdAt), isTrue);
  });

  test('un avis sans rating donne rating null', () async {
    final dto = ReviewDto.fromFirestore(
      await snapshot('spots/s1/reviews/u1', {'text': 'x'}),
    );

    expect(dto.rating, isNull);
  });

  test('lit une réponse, champs absents tolérés', () async {
    final createdAt = DateTime(2026, 11);
    final full = ReviewReplyDto.fromFirestore(
      await snapshot('spots/s1/reviews/u1/replies/r1', {
        'authorId': 'u2',
        'text': 'Merci',
        'createdAt': Timestamp.fromDate(createdAt),
      }),
    );
    final empty = ReviewReplyDto.fromFirestore(
      await snapshot('spots/s1/reviews/u1/replies/r2', {}),
    );

    expect(full.id, 'r1');
    expect(full.authorId, 'u2');
    expect(full.text, 'Merci');
    expect(full.createdAt, createdAt);
    expect(empty.authorId, isNull);
    expect(empty.text, isNull);
  });
}
