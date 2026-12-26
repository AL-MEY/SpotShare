import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:spotshare/core/error/failure.dart';
import 'package:spotshare/core/network/offline_writer.dart';

void main() {
  final refused = FirebaseException(plugin: 'f', code: 'permission-denied');

  test('en ligne, attend la réponse du serveur', () async {
    final server = Completer<void>();
    var done = false;
    final write = OfflineWriter(() => true)(() => server.future)
        .then((_) => done = true);

    await pumpEventQueue();
    expect(done, isFalse);

    server.complete();
    await write;
    expect(done, isTrue);
  });

  test('hors ligne, n\'attend pas le serveur', () async {
    var sent = false;

    await OfflineWriter(() => false)(() {
      sent = true;
      return Completer<void>().future;
    });

    expect(sent, isTrue);
  });

  test('connecté sans internet, n\'attend que le délai prévu', () async {
    final write = OfflineWriter(() => true, patience: Duration.zero);

    await expectLater(write(() => Completer<void>().future), completes);
  });

  test('en ligne, un refus annule puis lève une Failure', () async {
    var undone = false;

    await expectLater(
      OfflineWriter(() => true)(
        () => Future.error(refused),
        undo: () async => undone = true,
      ),
      throwsA(isA<PermissionFailure>()),
    );

    expect(undone, isTrue);
  });

  test('un refus au retour du réseau annule sans lever d\'erreur', () async {
    final server = Completer<void>();
    var undone = false;
    await OfflineWriter(() => false)(
      () => server.future,
      undo: () async => undone = true,
    );

    server.completeError(refused);
    await pumpEventQueue();

    expect(undone, isTrue);
  });
}
