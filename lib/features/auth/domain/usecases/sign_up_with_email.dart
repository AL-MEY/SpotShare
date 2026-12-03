import 'package:spotshare/core/error/failure.dart';
import 'package:spotshare/features/auth/domain/entities/password_policy.dart';
import 'package:spotshare/features/auth/domain/repositories/auth_repository.dart';

class SignUpWithEmail {
  const SignUpWithEmail(this._repository);

  final AuthRepository _repository;

  // Un mot de passe trop faible n'est pas envoyé à Firebase.
  Future<void> call({required String email, required String password}) {
    if (!PasswordPolicy.isValid(password)) throw const WeakPasswordFailure();
    return _repository.signUp(email: email, password: password);
  }
}
