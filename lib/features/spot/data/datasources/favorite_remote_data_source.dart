import 'package:cloud_firestore/cloud_firestore.dart';

class FavoriteRemoteDataSource {
  FavoriteRemoteDataSource(this._firestore);

  final FirebaseFirestore _firestore;

  DocumentReference<Map<String, dynamic>> _favorite(
    String spotId,
    String userId,
  ) => _firestore.doc('spots/$spotId/favorites/$userId');

  Stream<bool> watchIsFavorite(String spotId, String userId) =>
      _favorite(spotId, userId).snapshots().map((s) => s.exists);

  // uid répète l'id du document : c'est ce que filtre la requête « mes favoris ».
  Future<void> addFavorite(String spotId, String userId) => _favorite(
    spotId,
    userId,
  ).set({'createdAt': FieldValue.serverTimestamp(), 'uid': userId});

  // Ids des spots que [userId] a mis en favori, du plus récent au plus ancien.
  // Requête sur tous les favoris (collectionGroup) : index uid + createdAt.
  Stream<List<String>> watchFavoriteSpotIds(String userId, int limit) =>
      _firestore
          .collectionGroup('favorites')
          .where('uid', isEqualTo: userId)
          .orderBy('createdAt', descending: true)
          .limit(limit)
          .snapshots()
          .map(
            (q) => [
              // spots/{spotId}/favorites/{uid} : le spot est le parent de la collection.
              for (final doc in q.docs)
                if (doc.reference.parent.parent case final spot?) spot.id,
            ],
          );

  Future<void> removeFavorite(String spotId, String userId) =>
      _favorite(spotId, userId).delete();
}
