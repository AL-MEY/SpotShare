import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:spotshare/core/error/failure.dart';
import 'package:spotshare/features/spot/domain/entities/spot_media.dart';
import 'package:spotshare/features/spot_editor/data/datasources/spot_editor_remote_data_source.dart';
import 'package:spotshare/features/spot_editor/data/models/spot_write_dto.dart';
import 'package:spotshare/features/spot_editor/data/repositories/firebase_spot_editor_repository.dart';
import 'package:spotshare/features/spot_editor/domain/entities/draft_media.dart';

import '../../../../helpers/spot_draft_fixtures.dart';

class _MockRemote extends Mock implements SpotEditorRemoteDataSource {}

const _online = ExistingMedia(SpotPhoto(url: 'https://example.com/p.jpg'));

void main() {
  late _MockRemote remote;
  late FirebaseSpotEditorRepository repository;

  setUpAll(() {
    registerFallbackValue(
      const SpotWriteDto(
        title: '',
        description: '',
        category: 'other',
        address: '',
        location: GeoPoint(0, 0),
        media: [],
        tags: [],
      ),
    );
  });

  setUp(() {
    remote = _MockRemote();
    repository = FirebaseSpotEditorRepository(
      remote,
      now: () => DateTime.fromMillisecondsSinceEpoch(1700),
    );
    when(
      () => remote.uploadPhoto(
        authorId: any(named: 'authorId'),
        spotId: any(named: 'spotId'),
        filePath: any(named: 'filePath'),
        name: any(named: 'name'),
      ),
    ).thenAnswer(
      (invocation) async => 'https://up/${invocation.namedArguments[#name]}',
    );
    when(
      () => remote.createSpot(any(), any(), authorId: any(named: 'authorId')),
    ).thenAnswer((_) async {});
    when(() => remote.updateSpot(any(), any())).thenAnswer((_) async {});
    when(() => remote.deleteSpot(any())).thenAnswer((_) async {});
  });

  SpotWriteDto created() =>
      verify(
            () => remote.createSpot(
              's1',
              captureAny(),
              authorId: any(named: 'authorId'),
            ),
          ).captured.single
          as SpotWriteDto;

  test('newSpotId vient de la source de données', () {
    when(remote.newSpotId).thenReturn('abc');

    expect(repository.newSpotId(), 'abc');
  });

  test('spotExists vient de la source de données', () async {
    when(() => remote.spotExists('s1')).thenAnswer((_) async => true);

    expect(await repository.spotExists('s1'), isTrue);
  });

  test('spotExists convertit une panne réseau en NetworkFailure', () {
    when(() => remote.spotExists(any())).thenThrow(
      FirebaseException(plugin: 'cloud_firestore', code: 'unavailable'),
    );

    expect(repository.spotExists('s1'), throwsA(isA<NetworkFailure>()));
  });

  group('createSpot', () {
    test('envoie les photos puis écrit le document avec leurs URL', () async {
      final draft = buildDraft(
        media: const [LocalPhoto('/tmp/a.jpg'), LocalPhoto('/tmp/b.png')],
      );

      await repository.createSpot('s1', draft, authorId: 'uid');

      verifyInOrder([
        () => remote.uploadPhoto(
          authorId: 'uid',
          spotId: 's1',
          filePath: '/tmp/a.jpg',
          name: 'photo_0',
        ),
        () => remote.uploadPhoto(
          authorId: 'uid',
          spotId: 's1',
          filePath: '/tmp/b.png',
          name: 'photo_1',
        ),
        () => remote.createSpot('s1', any(), authorId: 'uid'),
      ]);
    });

    test('écrit les URL dans l\'ordre des médias du brouillon', () async {
      final draft = buildDraft(
        media: const [LocalPhoto('/tmp/a.jpg'), _online],
      );

      await repository.createSpot('s1', draft, authorId: 'uid');

      expect(created().media.map((m) => m.url), [
        'https://up/photo_0',
        'https://example.com/p.jpg',
      ]);
    });

    test('rejouer le même envoi réutilise les mêmes noms de fichier', () async {
      final draft = buildDraft();

      await repository.createSpot('s1', draft, authorId: 'uid');
      await repository.createSpot('s1', draft, authorId: 'uid');

      verify(
        () => remote.uploadPhoto(
          authorId: 'uid',
          spotId: 's1',
          filePath: '/tmp/photo1.jpg',
          name: 'photo_0',
        ),
      ).called(2);
    });

    test('n\'écrit rien si l\'envoi d\'une photo échoue', () async {
      when(
        () => remote.uploadPhoto(
          authorId: any(named: 'authorId'),
          spotId: any(named: 'spotId'),
          filePath: any(named: 'filePath'),
          name: any(named: 'name'),
        ),
      ).thenThrow(
        FirebaseException(plugin: 'firebase_storage', code: 'unauthorized'),
      );

      final result = repository.createSpot('s1', buildDraft(), authorId: 'uid');

      await expectLater(result, throwsA(isA<PermissionFailure>()));
      verifyNever(
        () => remote.createSpot(any(), any(), authorId: any(named: 'authorId')),
      );
    });

    test('convertit une erreur Firestore en Failure', () async {
      when(
        () => remote.createSpot(any(), any(), authorId: any(named: 'authorId')),
      ).thenThrow(
        FirebaseException(plugin: 'cloud_firestore', code: 'unavailable'),
      );

      final result = repository.createSpot('s1', buildDraft(), authorId: 'uid');

      await expectLater(result, throwsA(isA<NetworkFailure>()));
    });
  });

  group('updateSpot', () {
    test('n\'envoie que les nouvelles photos, sous un nom horodaté', () async {
      final draft = buildDraft(
        media: const [_online, LocalPhoto('/tmp/new.jpg')],
      );

      await repository.updateSpot('s1', draft, authorId: 'uid');

      verify(
        () => remote.uploadPhoto(
          authorId: 'uid',
          spotId: 's1',
          filePath: '/tmp/new.jpg',
          name: 'photo_1700_1',
        ),
      ).called(1);
      final dto =
          verify(() => remote.updateSpot('s1', captureAny())).captured.single
              as SpotWriteDto;
      expect(dto.media.map((m) => m.url), [
        'https://example.com/p.jpg',
        'https://up/photo_1700_1',
      ]);
    });

    test(
      'n\'envoie aucun fichier quand toutes les photos sont en ligne',
      () async {
        final draft = buildDraft(media: const [_online]);

        await repository.updateSpot('s1', draft, authorId: 'uid');

        verifyNever(
          () => remote.uploadPhoto(
            authorId: any(named: 'authorId'),
            spotId: any(named: 'spotId'),
            filePath: any(named: 'filePath'),
            name: any(named: 'name'),
          ),
        );
        verify(() => remote.updateSpot('s1', any())).called(1);
      },
    );

    test('convertit un refus des règles en PermissionFailure', () async {
      when(() => remote.updateSpot(any(), any())).thenThrow(
        FirebaseException(plugin: 'cloud_firestore', code: 'permission-denied'),
      );

      final result = repository.updateSpot('s1', buildDraft(), authorId: 'uid');

      await expectLater(result, throwsA(isA<PermissionFailure>()));
    });
  });

  group('deleteSpot', () {
    test('supprime le document du spot', () async {
      await repository.deleteSpot('s1');

      verify(() => remote.deleteSpot('s1')).called(1);
    });

    test('convertit un refus des règles en PermissionFailure', () async {
      when(() => remote.deleteSpot(any())).thenThrow(
        FirebaseException(plugin: 'cloud_firestore', code: 'permission-denied'),
      );

      final result = repository.deleteSpot('s1');

      await expectLater(result, throwsA(isA<PermissionFailure>()));
    });
  });
}
