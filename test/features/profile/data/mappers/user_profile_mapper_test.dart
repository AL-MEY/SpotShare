import 'package:flutter_test/flutter_test.dart';
import 'package:spotshare/features/profile/data/mappers/user_profile_mapper.dart';
import 'package:spotshare/features/profile/data/models/user_profile_dto.dart';
import 'package:spotshare/features/spot/domain/entities/spot_category.dart';

void main() {
  test('convertit les goûts par nom et ignore une catégorie inconnue', () {
    const dto = UserProfileDto(
      id: 'uid',
      displayName: 'Camille',
      bio: '',
      favoriteCategories: ['cafe', 'disparue', 'park'],
    );

    final profile = dto.toEntity();

    expect(profile.favoriteCategories, [SpotCategory.cafe, SpotCategory.park]);
    expect(profile.toDto().favoriteCategories, ['cafe', 'park']);
  });
}
