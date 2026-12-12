import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:spotshare/features/spot/data/models/spot_dto.dart';

typedef SpotDocument = ({SpotDto? dto, bool isFromCache});

class SpotRemoteDataSource {
  SpotRemoteDataSource(this._firestore);

  // Borne les lectures quand la carte est très dézoomée.
  static const maxSpotsPerCell = 100;

  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> get _spots =>
      _firestore.collection('spots');

  Stream<SpotDocument> watchSpot(String spotId) => _spots
      .doc(spotId)
      .snapshots()
      .map(
        (s) => (
          dto: s.exists ? SpotDto.fromFirestore(s) : null,
          isFromCache: s.metadata.isFromCache,
        ),
      );

  Stream<List<SpotDto>> watchRecentSpots(int limit) => _spots
      .orderBy('createdAt', descending: true)
      .limit(limit)
      .snapshots()
      .map((q) => q.docs.map(SpotDto.fromFirestore).toList());

  // Index authorId + createdAt.
  Stream<List<SpotDto>> watchSpotsByAuthor(String authorId, int limit) => _spots
      .where('authorId', isEqualTo: authorId)
      .orderBy('createdAt', descending: true)
      .limit(limit)
      .snapshots()
      .map((q) => q.docs.map(SpotDto.fromFirestore).toList());

  // Une requête par cellule de geohash (Firestore ne sait pas faire de OU sur des plages), fusionnées en une liste.
  Stream<List<SpotDto>> watchSpotsByGeohash(Set<String> prefixes) =>
      _combineLatest([
        for (final prefix in prefixes)
          _spots
              .orderBy('geohash')
              .startAt([prefix])
              .endAt(['$prefix\uf8ff'])
              .limit(maxSpotsPerCell)
              .snapshots()
              .map((q) => q.docs.map(SpotDto.fromFirestore).toList()),
      ]).map((lists) => [for (final list in lists) ...list]);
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
