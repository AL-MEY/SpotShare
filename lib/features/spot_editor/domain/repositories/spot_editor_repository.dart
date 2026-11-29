import 'package:spotshare/features/spot_editor/domain/entities/spot_draft.dart';

// Écritures sur les spots. Les lectures restent dans SpotRepository (feature spot).
abstract interface class SpotEditorRepository {
  // Id d'un futur spot, calculé sans réseau : rejouer un envoi avec le même id ne crée pas de doublon.
  String newSpotId();

  // Vrai si le spot est déjà publié (sert à ne pas renvoyer deux fois un spot mis en attente).
  Future<bool> spotExists(String spotId);

  // Envoie les photos locales puis écrit le document.
  Future<void> createSpot(
    String spotId,
    SpotDraft draft, {
    required String authorId,
  });

  Future<void> updateSpot(
    String spotId,
    SpotDraft draft, {
    required String authorId,
  });

  Future<void> deleteSpot(String spotId);
}
