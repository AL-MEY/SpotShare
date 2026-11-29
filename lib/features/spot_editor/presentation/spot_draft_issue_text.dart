import 'package:spotshare/features/spot/domain/entities/spot.dart';
import 'package:spotshare/features/spot_editor/domain/entities/spot_draft_issue.dart';
import 'package:spotshare/i18n/strings.g.dart';

// Le domaine renvoie un code d'erreur ; seule la présentation sait le traduire.
extension SpotDraftIssueText on SpotDraftIssue {
  String message(Translations t) {
    final issues = t.spotEditor.issues;
    return switch (this) {
      SpotDraftIssue.titleTooShort => issues.titleTooShort(
        min: Spot.titleMinLength,
      ),
      SpotDraftIssue.titleTooLong => issues.titleTooLong(
        max: Spot.titleMaxLength,
      ),
      SpotDraftIssue.descriptionTooLong => issues.descriptionTooLong(
        max: Spot.descriptionMaxLength,
      ),
      SpotDraftIssue.categoryMissing => issues.categoryMissing,
      SpotDraftIssue.addressMissing => issues.addressMissing,
      SpotDraftIssue.addressTooLong => issues.addressTooLong(
        max: Spot.addressMaxLength,
      ),
      SpotDraftIssue.locationMissing => issues.locationMissing,
      SpotDraftIssue.mediaMissing => issues.mediaMissing,
      SpotDraftIssue.tooManyMedia => issues.tooManyMedia(max: Spot.maxMedia),
      SpotDraftIssue.tooManyTags => issues.tooManyTags(max: Spot.maxTags),
    };
  }
}
