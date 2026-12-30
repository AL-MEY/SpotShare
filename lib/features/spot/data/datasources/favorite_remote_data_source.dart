import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:spotshare/core/database/local_first_stream.dart';
import 'package:spotshare/features/spot/data/models/favorite_dto.dart';

class FavoriteRemoteDataSource {
  FavoriteRemoteDataSource(this._firestore);

  final FirebaseFirestore _firestore;

  DocumentReference<Map<String, dynamic>> _favorite(
    String spotId,
    String userId,
  ) => _firestore.doc('spots/$spotId/favorites/$userId');

  // includeMetadataChanges : prévient aussi quand le serveur confirme ce que le cache disait déjà.
  Stream<RemoteAnswer<FavoriteDto?>> watchFavorite(
    String spotId,
    String userId,
  ) => _favorite(spotId, userId)
      .snapshots(includeMetadataChanges: true)
      .map(
        (s) => (
          data: s.exists ? FavoriteDto.fromFirestore(s) : null,
          isFromCache: s.metadata.isFromCache,
        ),
      );

  // uid répète l'id du document : c'est ce que filtre la requête « mes favoris ».
  Future<void> addFavorite(String spotId, String userId) => _favorite(
    spotId,
    userId,
  ).set({'createdAt': FieldValue.serverTimestamp(), 'uid': userId});

  // Les favoris de [userId], du plus récent au plus ancien.
  // Requête sur tous les favoris (collectionGroup) : index uid + createdAt.
  Stream<RemoteAnswer<List<FavoriteDto>>> watchFavorites(
    String userId,
    int limit,
  ) => _firestore
      .collectionGroup('favorites')
      .where('uid', isEqualTo: userId)
      .orderBy('createdAt', descending: true)
      .limit(limit)
      .snapshots(includeMetadataChanges: true)
      .map(
        (q) => (
          data: [for (final doc in q.docs) ?FavoriteDto.fromFirestore(doc)],
          isFromCache: q.metadata.isFromCache,
        ),
      );

  Future<void> removeFavorite(String spotId, String userId) =>
      _favorite(spotId, userId).delete();
}
