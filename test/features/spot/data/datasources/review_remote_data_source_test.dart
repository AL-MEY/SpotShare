import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:spotshare/features/spot/data/datasources/review_remote_data_source.dart';
import 'package:spotshare/features/spot/data/models/review_dto.dart';
import 'package:spotshare/features/spot/domain/entities/review_query.dart';

class _MockStorage extends Mock implements FirebaseStorage {}

void main() {
  late FakeFirebaseFirestore firestore;
  late ReviewRemoteDataSource dataSource;

  setUp(() {
    firestore = FakeFirebaseFirestore();
    dataSource = ReviewRemoteDataSource(firestore, _MockStorage());
  });

  Future<void> seedReview(String uid, int day, {int rating = 3}) =>
      firestore.doc('spots/s1/reviews/$uid').set({
        'rating': rating,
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

  Map<String, Object> content(int rating, String text) => ReviewDto.content(
    rating: rating,
    text: text,
    highlights: const ['calm'],
    photoUrls: const ['https://example.com/a.jpg'],
  );

  test('createReview écrit le contenu et les deux dates serveur', () async {
    await dataSource.createReview('s1', 'u1', content(4, 'Super'));

    final data = (await firestore.doc('spots/s1/reviews/u1').get()).data()!;
    expect(
      data.keys,
      unorderedEquals([
        'rating',
        'text',
        'highlights',
        'photos',
        'createdAt',
        'updatedAt',
      ]),
    );
    expect(data['rating'], 4);
    expect(data['text'], 'Super');
    expect(data['highlights'], ['calm']);
    expect(data['photos'], [
      {'url': 'https://example.com/a.jpg'},
    ]);
    expect(data['createdAt'], isA<Timestamp>());
    expect(data['updatedAt'], isA<Timestamp>());
  });

  test('updateReview conserve createdAt et change rating et text', () async {
    await seedReview('u1', 1);
    final before = (await firestore.doc('spots/s1/reviews/u1').get()).data()!;

    await dataSource.updateReview('s1', 'u1', content(5, 'Mieux'));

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

    final reviews = await dataSource
        .watchReviews('s1', 2, const ReviewQuery())
        .first;

    expect(reviews.map((r) => r.authorId), ['b', 'c']);
  });

  group('watchReviews filtre et trie', () {
    setUp(() async {
      await seedReview('five-old', 1, rating: 5);
      await seedReview('two', 2, rating: 2);
      await seedReview('four', 3, rating: 4);
      await seedReview('five-new', 4, rating: 5);
      await seedReview('three', 5);
    });

    Future<List<String>> ids(ReviewQuery query) async => [
      for (final r in await dataSource.watchReviews('s1', 10, query).first)
        r.authorId,
    ];

    test('5 étoiles, du plus récent au plus ancien', () async {
      expect(await ids(const ReviewQuery(filter: ReviewFilter.fiveStars)), [
        'five-new',
        'five-old',
      ]);
    });

    test('3 étoiles et moins, plus récents', () async {
      expect(await ids(const ReviewQuery(filter: ReviewFilter.threeOrLess)), [
        'three',
        'two',
      ]);
    });

    test('3 étoiles et moins, mieux notés', () async {
      expect(
        await ids(
          const ReviewQuery(
            filter: ReviewFilter.threeOrLess,
            sort: ReviewSort.best,
          ),
        ),
        ['three', 'two'],
      );
    });

    test('tous, mieux notés puis plus récents', () async {
      expect(await ids(const ReviewQuery(sort: ReviewSort.best)), [
        'five-new',
        'five-old',
        'four',
        'three',
        'two',
      ]);
    });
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
