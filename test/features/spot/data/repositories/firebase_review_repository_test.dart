import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:spotshare/core/error/failure.dart';
import 'package:spotshare/core/network/offline_writer.dart';
import 'package:spotshare/features/spot/data/datasources/review_remote_data_source.dart';
import 'package:spotshare/features/spot/data/repositories/firebase_review_repository.dart';
import 'package:spotshare/features/spot/domain/entities/rating.dart';
import 'package:spotshare/features/spot/domain/entities/review_highlight.dart';
import 'package:spotshare/features/spot/domain/entities/review_photo_draft.dart';
import 'package:spotshare/features/spot/domain/entities/review_query.dart';

class _MockRemote extends Mock implements ReviewRemoteDataSource {}

class _MockStorage extends Mock implements FirebaseStorage {}

void main() {
  final online = OfflineWriter(() => true);
  late FakeFirebaseFirestore firestore;
  late FirebaseReviewRepository repository;

  setUp(() {
    firestore = FakeFirebaseFirestore();
    repository = FirebaseReviewRepository(
      ReviewRemoteDataSource(firestore, _MockStorage()),
      online,
    );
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

  test('hors ligne, avis et réponses n\'attendent pas le serveur', () async {
    final remote = _MockRemote();
    final repo = FirebaseReviewRepository(remote, OfflineWriter(() => false));
    Future<void> pending(_) => Completer<void>().future;
    when(() => remote.createReview('s1', 'u1', any())).thenAnswer(pending);
    when(() => remote.addReply('s1', 'u2', 'u1', 'Oui')).thenAnswer(pending);
    when(() => remote.deleteReply('s1', 'u2', 'r1')).thenAnswer(pending);
    when(() => remote.deleteReview('s1', 'u1')).thenAnswer(pending);

    await repo.saveReview(
      spotId: 's1',
      userId: 'u1',
      rating: Rating(4),
      text: 'Super',
      isNew: true,
    );
    await repo.addReply(
      spotId: 's1',
      reviewId: 'u2',
      authorId: 'u1',
      text: 'Oui',
    );
    await repo.deleteReply(spotId: 's1', reviewId: 'u2', replyId: 'r1');
    await repo.deleteReview(spotId: 's1', userId: 'u1');

    verifyInOrder([
      () => remote.createReview('s1', 'u1', any()),
      () => remote.addReply('s1', 'u2', 'u1', 'Oui'),
      () => remote.deleteReply('s1', 'u2', 'r1'),
      () => remote.deleteReview('s1', 'u1'),
    ]);
  });

  test('convertit les erreurs en Failure', () async {
    final remote = _MockRemote();
    final repo = FirebaseReviewRepository(remote, online);
    when(() => remote.watchReviews('s1', 10, const ReviewQuery())).thenAnswer(
      (_) => Stream.error(FirebaseException(plugin: 'f', code: 'unavailable')),
    );
    when(() => remote.createReview('s1', 'u1', any()))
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

  test(
    'saveReview envoie les nouvelles photos puis écrit points forts et URL',
    () async {
      final remote = _MockRemote();
      final repo = FirebaseReviewRepository(
        remote,
        online,
        clock: () => DateTime.fromMillisecondsSinceEpoch(42),
      );
      when(
        () => remote.uploadPhoto(
          spotId: 's1',
          userId: 'u1',
          filePath: '/tmp/b.jpg',
          name: 'photo_42_1',
        ),
      ).thenAnswer((_) async => 'https://example.com/b.jpg');
      when(() => remote.createReview('s1', 'u1', any()))
          .thenAnswer((_) async {});

      await repo.saveReview(
        spotId: 's1',
        userId: 'u1',
        rating: Rating(5),
        text: 'Top',
        isNew: true,
        highlights: const [ReviewHighlight.calm, ReviewHighlight.view],
        photos: const [
          PublishedReviewPhoto('https://example.com/a.jpg'),
          NewReviewPhoto('/tmp/b.jpg'),
        ],
      );

      final content =
          verify(() => remote.createReview('s1', 'u1', captureAny()))
                  .captured
                  .single
              as Map<String, Object>;
      expect(content['highlights'], ['calm', 'view']);
      expect(content['photos'], [
        {'url': 'https://example.com/a.jpg'},
        {'url': 'https://example.com/b.jpg'},
      ]);
    },
  );
}
