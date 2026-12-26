import 'package:spotshare/core/error/failure.dart';
import 'package:spotshare/i18n/strings.g.dart';

extension FailureMessage on Failure {
  String title(Translations t) => switch (this) {
    NetworkFailure() => t.errors.network.title,
    UnauthenticatedFailure() => t.errors.unauthenticated.title,
    PermissionFailure() => t.errors.permissionDenied.title,
    NotFoundFailure() => t.errors.notFound.title,
    InvalidCredentialsFailure() => t.errors.invalidCredentials.title,
    EmailAlreadyUsedFailure() => t.errors.emailAlreadyUsed.title,
    WeakPasswordFailure() => t.errors.weakPassword.title,
    UsernameTakenFailure() => t.errors.usernameTaken.title,
    LocationDeniedFailure() => t.errors.locationDenied.title,
    LocationUnavailableFailure() => t.errors.locationUnavailable.title,
    UnknownFailure() => t.errors.unknown.title,
  };

  // Pour une liste de spots vide hors ligne : on ne sait pas s'il n'y en a pas, elle n'a juste jamais été chargée.
  String loadMessage(Translations t, {required String notLoaded}) =>
      this is NetworkFailure ? notLoaded : message(t);

  String message(Translations t) => switch (this) {
    NetworkFailure() => t.errors.network.message,
    UnauthenticatedFailure() => t.errors.unauthenticated.message,
    PermissionFailure() => t.errors.permissionDenied.message,
    NotFoundFailure() => t.errors.notFound.message,
    InvalidCredentialsFailure() => t.errors.invalidCredentials.message,
    EmailAlreadyUsedFailure() => t.errors.emailAlreadyUsed.message,
    WeakPasswordFailure() => t.errors.weakPassword.message,
    UsernameTakenFailure() => t.errors.usernameTaken.message,
    LocationDeniedFailure() => t.errors.locationDenied.message,
    LocationUnavailableFailure() => t.errors.locationUnavailable.message,
    UnknownFailure() => t.errors.unknown.message,
  };
}
