import 'package:spotshare/features/spot_editor/domain/entities/pending_spot.dart';

// La file d'attente des spots créés hors ligne, conservée sur l'appareil.
abstract interface class PendingSpotRepository {
  // La file, du plus ancien au plus récent, puis à chaque changement.
  Stream<List<PendingSpot>> watch();

  Future<List<PendingSpot>> load();

  // Met le spot en file et renvoie ce qui est réellement gardé (ses photos sont copiées en lieu sûr).
  Future<PendingSpot> add(PendingSpot spot);

  // Remplace le spot de même id (par exemple une fois sa position trouvée).
  Future<void> update(PendingSpot spot);

  Future<void> setStatus(String spotId, PendingSpotStatus status);

  // Retire le spot de la file et efface ses photos gardées.
  Future<void> remove(String spotId);
}
