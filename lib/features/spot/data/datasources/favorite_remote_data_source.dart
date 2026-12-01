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

  Future<void> addFavorite(String spotId, String userId) => _favorite(
    spotId,
    userId,
  ).set({'createdAt': FieldValue.serverTimestamp()});

  Future<void> removeFavorite(String spotId, String userId) =>
      _favorite(spotId, userId).delete();
}
