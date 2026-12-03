import 'package:spotshare/features/profile/domain/entities/user_profile.dart';
import 'package:spotshare/features/profile/domain/repositories/profile_repository.dart';

class CreateProfile {
  const CreateProfile(this._repository);

  final ProfileRepository _repository;

  Future<void> call(UserProfile profile, {String? avatarPath}) =>
      _repository.createProfile(
        profile.copyWith(
          displayName: profile.displayName.trim(),
          bio: profile.bio.trim(),
          username: profile.username?.trim().toLowerCase(),
        ),
        avatarPath: avatarPath,
      );
}
