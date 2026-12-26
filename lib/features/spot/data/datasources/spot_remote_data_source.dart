import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:spotshare/core/database/local_first_stream.dart';
import 'package:spotshare/features/spot/data/models/spot_dto.dart';

// includeMetadataChanges partout : Firestore prévient aussi quand le serveur confirme ce que le cache disait déjà.
class SpotRemoteDataSource {
  SpotRemoteDataSource(this._firestore);

  // Borne les lectures quand la carte est très dézoomée.
  static const maxSpotsPerCell = 100;

  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> get _spots =>
      _firestore.collection('spots');

  Stream<RemoteAnswer<SpotDto?>> watchSpot(String spotId) => _spots
      .doc(spotId)
      .snapshots(includeMetadataChanges: true)
      .map(
        (s) => (
          data: s.exists ? SpotDto.fromFirestore(s) : null,
          isFromCache: s.metadata.isFromCache,
        ),
      );

  Stream<RemoteAnswer<List<SpotDto>>> watchRecentSpots(int limit) =>
      _watch(_spots.orderBy('createdAt', descending: true).limit(limit));

  // Index authorId + createdAt.
  Stream<RemoteAnswer<List<SpotDto>>> watchSpotsByAuthor(
    String authorId,
    int limit,
  ) => _watch(
    _spots
        .where('authorId', isEqualTo: authorId)
        .orderBy('createdAt', descending: true)
        .limit(limit),
  );

  // Une requête par cellule de geohash (Firestore ne sait pas faire de OU sur des plages), rangées par cellule.
  Stream<Map<String, RemoteAnswer<List<SpotDto>>>> watchSpotsByGeohash(
    Set<String> prefixes,
  ) => _combineLatest([
    for (final prefix in prefixes)
      _watch(
        _spots
            .orderBy('geohash')
            .startAt([prefix])
            .endAt(['$prefix\uf8ff'])
            .limit(maxSpotsPerCell),
      ),
  ]).map((cells) => Map.fromIterables(prefixes, cells));

  Stream<RemoteAnswer<List<SpotDto>>> _watch(
    Query<Map<String, dynamic>> query,
  ) => query
      .snapshots(includeMetadataChanges: true)
      .map(
        (q) => (
          data: q.docs.map(SpotDto.fromFirestore).toList(),
          isFromCache: q.metadata.isFromCache,
        ),
      );
}

// Émet la dernière valeur de chaque flux dès que tous ont émis une fois.
Stream<List<T>> _combineLatest<T>(List<Stream<T>> streams) {
  final latest = List<T?>.filled(streams.length, null);
  final hasValue = List<bool>.filled(streams.length, false);
  final subscriptions = <StreamSubscription<T>>[];
  late final StreamController<List<T>> controller;
  controller = StreamController<List<T>>(
    onListen: () {
      for (final (i, stream) in streams.indexed) {
        subscriptions.add(
          stream.listen((value) {
            latest[i] = value;
            hasValue[i] = true;
            if (hasValue.every((seen) => seen)) {
              controller.add([for (final v in latest) v as T]);
            }
          }, onError: controller.addError),
        );
      }
    },
    onCancel: () async {
      await Future.wait(subscriptions.map((s) => s.cancel()));
      await controller.close();
    },
  );
  return controller.stream;
}
