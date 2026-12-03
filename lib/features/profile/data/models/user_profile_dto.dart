import 'package:cloud_firestore/cloud_firestore.dart';

class UserProfileDto {
  const UserProfileDto({
    required this.id,
    required this.displayName,
    required this.bio,
    this.username,
    this.avatarUrl,
    this.favoriteCategories = const [],
  });

  factory UserProfileDto.fromFirestore(
    DocumentSnapshot<Map<String, dynamic>> snapshot,
  ) {
    final data = snapshot.data()!;
    return UserProfileDto(
      id: snapshot.id,
      displayName: data['displayName'] as String,
      bio: data['bio'] as String,
      username: data['username'] as String?,
      avatarUrl: data['avatarUrl'] as String?,
      favoriteCategories:
          (data['favoriteCategories'] as List<dynamic>?)?.cast<String>() ??
          const [],
    );
  }

  final String id;
  final String displayName;
  final String bio;
  final String? username;
  final String? avatarUrl;
  final List<String> favoriteCategories;

  Map<String, dynamic> toFirestore() => {
    'displayName': displayName,
    'bio': bio,
    'username': ?username,
    'avatarUrl': avatarUrl,
    'favoriteCategories': favoriteCategories,
    'updatedAt': FieldValue.serverTimestamp(),
  };
}
