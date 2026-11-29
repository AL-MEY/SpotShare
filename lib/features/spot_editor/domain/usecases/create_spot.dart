import 'package:spotshare/features/spot_editor/domain/entities/spot_draft.dart';
import 'package:spotshare/features/spot_editor/domain/entities/spot_draft_rules.dart';
import 'package:spotshare/features/spot_editor/domain/repositories/spot_editor_repository.dart';

class CreateSpot {
  const CreateSpot(this._repository);

  final SpotEditorRepository _repository;

  // Renvoie l'id du spot créé. [spotId] est fourni quand on rejoue un spot mis en attente hors ligne.
  Future<String> call(
    SpotDraft draft, {
    required String authorId,
    String? spotId,
  }) async {
    final cleaned = SpotDraftRules.validated(draft);
    final id = spotId ?? _repository.newSpotId();
    await _repository.createSpot(id, cleaned, authorId: authorId);
    return id;
  }
}
