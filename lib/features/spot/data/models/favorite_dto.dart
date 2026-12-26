import 'package:cloud_firestore/cloud_firestore.dart';

class FavoriteDto {
  const FavoriteDto({required this.spotId, required this.createdAt});

  // Null si le chemin n'est pas spots/{spotId}/favorites/{uid} : le spot est le parent de la collection.
  static FavoriteDto? fromFirestore(
    DocumentSnapshot<Map<String, dynamic>> snapshot,
  ) {
    final spot = snapshot.reference.parent.parent;
    if (spot == null) return null;
    return FavoriteDto(
      spotId: spot.id,
      createdAt: switch (snapshot.data()?['createdAt']) {
        final Timestamp t => t.toDate(),
        _ => null,
      },
    );
  }

  final String spotId;
  // Null tant que l'écriture attend le serveur, qui fixe la date.
  final DateTime? createdAt;

  bool get isPending => createdAt == null;
}
