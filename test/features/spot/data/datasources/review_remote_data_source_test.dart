import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:spotshare/features/spot/data/datasources/review_remote_data_source.dart';

void main() {
  late FakeFirebaseFirestore firestore;
  late ReviewRemoteDataSource dataSource;

  setUp(() {
    firestore = FakeFirebaseFirestore();
    dataSource = ReviewRemoteDataSource(firestore);
  });

  Future<void> seedReview(String uid, int day) =>
      firestore.doc('spots/s1/reviews/$uid').set({
        'rating': 3,
        'text': 'avis $uid',
        'createdAt': Timestamp.fromDate(DateTime(2026, 11, day)),
        'updatedAt': Timestamp.fromDate(DateTime(2026, 11, day)),
      });

  Future<void> seedReply(String id, int day) =>
      firestore.doc('spots/s1/reviews/u1/replies/$id').set({
        'authorId': 'u2',
        'text': 'réponse $id',
        'createdAt': Timestamp.fromDate(DateTime(2026, 11, day)),
      });

  test('createReview écrit rating, text et les deux dates serveur', () async {
    await dataSource.createReview('s1', 'u1', 4, 'Super');

    final data = (await firestore.doc('spots/s1/reviews/u1').get()).data()!;
    expect(
      data.keys,
      unorderedEquals(['rating', 'text', 'createdAt', 'updatedAt']),
    );
    expect(data['rating'], 4);
    expect(data['text'], 'Super');
    expect(data['createdAt'], isA<Timestamp>());
    expect(data['updatedAt'], isA<Timestamp>());
  });

  test('updateReview conserve createdAt et change rating et text', () async {
    await seedReview('u1', 1);
    final before = (await firestore.doc('spots/s1/reviews/u1').get()).data()!;

    await dataSource.updateReview('s1', 'u1', 5, 'Mieux');

    final after = (await firestore.doc('spots/s1/reviews/u1').get()).data()!;
    expect(after['createdAt'], before['createdAt']);
    expect(after['rating'], 5);
    expect(after['text'], 'Mieux');
  });

  test('watchReview émet null puis l’avis de l’utilisateur', () async {
    expect(await dataSource.watchReview('s1', 'u1').first, isNull);

    await seedReview('u1', 1);

    final dto = await dataSource.watchReview('s1', 'u1').first;
    expect(dto!.authorId, 'u1');
    expect(dto.rating, 3);
  });

  test('watchReviews trie du plus récent au plus ancien, limité', () async {
    await seedReview('a', 1);
    await seedReview('b', 3);
    await seedReview('c', 2);

    final reviews = await dataSource.watchReviews('s1', 2).first;

    expect(reviews.map((r) => r.authorId), ['b', 'c']);
  });

  test('deleteReview supprime l’avis', () async {
    await seedReview('u1', 1);

    await dataSource.deleteReview('s1', 'u1');

    expect((await firestore.doc('spots/s1/reviews/u1').get()).exists, isFalse);
  });

  test('watchReplies trie du plus ancien au plus récent, limité', () async {
    await seedReply('r1', 3);
    await seedReply('r2', 1);
    await seedReply('r3', 2);

    final replies = await dataSource.watchReplies('s1', 'u1', 2).first;

    expect(replies.map((r) => r.id), ['r2', 'r3']);
  });

  test('addReply puis deleteReply', () async {
    await dataSource.addReply('s1', 'u1', 'u2', 'Merci');

    final col = firestore.collection('spots/s1/reviews/u1/replies');
    final docs = (await col.get()).docs;
    expect(docs, hasLength(1));
    expect(
      docs.single.data().keys,
      unorderedEquals(['authorId', 'text', 'createdAt']),
    );
    expect(docs.single.data()['authorId'], 'u2');
    expect(docs.single.data()['text'], 'Merci');

    await dataSource.deleteReply('s1', 'u1', docs.single.id);

    expect((await col.get()).docs, isEmpty);
  });
}
