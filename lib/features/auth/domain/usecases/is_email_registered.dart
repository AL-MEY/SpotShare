import 'package:spotshare/features/auth/domain/repositories/auth_repository.dart';

// Choisit entre l'écran de connexion et celui de création de compte.
class IsEmailRegistered {
  const IsEmailRegistered(this._repository);

  final AuthRepository _repository;

  Future<bool> call(String email) => _repository.isEmailRegistered(email);
}
