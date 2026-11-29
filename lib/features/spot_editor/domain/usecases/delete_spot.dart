import 'package:spotshare/features/spot_editor/domain/repositories/spot_editor_repository.dart';

class DeleteSpot {
  const DeleteSpot(this._repository);

  final SpotEditorRepository _repository;

  // Avis, favoris et photos du spot sont supprimés ensuite par le serveur.
  Future<void> call(String spotId) => _repository.deleteSpot(spotId);
}
