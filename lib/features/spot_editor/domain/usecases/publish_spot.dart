import 'package:spotshare/core/error/failure.dart';
import 'package:spotshare/features/spot_editor/domain/entities/spot_draft.dart';
import 'package:spotshare/features/spot_editor/domain/entities/spot_save_result.dart';
import 'package:spotshare/features/spot_editor/domain/repositories/spot_editor_repository.dart';
import 'package:spotshare/features/spot_editor/domain/usecases/create_spot.dart';
import 'package:spotshare/features/spot_editor/domain/usecases/queue_spot.dart';

// Publie un nouveau spot, ou le met en file si le réseau ne répond pas (Wi-Fi sans internet, coupure pendant l'envoi).
class PublishSpot {
  const PublishSpot(this._editor, this._createSpot, this._queueSpot);

  final SpotEditorRepository _editor;
  final CreateSpot _createSpot;
  final QueueSpot _queueSpot;

  Future<SpotSaveResult> call(
    SpotDraft draft, {
    required String authorId,
  }) async {
    // Un seul id pour les deux chemins : si le premier envoi est arrivé malgré tout, la file ne crée pas de doublon.
    final spotId = _editor.newSpotId();
    try {
      await _createSpot(draft, authorId: authorId, spotId: spotId);
      return SpotSaved(spotId);
    } on NetworkFailure {
      await _queueSpot(draft, authorId: authorId, spotId: spotId);
      return SpotQueued(spotId);
    }
  }
}
