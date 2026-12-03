import 'package:spotshare/features/profile/domain/entities/user_profile.dart';
import 'package:spotshare/features/profile/domain/repositories/profile_repository.dart';

enum UsernameStatus { invalid, available, taken }

class CheckUsername {
  const CheckUsername(this._repository);

  final ProfileRepository _repository;

  // Un nom mal formé n'est pas envoyé au serveur.
  Future<UsernameStatus> call(String username) async {
    if (!UserProfile.usernamePattern.hasMatch(username)) {
      return UsernameStatus.invalid;
    }
    return await _repository.isUsernameAvailable(username)
        ? UsernameStatus.available
        : UsernameStatus.taken;
  }
}
