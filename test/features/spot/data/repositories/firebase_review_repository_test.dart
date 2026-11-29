import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:spotshare/core/error/failure.dart';
import 'package:spotshare/features/spot/data/datasources/review_remote_data_source.dart';
import 'package:spotshare/features/spot/data/repositories/firebase_review_repository.dart';
import 'package:spotshare/features/spot/domain/entities/rating.dart';

class _MockRemote extends Mock implements ReviewRemoteDataSource {}

void main() {
  late FakeFirebaseFirestore firestore;
  late FirebaseReviewRepository repository;

  setUp(() {
    firestore = FakeFirebaseFirestore();
    repository = FirebaseReviewRepository(ReviewRemoteDataSource(firestore));
  });

  Map<String, dynamic> review(Object? rating, int day) => {
    'rating': rating,
    'text': 'avis',
    'createdAt': Timestamp.fromDate(DateTime(2026, 11, day)),
    'updatedAt': Timestamp.fromDate(DateTime(2026, 11, day)),
  };

  test('ignore un avis mal formé dans le flux', () async {
    await firestore.doc('spots/s1/reviews/ok').set(review(4, 2));
    await firestore.doc('spots/s1/reviews/bad').set(review(9, 1));
    await firestore.doc('spots/s1/reviews/none').set({'text': 'x'});

    final reviews = await repository.watchReviews('s1', limit: 10).first;

    expect(reviews.map((r) => r.authorId), ['ok']);
  });

  test('watchMyReview émet null si l’avis est mal formé', () async {
    await firestore.doc('spots/s1/reviews/u1').set(review(0, 1));

    expect(
      await repository.watchMyReview(spotId: 's1', userId: 'u1').first,
      isNull,
    );
  });

  test('ignore une réponse mal formée dans le flux', () async {
    final col = firestore.collection('spots/s1/reviews/u1/replies');
    await col.add({
      'authorId': 'u2',
      'text': 'Merci',
      'createdAt': Timestamp.now(),
    });
    await col.add({'authorId': 'u2', 'createdAt': Timestamp.now()});

    final replies = await repository
        .watchReplies(spotId: 's1', reviewId: 'u1', limit: 10)
        .first;

    expect(replies.map((r) => r.text), ['Merci']);
  });

  test('saveReview(isNew: true) crée l’avis', () async {
    await repository.saveReview(
      spotId: 's1',
      userId: 'u1',
      rating: Rating(4),
      text: 'Super',
      isNew: true,
    );

    final data = (await firestore.doc('spots/s1/reviews/u1').get()).data()!;
    expect(data['createdAt'], isA<Timestamp>());
  });

  test('saveReview(isNew: false) n’écrit pas createdAt', () async {
    await firestore.doc('spots/s1/reviews/u1').set(review(3, 1));
    final before = (await firestore.doc('spots/s1/reviews/u1').get()).data()!;

    await repository.saveReview(
      spotId: 's1',
      userId: 'u1',
      rating: Rating(5),
      text: 'Mieux',
      isNew: false,
    );

    final after = (await firestore.doc('spots/s1/reviews/u1').get()).data()!;
    expect(after['createdAt'], before['createdAt']);
    expect(after['rating'], 5);
  });

  test('ajoute et supprime une réponse, supprime un avis', () async {
    await firestore.doc('spots/s1/reviews/u1').set(review(3, 1));

    await repository.addReply(
      spotId: 's1',
      reviewId: 'u1',
      authorId: 'u2',
      text: 'Merci',
    );
    final col = firestore.collection('spots/s1/reviews/u1/replies');
    final replyId = (await col.get()).docs.single.id;
    await repository.deleteReply(
      spotId: 's1',
      reviewId: 'u1',
      replyId: replyId,
    );
    await repository.deleteReview(spotId: 's1', userId: 'u1');

    expect((await col.get()).docs, isEmpty);
    expect((await firestore.doc('spots/s1/reviews/u1').get()).exists, isFalse);
  });

  test('convertit les erreurs en Failure', () async {
    final remote = _MockRemote();
    final repo = FirebaseReviewRepository(remote);
    when(() => remote.watchReviews('s1', 10)).thenAnswer(
      (_) => Stream.error(FirebaseException(plugin: 'f', code: 'unavailable')),
    );
    when(() => remote.createReview('s1', 'u1', 4, 'x'))
        .thenThrow(FirebaseException(plugin: 'f', code: 'permission-denied'));

    expect(
      repo.watchReviews('s1', limit: 10),
      emitsError(isA<NetworkFailure>()),
    );
    await expectLater(
      repo.saveReview(
        spotId: 's1',
        userId: 'u1',
        rating: Rating(4),
        text: 'x',
        isNew: true,
      ),
      throwsA(isA<PermissionFailure>()),
    );
  });
}
