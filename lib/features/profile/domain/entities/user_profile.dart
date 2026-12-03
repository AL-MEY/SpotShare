import 'package:spotshare/core/collection/list_equals.dart';
import 'package:spotshare/features/spot/domain/entities/spot_category.dart';

class UserProfile {
  const UserProfile({
    required this.id,
    required this.displayName,
    required this.bio,
    this.username,
    this.avatarUrl,
    this.favoriteCategories = const [],
  });

  static const displayNameMinLength = 2;
  static const displayNameMaxLength = 30;
  static const bioMaxLength = 160;
  static const usernameMinLength = 3;
  static const usernameMaxLength = 20;
  static const minFavoriteCategories = 2;

  // Même motif que firestore.rules : minuscules, chiffres, points et tirets bas.
  static final usernamePattern = RegExp(
    '^[a-z0-9._]{$usernameMinLength,$usernameMaxLength}\$',
  );

  static int lengthOf(String text) => text.trim().runes.length;

  final String id;
  final String displayName;
  final String bio;
  // Choisi une fois à la création, unique ; absent des profils créés avant son ajout.
  final String? username;
  final String? avatarUrl;
  final List<SpotCategory> favoriteCategories;

  UserProfile copyWith({
    String? displayName,
    String? bio,
    String? username,
    String? avatarUrl,
    List<SpotCategory>? favoriteCategories,
  }) => UserProfile(
    id: id,
    displayName: displayName ?? this.displayName,
    bio: bio ?? this.bio,
    username: username ?? this.username,
    avatarUrl: avatarUrl ?? this.avatarUrl,
    favoriteCategories: favoriteCategories ?? this.favoriteCategories,
  );

  @override
  bool operator ==(Object other) =>
      other is UserProfile &&
      other.id == id &&
      other.displayName == displayName &&
      other.bio == bio &&
      other.username == username &&
      other.avatarUrl == avatarUrl &&
      listEquals(other.favoriteCategories, favoriteCategories);

  @override
  int get hashCode => Object.hash(
    id,
    displayName,
    bio,
    username,
    avatarUrl,
    Object.hashAll(favoriteCategories),
  );
}
