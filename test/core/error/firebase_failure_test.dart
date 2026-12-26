import 'dart:async';

import 'package:firebase_core/firebase_core.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:spotshare/core/error/failure.dart';
import 'package:spotshare/core/error/firebase_failure.dart';

FirebaseException _firebase(String code) =>
    FirebaseException(plugin: 'test', code: code);

void main() {
  test('convertit les codes Firebase communs en Failure typée', () {
    expect(failureFrom(_firebase('unavailable')), isA<NetworkFailure>());
    expect(
      failureFrom(_firebase('network-request-failed')),
      isA<NetworkFailure>(),
    );
    expect(
      failureFrom(_firebase('unauthenticated')),
      isA<UnauthenticatedFailure>(),
    );
    expect(
      failureFrom(_firebase('permission-denied')),
      isA<PermissionFailure>(),
    );
    expect(failureFrom(_firebase('not-found')), isA<NotFoundFailure>());
  });

  test('un envoi abandonné faute de réseau est une panne réseau', () {
    expect(
      failureFrom(_firebase('retry-limit-exceeded')),
      isA<NetworkFailure>(),
    );
    expect(failureFrom(TimeoutException('trop long')), isA<NetworkFailure>());
  });

  test('laisse passer une Failure déjà typée', () {
    const failure = NotFoundFailure();

    expect(failureFrom(failure), same(failure));
  });

  test('renvoie UnknownFailure avec la cause pour le reste', () {
    final error = StateError('boom');

    final failure = failureFrom(error);

    expect(failure, isA<UnknownFailure>());
    expect((failure as UnknownFailure).cause, same(error));
  });

  test('signale les erreurs inconnues, pas les erreurs attendues', () {
    final reported = <Object>[];
    onUnknownFailure = (error, _) => reported.add(error);
    addTearDown(() => onUnknownFailure = null);
    final error = StateError('boom');

    failureFrom(_firebase('unavailable'));
    failureFrom(const NotFoundFailure());
    failureFrom(error);

    expect(reported, [same(error)]);
  });

  test("transmet la pile d'origine d'une erreur inconnue", () {
    StackTrace? reported;
    onUnknownFailure = (_, stack) => reported = stack;
    addTearDown(() => onUnknownFailure = null);
    final origin = StackTrace.fromString('origine');

    failureFrom(
      FirebaseException(plugin: 'test', code: 'internal', stackTrace: origin),
    );

    expect(reported, same(origin));
  });
}
