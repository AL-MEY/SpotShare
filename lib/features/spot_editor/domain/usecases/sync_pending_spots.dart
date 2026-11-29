import 'package:spotshare/core/error/failure.dart';
import 'package:spotshare/features/spot_editor/domain/entities/address_suggestion.dart';
import 'package:spotshare/features/spot_editor/domain/entities/pending_spot.dart';
import 'package:spotshare/features/spot_editor/domain/entities/spot_draft_rules.dart';
import 'package:spotshare/features/spot_editor/domain/repositories/geocoding_repository.dart';
import 'package:spotshare/features/spot_editor/domain/repositories/pending_spot_repository.dart';
import 'package:spotshare/features/spot_editor/domain/repositories/spot_editor_repository.dart';

// Au retour du réseau : publie les spots mis en attente par un utilisateur, du plus ancien au plus récent.
class SyncPendingSpots {
  const SyncPendingSpots(this._queue, this._editor, this._geocoding);

  final PendingSpotRepository _queue;
  final SpotEditorRepository _editor;
  final GeocodingRepository _geocoding;

  // Renvoie le nombre de spots publiés.
  Future<int> call({
    required String authorId,
    required String languageCode,
  }) async {
    var published = 0;
    for (final pending in await _queue.load()) {
      if (pending.authorId != authorId) continue;
      if (pending.status == PendingSpotStatus.failed) continue;
      try {
        final located = await _located(pending, languageCode);
        // Plusieurs adresses possibles : le spot attend que l'utilisateur choisisse la bonne.
        if (located == null) continue;
        await _publish(located, languageCode);
        await _queue.remove(pending.spotId);
        published++;
      } on NetworkFailure {
        // Toujours pas de réseau : inutile d'essayer les suivants, on reprendra au prochain retour.
        break;
      } on Failure {
        // Refus qui ne se réglera pas tout seul (droits, contenu) : on le signale et on passe au suivant.
        await _queue.setStatus(pending.spotId, PendingSpotStatus.failed);
      }
    }
    return published;
  }

  // Le spot avec une position. Un spot enregistré avec une simple adresse tapée n'en a pas encore :
  // on la cherche, et on ne tranche à la place de l'utilisateur que si une seule adresse est plausible.
  Future<PendingSpot?> _located(
    PendingSpot pending,
    String languageCode,
  ) async {
    if (pending.draft.location != null) return pending;
    final suggestions = await _geocoding.search(
      pending.draft.address,
      languageCode: languageCode,
    );
    final choice = AddressSuggestion.clearChoice(suggestions);
    if (choice == null) return null;
    final located = pending.locatedAt(choice);
    await _queue.update(located);
    return located;
  }

  Future<void> _publish(PendingSpot pending, String languageCode) async {
    // Déjà publié lors d'un essai coupé juste avant le retrait de la file : rien à renvoyer.
    if (await _editor.spotExists(pending.spotId)) return;
    var draft = pending.draft;
    final location = draft.location;
    if (draft.address.trim().isEmpty && location != null) {
      final address = await _geocoding.addressOf(
        location,
        languageCode: languageCode,
      );
      draft = draft.copyWith(address: address);
    }
    await _editor.createSpot(
      pending.spotId,
      SpotDraftRules.validated(draft),
      authorId: pending.authorId,
    );
  }
}
