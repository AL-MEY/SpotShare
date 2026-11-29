import 'package:spotshare/features/spot/domain/entities/spot.dart';

// Qui a le droit de faire quoi sur un spot. Les règles Firestore appliquent les mêmes conditions côté serveur.
abstract final class SpotPermissions {
  // Seul l'auteur modifie son spot : un admin ne réécrit pas le contenu d'un autre.
  static bool canEdit(Spot spot, {required String? userId}) =>
      userId != null && spot.authorId == userId;

  static bool canDelete(
    Spot spot, {
    required String? userId,
    required bool isAdmin,
  }) => userId != null && (isAdmin || spot.authorId == userId);
}
