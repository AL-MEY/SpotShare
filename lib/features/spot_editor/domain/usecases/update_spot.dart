import 'package:spotshare/features/spot_editor/domain/entities/spot_draft.dart';
import 'package:spotshare/features/spot_editor/domain/entities/spot_draft_rules.dart';
import 'package:spotshare/features/spot_editor/domain/repositories/spot_editor_repository.dart';

class UpdateSpot {
  const UpdateSpot(this._repository);

  final SpotEditorRepository _repository;

  Future<void> call(
    String spotId,
    SpotDraft draft, {
    required String authorId,
  }) async {
    final cleaned = SpotDraftRules.validated(draft);
    await _repository.updateSpot(spotId, cleaned, authorId: authorId);
  }
}
