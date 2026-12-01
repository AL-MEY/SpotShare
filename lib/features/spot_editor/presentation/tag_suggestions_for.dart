import 'package:spotshare/features/spot/domain/entities/spot_category.dart';
import 'package:spotshare/i18n/strings.g.dart';

List<String> tagSuggestionsFor(Translations t, SpotCategory? category) {
  final suggested = t.spotEditor.tags.suggested;
  return switch (category) {
    SpotCategory.cafe => suggested.cafe,
    SpotCategory.viewpoint => suggested.viewpoint,
    SpotCategory.streetArt => suggested.streetArt,
    SpotCategory.restaurant => suggested.restaurant,
    SpotCategory.park => suggested.park,
    SpotCategory.other || null => suggested.other,
  };
}
