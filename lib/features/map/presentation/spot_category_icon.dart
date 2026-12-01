import 'package:flutter/material.dart';
import 'package:spotshare/features/spot/domain/entities/spot_category.dart';
import 'package:spotshare/i18n/strings.g.dart';

extension SpotCategoryUi on SpotCategory {
  IconData get icon => switch (this) {
    SpotCategory.cafe => Icons.local_cafe,
    SpotCategory.viewpoint => Icons.landscape,
    SpotCategory.streetArt => Icons.palette,
    SpotCategory.restaurant => Icons.restaurant,
    SpotCategory.park => Icons.park,
    SpotCategory.other => Icons.place,
  };

  String label(Translations t) => switch (this) {
    SpotCategory.cafe => t.spot.category.cafe,
    SpotCategory.viewpoint => t.spot.category.viewpoint,
    SpotCategory.streetArt => t.spot.category.streetArt,
    SpotCategory.restaurant => t.spot.category.restaurant,
    SpotCategory.park => t.spot.category.park,
    SpotCategory.other => t.spot.category.other,
  };
}
