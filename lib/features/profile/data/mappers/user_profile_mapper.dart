import 'package:spotshare/features/profile/data/models/user_profile_dto.dart';
import 'package:spotshare/features/profile/domain/entities/user_profile.dart';
import 'package:spotshare/features/spot/domain/entities/spot_category.dart';

final _categoriesByName = SpotCategory.values.asNameMap();

extension UserProfileDtoMapper on UserProfileDto {
  UserProfile toEntity() => UserProfile(
    id: id,
    displayName: displayName,
    bio: bio,
    username: username,
    avatarUrl: avatarUrl,
    // Une catégorie retirée de l'app est ignorée plutôt que de casser le profil.
    favoriteCategories: [
      for (final name in favoriteCategories) ?_categoriesByName[name],
    ],
  );
}

extension UserProfileMapper on UserProfile {
  UserProfileDto toDto() => UserProfileDto(
    id: id,
    displayName: displayName,
    bio: bio,
    username: username,
    avatarUrl: avatarUrl,
    favoriteCategories: [for (final c in favoriteCategories) c.name],
  );
}
