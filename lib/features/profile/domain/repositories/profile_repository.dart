import 'package:spotshare/features/profile/domain/entities/user_profile.dart';

abstract interface class ProfileRepository {
  Stream<UserProfile?> watchProfile(String userId);

  Future<bool> isUsernameAvailable(String username);

  // Réserve le nom d'utilisateur et crée le profil d'un coup ; lève UsernameTakenFailure s'il est déjà pris.
  Future<void> createProfile(UserProfile profile, {String? avatarPath});

  // Met à jour un profil existant ; le nom d'utilisateur ne change pas.
  Future<void> saveProfile(UserProfile profile, {String? avatarPath});
}
