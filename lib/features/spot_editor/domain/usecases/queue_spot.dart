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

  // Sans réseau, ni recherche d'adresse ni adresse d'une position : il suffit d'avoir l'une des deux.
  // [spotId] est fourni quand un envoi direct vient d'échouer : le spot garde l'id de ce premier essai.
  Future<PendingSpot> call(
    SpotDraft draft, {
    required String authorId,
    String? spotId,
  }) {
    final cleaned = SpotDraftRules.validatedOffline(draft);
    return _queue.add(
      PendingSpot(
        spotId: spotId ?? _editor.newSpotId(),
        authorId: authorId,
        draft: cleaned,
        queuedAt: _now(),
        status: cleaned.location == null
            ? PendingSpotStatus.needsLocation
            : PendingSpotStatus.waiting,
      ),
    );
  }
}
