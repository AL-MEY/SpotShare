import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:spotshare/core/database/local_first_stream.dart';
import 'package:spotshare/features/spot/data/models/spot_author_dto.dart';

class SpotAuthorRemoteDataSource {
  SpotAuthorRemoteDataSource(this._firestore);

  final FirebaseFirestore _firestore;

  // includeMetadataChanges : prévient aussi quand le serveur confirme ce que le cache disait déjà.
  Stream<RemoteAnswer<SpotAuthorDto?>> watchAuthor(String userId) => _firestore
      .collection('users')
      .doc(userId)
      .snapshots(includeMetadataChanges: true)
      .map(
        (s) => (
          data: s.exists ? SpotAuthorDto.fromFirestore(s) : null,
          isFromCache: s.metadata.isFromCache,
        ),
      );
}
