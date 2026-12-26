import 'dart:async';
import 'dart:developer';

import 'package:firebase_core/firebase_core.dart';
import 'package:spotshare/core/error/failure.dart';

void Function(Object error, StackTrace stack)? onUnknownFailure;

Failure failureFrom(Object error) => switch (error) {
  Failure() => error,
  // retry-limit-exceeded : Storage a réessayé un envoi jusqu'à sa limite de temps, faute de réseau.
  FirebaseException(
    code: 'unavailable' ||
        'deadline-exceeded' ||
        'network-request-failed' ||
        'retry-limit-exceeded',
  ) ||
  TimeoutException() => const NetworkFailure(),
  FirebaseException(code: 'unauthenticated') => const UnauthenticatedFailure(),
  FirebaseException(code: 'permission-denied' || 'unauthorized') =>
    const PermissionFailure(),
  FirebaseException(code: 'not-found' || 'object-not-found') =>
    const NotFoundFailure(),
  _ => _unknown(error),
};

UnknownFailure _unknown(Object error) {
  log('Unhandled error', name: 'failure', error: error);
  final stack = switch (error) {
    Error(:final stackTrace?) => stackTrace,
    FirebaseException(:final stackTrace?) => stackTrace,
    _ => StackTrace.current,
  };
  onUnknownFailure?.call(error, stack);
  return UnknownFailure(error);
}
