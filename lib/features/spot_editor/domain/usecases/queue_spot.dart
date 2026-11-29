import 'package:spotshare/features/spot_editor/domain/entities/pending_spot.dart';
import 'package:spotshare/features/spot_editor/domain/entities/spot_draft.dart';
import 'package:spotshare/features/spot_editor/domain/entities/spot_draft_rules.dart';
import 'package:spotshare/features/spot_editor/domain/repositories/pending_spot_repository.dart';
import 'package:spotshare/features/spot_editor/domain/repositories/spot_editor_repository.dart';

// Hors ligne : garde le spot sur l'appareil au lieu de le publier.
class QueueSpot {
  QueueSpot(this._queue, this._editor, {DateTime Function()? now})
    : _now = now ?? DateTime.now;

  final PendingSpotRepository _queue;
  final SpotEditorRepository _editor;
  final DateTime Function() _now;

  // L'adresse peut manquer : sans réseau on ne peut pas la chercher, elle sera trouvée à la publication.
  Future<PendingSpot> call(SpotDraft draft, {required String authorId}) {
    final cleaned = SpotDraftRules.validated(draft, allowMissingAddress: true);
    return _queue.add(
      PendingSpot(
        spotId: _editor.newSpotId(),
        authorId: authorId,
        draft: cleaned,
        queuedAt: _now(),
      ),
    );
  }
}
