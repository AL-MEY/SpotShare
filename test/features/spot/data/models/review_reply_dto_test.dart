import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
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
