import 'package:flutter_test/flutter_test.dart';
import 'package:spotshare/features/spot_editor/domain/entities/spot_draft_issue.dart';
import 'package:spotshare/features/spot_editor/presentation/editor_step.dart';

void main() {
  test('chaque problème du brouillon se corrige à une étape', () {
    expect(EditorStep.of(SpotDraftIssue.mediaMissing), EditorStep.photos);
    expect(EditorStep.of(SpotDraftIssue.locationMissing), EditorStep.location);
    expect(EditorStep.of(SpotDraftIssue.addressMissing), EditorStep.location);
    expect(EditorStep.of(SpotDraftIssue.titleTooShort), EditorStep.info);
    expect(EditorStep.of(SpotDraftIssue.categoryMissing), EditorStep.info);
    expect(EditorStep.of(SpotDraftIssue.tooManyTags), EditorStep.tags);
  });

  test('firstWithIssue renvoie la première étape à corriger', () {
    expect(
      EditorStep.firstWithIssue({
        SpotDraftIssue.categoryMissing,
        SpotDraftIssue.locationMissing,
      }),
      EditorStep.location,
    );
    expect(EditorStep.firstWithIssue(const {}), isNull);
  });
}
