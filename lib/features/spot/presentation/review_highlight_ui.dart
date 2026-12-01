import 'package:spotshare/features/spot/domain/entities/review_highlight.dart';
import 'package:spotshare/i18n/strings.g.dart';

extension ReviewHighlightUi on ReviewHighlight {
  String label(Translations t) {
    final h = t.spot.highlights;
    return switch (this) {
      ReviewHighlight.calm => h.calm,
      ReviewHighlight.welcome => h.welcome,
      ReviewHighlight.goodValue => h.goodValue,
      ReviewHighlight.terrace => h.terrace,
      ReviewHighlight.goodCoffee => h.goodCoffee,
      ReviewHighlight.workFriendly => h.workFriendly,
      ReviewHighlight.goodFood => h.goodFood,
      ReviewHighlight.view => h.view,
      ReviewHighlight.sunset => h.sunset,
      ReviewHighlight.photogenic => h.photogenic,
      ReviewHighlight.nature => h.nature,
      ReviewHighlight.familyFriendly => h.familyFriendly,
      ReviewHighlight.original => h.original,
      ReviewHighlight.easyAccess => h.easyAccess,
    };
  }
}
