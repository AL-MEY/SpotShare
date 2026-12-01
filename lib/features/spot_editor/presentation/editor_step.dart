import 'package:spotshare/features/spot_editor/domain/entities/spot_draft_issue.dart';
import 'package:spotshare/i18n/strings.g.dart';

enum EditorStep {
  photos,
  location,
  info,
  tags;

  bool get isFirst => this == values.first;

  bool get isLast => this == values.last;

  EditorStep get next => values[index + 1];

  EditorStep get previous => values[index - 1];

  String label(Translations t) => switch (this) {
    EditorStep.photos => t.spotEditor.sections.photos,
    EditorStep.location => t.spotEditor.sections.location,
    EditorStep.info => t.spotEditor.sections.info,
    EditorStep.tags => t.spotEditor.sections.tags,
  };

  static EditorStep of(SpotDraftIssue issue) => switch (issue) {
    SpotDraftIssue.mediaMissing || SpotDraftIssue.tooManyMedia => photos,
    SpotDraftIssue.addressMissing ||
    SpotDraftIssue.addressTooLong ||
    SpotDraftIssue.locationMissing => location,
    SpotDraftIssue.titleTooShort ||
    SpotDraftIssue.titleTooLong ||
    SpotDraftIssue.descriptionTooLong ||
    SpotDraftIssue.categoryMissing => info,
    SpotDraftIssue.tooManyTags => tags,
  };

  static EditorStep? firstWithIssue(Iterable<SpotDraftIssue> issues) {
    final steps = issues.map(of).toSet();
    for (final step in values) {
      if (steps.contains(step)) return step;
    }
    return null;
  }
}
