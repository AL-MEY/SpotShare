import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:spotshare/features/spot_editor/data/datasources/pending_spot_local_data_source.dart';
import 'package:spotshare/features/spot_editor/data/repositories/local_pending_spot_repository.dart';
import 'package:spotshare/features/spot_editor/domain/entities/draft_media.dart';
import 'package:spotshare/features/spot_editor/domain/entities/pending_spot.dart';

import '../../../../helpers/spot_draft_fixtures.dart';

void main() {
  late Directory documents;
  late File photo;

  // Un nouveau repository sur le même dossier : ce que retrouve l'app après un redémarrage.
  LocalPendingSpotRepository open() => LocalPendingSpotRepository(
    PendingSpotLocalDataSource(() async => documents),
  );

  setUp(() async {
    documents = await Directory.systemTemp.createTemp('pending_spots_test');
    addTearDown(() => documents.delete(recursive: true));
    // La photo « choisie » : un fichier ailleurs, comme dans le cache de l'app.
    photo = File('${documents.path}/picked.JPG');
    await photo.writeAsBytes([1, 2, 3]);
  });

  PendingSpot pending({String spotId = 'p1'}) => buildPending(
    spotId: spotId,
    draft: buildDraft(media: [LocalPhoto(photo.path)]),
  );

  String keptPath(PendingSpot spot) =>
      (spot.draft.media.single as LocalPhoto).path;

  test('une file jamais écrite est vide', () async {
    expect(await open().load(), isEmpty);
  });

  test('add garde une copie de la photo dans le dossier du spot', () async {
    final stored = await open().add(pending());

    final copy = File(keptPath(stored));
    expect(copy.path, isNot(photo.path));
    expect(
      copy.path.replaceAll(r'\', '/'),
      endsWith('pending_spots/p1/photo_0.jpg'),
    );
    expect(await copy.readAsBytes(), [1, 2, 3]);
  });

  test('la file survit à un redémarrage, à l\'identique', () async {
    final stored = await open().add(pending());

    expect(await open().load(), [stored]);
  });

  test('add range les spots du plus ancien au plus récent', () async {
    final repository = open();

    await repository.add(pending());
    await repository.add(pending(spotId: 'p2'));

    expect((await repository.load()).map((s) => s.spotId), ['p1', 'p2']);
  });

  test('deux ajouts lancés en même temps sont tous les deux gardés', () async {
    final repository = open();

    await Future.wait([
      repository.add(pending()),
      repository.add(pending(spotId: 'p2')),
    ]);

    expect(await repository.load(), hasLength(2));
  });

  test('update remplace le spot de même id', () async {
    final repository = open();
    final stored = await repository.add(pending());

    await repository.update(
      stored.copyWith(status: PendingSpotStatus.needsLocation),
    );

    final reloaded = (await open().load()).single;
    expect(reloaded.status, PendingSpotStatus.needsLocation);
    expect(reloaded.draft, stored.draft);
  });

  test('setStatus change le statut du spot demandé', () async {
    final repository = open();
    await repository.add(pending());
    await repository.add(pending(spotId: 'p2'));

    await repository.setStatus('p2', PendingSpotStatus.failed);

    final spots = await open().load();
    expect(spots.first.status, PendingSpotStatus.waiting);
    expect(spots.last.status, PendingSpotStatus.failed);
  });

  test('remove retire le spot et efface ses photos gardées', () async {
    final repository = open();
    final stored = await repository.add(pending());

    await repository.remove('p1');

    expect(await open().load(), isEmpty);
    expect(File(keptPath(stored)).existsSync(), isFalse);
    expect(photo.existsSync(), isTrue);
  });

  test('watch émet la file puis chaque changement', () async {
    final repository = open();
    final seen = <int>[];
    final subscription = repository.watch().listen((s) => seen.add(s.length));
    addTearDown(subscription.cancel);
    await pumpEventQueue();

    await repository.add(pending());
    await repository.remove('p1');
    await pumpEventQueue();

    expect(seen, [0, 1, 0]);
  });

  test('un fichier de file illisible est traité comme une file vide', () async {
    final folder = await Directory('${documents.path}/pending_spots')
        .create(recursive: true);
    await File('${folder.path}/queue.json').writeAsString('{pas du json');

    expect(await open().load(), isEmpty);
  });
}
