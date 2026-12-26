// ignore_for_file: subtype_of_sealed_class

import 'dart:async';
import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:spotshare/features/spot_editor/data/datasources/spot_editor_remote_data_source.dart';
import 'package:spotshare/features/spot_editor/data/models/spot_write_dto.dart';

// Le faux Firestore ne connaît pas waitForPendingWrites. Par défaut, rien n'attend d'être envoyé.
class _Firestore extends FakeFirebaseFirestore {
  Future<void> pendingWrites = Future.value();

  @override
  Future<void> waitForPendingWrites() => pendingWrites;
}

class _MockStorage extends Mock implements FirebaseStorage {}

class _MockReference extends Mock implements Reference {}

class _FakeTaskSnapshot extends Fake implements TaskSnapshot {}

class _CompletedUploadTask extends Fake implements UploadTask {
  final _done = Future<TaskSnapshot>.value(_FakeTaskSnapshot());

  @override
  Future<R> then<R>(
    FutureOr<R> Function(TaskSnapshot) onValue, {
    Function? onError,
  }) => _done.then(onValue, onError: onError);
}

const _dto = SpotWriteDto(
  title: 'Café du coin',
  description: 'Un café tranquille',
  category: 'cafe',
  address: '1 rue de Rivoli',
  location: GeoPoint(48.8566, 2.3522),
  media: [SpotMediaWriteDto.photo('https://example.com/p.jpg')],
  tags: ['calme'],
);

void main() {
  late _Firestore firestore;
  late _MockStorage storage;
  late SpotEditorRemoteDataSource dataSource;

  setUpAll(() {
    registerFallbackValue(File(''));
    registerFallbackValue(SettableMetadata());
  });

  setUp(() {
    firestore = _Firestore();
    storage = _MockStorage();
    dataSource = SpotEditorRemoteDataSource(firestore, storage);
  });

  Future<Map<String, dynamic>?> read(String id) async =>
      (await firestore.doc('spots/$id').get()).data();

  test(
    'newSpotId donne un id différent à chaque appel, sans rien écrire',
    () async {
      final first = dataSource.newSpotId();
      final second = dataSource.newSpotId();

      expect(first, isNotEmpty);
      expect(first, isNot(second));
      expect((await firestore.collection('spots').get()).docs, isEmpty);
    },
  );

  test('spotExists dit si le document est déjà publié', () async {
    await dataSource.createSpot('s1', _dto, authorId: 'uid');

    expect(await dataSource.spotExists('s1'), isTrue);
    expect(await dataSource.spotExists('ghost'), isFalse);
  });

  test('spotExists abandonne si des écritures restent bloquées', () async {
    final offline = SpotEditorRemoteDataSource(
      firestore..pendingWrites = Completer<void>().future,
      storage,
      serverTimeout: Duration.zero,
    );

    await expectLater(
      offline.spotExists('s1'),
      throwsA(isA<TimeoutException>()),
    );
  });

  test('createSpot écrit le document sous l\'id demandé', () async {
    await dataSource.createSpot('s1', _dto, authorId: 'uid');

    final data = (await read('s1'))!;
    expect(data['title'], 'Café du coin');
    expect(data['authorId'], 'uid');
    expect(data['createdAt'], isA<Timestamp>());
    expect(data['updatedAt'], isA<Timestamp>());
    expect(data.containsKey('geohash'), isFalse);
  });

  test(
    'updateSpot change le contenu sans toucher aux champs serveur',
    () async {
      final createdAt = Timestamp.fromDate(DateTime(2026, 11));
      await firestore.doc('spots/s1').set({
        'title': 'Ancien titre',
        'authorId': 'uid',
        'createdAt': createdAt,
        'geohash': 'u09tunq6q',
        'ratingCount': 3,
      });

      await dataSource.updateSpot('s1', _dto);

      final data = (await read('s1'))!;
      expect(data['title'], 'Café du coin');
      expect(data['authorId'], 'uid');
      expect(data['createdAt'], createdAt);
      expect(data['geohash'], 'u09tunq6q');
      expect(data['ratingCount'], 3);
    },
  );

  test('deleteSpot supprime le document', () async {
    await dataSource.createSpot('s1', _dto, authorId: 'uid');

    await dataSource.deleteSpot('s1');

    expect(await read('s1'), isNull);
  });

  test(
    'uploadPhoto envoie dans le dossier de l\'auteur et renvoie l\'URL',
    () async {
      final reference = _MockReference();
      when(() => storage.ref(any())).thenReturn(reference);
      when(() => reference.putFile(any(), any()))
          .thenAnswer((_) => _CompletedUploadTask());
      when(reference.getDownloadURL).thenAnswer((_) async => 'https://up/0');

      final url = await dataSource.uploadPhoto(
        authorId: 'uid',
        spotId: 's1',
        filePath: '/tmp/photo.JPG',
        name: 'photo_0',
      );

      expect(url, 'https://up/0');
      verify(() => storage.ref('spots/uid/s1/photo_0.jpg')).called(1);
      final metadata =
          verify(() => reference.putFile(any(), captureAny())).captured.single
              as SettableMetadata;
      expect(metadata.contentType, 'image/jpeg');
    },
  );

  test('uploadPhoto annonce le bon type pour un PNG annoté', () async {
    final reference = _MockReference();
    when(() => storage.ref(any())).thenReturn(reference);
    when(() => reference.putFile(any(), any()))
        .thenAnswer((_) => _CompletedUploadTask());
    when(reference.getDownloadURL).thenAnswer((_) async => 'https://up/1');

    await dataSource.uploadPhoto(
      authorId: 'uid',
      spotId: 's1',
      filePath: '/tmp/annotated.png',
      name: 'photo_1',
    );

    verify(() => storage.ref('spots/uid/s1/photo_1.png')).called(1);
    final metadata =
        verify(() => reference.putFile(any(), captureAny())).captured.single
            as SettableMetadata;
    expect(metadata.contentType, 'image/png');
  });
}
