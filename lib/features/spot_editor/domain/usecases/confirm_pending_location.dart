import 'package:spotshare/features/spot_editor/domain/entities/address_suggestion.dart';
import 'package:spotshare/features/spot_editor/domain/entities/pending_spot.dart';
import 'package:spotshare/features/spot_editor/domain/repositories/pending_spot_repository.dart';

// L'utilisateur a choisi, parmi plusieurs adresses possibles, celle de son spot en attente.
class ConfirmPendingLocation {
  const ConfirmPendingLocation(this._queue);

  final PendingSpotRepository _queue;

  // Renvoie le spot tel qu'il est maintenant dans la file : placé, prêt à être publié.
  Future<PendingSpot> call(PendingSpot spot, AddressSuggestion choice) async {
    final located = spot.locatedAt(choice);
    await _queue.update(located);
    return located;
  }
}
