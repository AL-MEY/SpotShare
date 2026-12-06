import 'dart:async';

import 'package:spotshare/core/error/failure.dart';
import 'package:spotshare/features/profile/domain/entities/user_profile.dart';
import 'package:spotshare/features/profile/domain/repositories/profile_repository.dart';

class FakeProfileRepository implements ProfileRepository {
  FakeProfileRepository([this._profile = profile]);

  static const profile = UserProfile(
    id: 'uid',
    displayName: 'Camille',
    bio: 'Amatrice de cafés',
  );

  UserProfile? _profile;
  // Profils des autres utilisateurs, par id (page de profil d'un auteur).
  final others = <String, UserProfile>{};
  Failure? failure;
  Set<String> takenUsernames = {'pris'};
  String? savedAvatarPath;
  final _controller = StreamController<UserProfile?>.broadcast();

  UserProfile? get saved => _profile;

  Future<void> dispose() => _controller.close();

  @override
  Stream<UserProfile?> watchProfile(String userId) async* {
    final failure = this.failure;
    if (failure != null) throw failure;
    if (others[userId] case final other?) {
      yield other;
      return;
    }
    yield _profile;
    yield* _controller.stream;
  }

  @override
  Future<bool> isUsernameAvailable(String username) async =>
      !takenUsernames.contains(username);

  @override
  Future<void> createProfile(UserProfile profile, {String? avatarPath}) async {
    if (takenUsernames.contains(profile.username)) {
      throw const UsernameTakenFailure();
    }
    await saveProfile(profile, avatarPath: avatarPath);
  }

  @override
  Future<void> saveProfile(UserProfile profile, {String? avatarPath}) async {
    final failure = this.failure;
    if (failure != null) throw failure;
    savedAvatarPath = avatarPath;
    _profile = profile;
    _controller.add(profile);
  }
}
