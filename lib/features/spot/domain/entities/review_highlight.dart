import 'package:spotshare/features/spot/domain/entities/spot_category.dart';

enum ReviewHighlight {
  calm,
  welcome,
  goodValue,
  terrace,
  goodCoffee,
  workFriendly,
  goodFood,
  view,
  sunset,
  photogenic,
  nature,
  familyFriendly,
  original,
  easyAccess;

  static List<ReviewHighlight> suggestionsFor(SpotCategory category) =>
      switch (category) {
        SpotCategory.cafe => const [
          calm,
          goodCoffee,
          terrace,
          welcome,
          goodValue,
          workFriendly,
        ],
        SpotCategory.restaurant => const [
          goodFood,
          welcome,
          goodValue,
          terrace,
          calm,
          view,
        ],
        SpotCategory.viewpoint => const [
          view,
          sunset,
          calm,
          photogenic,
          easyAccess,
          nature,
        ],
        SpotCategory.streetArt => const [
          photogenic,
          original,
          easyAccess,
          calm,
        ],
        SpotCategory.park => const [
          nature,
          calm,
          familyFriendly,
          sunset,
          view,
          easyAccess,
        ],
        SpotCategory.other => const [
          calm,
          welcome,
          photogenic,
          easyAccess,
          goodValue,
          view,
        ],
      };

  static ReviewHighlight? fromId(String id) =>
      values.where((h) => h.name == id).firstOrNull;
}
