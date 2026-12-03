import 'package:spotshare/core/error/failure.dart';
import 'package:spotshare/features/auth/domain/entities/password_policy.dart';
import 'package:spotshare/features/auth/domain/repositories/auth_repository.dart';

// Un seul formulaire pour se connecter ou créer son compte. Firebase ne dit pas si un e-mail existe :
// on tente la connexion, puis la création ; « e-mail déjà utilisé » signifie alors un mauvais mot de passe.
class ContinueWithEmail {
  const ContinueWithEmail(this._repository);

  final AuthRepository _repository;

  Future<void> call({required String email, required String password}) async {
    try {
      await _repository.signIn(email: email, password: password);
    } on InvalidCredentialsFailure {
      if (!PasswordPolicy.isValid(password)) throw const WeakPasswordFailure();
      try {
        await _repository.signUp(email: email, password: password);
      } on EmailAlreadyUsedFailure {
        throw const InvalidCredentialsFailure();
      }
    }
  }
}
