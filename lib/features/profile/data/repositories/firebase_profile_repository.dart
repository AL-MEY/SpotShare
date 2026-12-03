import 'package:spotshare/core/error/firebase_failure.dart';
import 'package:spotshare/features/profile/data/datasources/profile_remote_data_source.dart';
import 'package:spotshare/features/profile/data/mappers/user_profile_mapper.dart';
import 'package:spotshare/features/profile/domain/entities/user_profile.dart';
import 'package:spotshare/features/profile/domain/repositories/profile_repository.dart';

class FirebaseProfileRepository implements ProfileRepository {
  const FirebaseProfileRepository(this._remote);

  final ProfileRemoteDataSource _remote;

  @override
  Stream<UserProfile?> watchProfile(String userId) => _remote
      .watchProfile(userId)
      .map((dto) => dto?.toEntity())
      .handleError((Object e) => throw failureFrom(e));

  @override
  Future<bool> isUsernameAvailable(String username) async {
    try {
      return await _remote.isUsernameAvailable(username);
    } catch (e) {
      throw failureFrom(e);
    }
  }

  @override
  Future<void> createProfile(UserProfile profile, {String? avatarPath}) async {
    try {
      final toSave = await _withAvatar(profile, avatarPath);
      await _remote.createProfile(toSave.toDto());
    } catch (e) {
      throw failureFrom(e);
    }
  }

  @override
  Future<void> saveProfile(UserProfile profile, {String? avatarPath}) async {
    try {
      final toSave = await _withAvatar(profile, avatarPath);
      await _remote.saveProfile(toSave.toDto());
    } catch (e) {
      throw failureFrom(e);
    }
  }

  Future<UserProfile> _withAvatar(UserProfile profile, String? path) async =>
      path == null
      ? profile
      : profile.copyWith(
          avatarUrl: await _remote.uploadAvatar(profile.id, path),
        );
}
