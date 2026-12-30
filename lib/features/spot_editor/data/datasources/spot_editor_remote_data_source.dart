import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:spotshare/features/spot_editor/data/models/spot_write_dto.dart';

// Seul fichier de la feature qui parle à Firestore et à Storage.
class SpotEditorRemoteDataSource {
  SpotEditorRemoteDataSource(
    this._firestore,
    this._storage, {
    this._serverTimeout = const Duration(seconds: 15),
  });

  final FirebaseFirestore _firestore;
  final FirebaseStorage _storage;
  // Sans réseau, Firestore garde l'écriture et attend le serveur sans fin : on arrête d'attendre après ce délai.
  final Duration _serverTimeout;

  CollectionReference<Map<String, dynamic>> get _spots =>
      _firestore.collection('spots');

  // Calculé sur l'appareil, sans réseau.
  String newSpotId() => _spots.doc().id;

  // Demandé au serveur, jamais au cache : une création coupée par le délai y est peut-être encore en attente d'envoi.
  // On laisse donc d'abord partir ces écritures, sinon le même spot serait créé deux fois.
  Future<bool> spotExists(String spotId) async {
    await _firestore.waitForPendingWrites().timeout(_serverTimeout);
    final snapshot = await _spots
        .doc(spotId)
        .get(const GetOptions(source: Source.server))
        .timeout(_serverTimeout);
    return snapshot.exists;
  }

  Future<void> createSpot(
    String spotId,
    SpotWriteDto spot, {
    required String authorId,
  }) => _spots.doc(spotId).set(spot.toCreate(authorId)).timeout(_serverTimeout);

  Future<void> updateSpot(String spotId, SpotWriteDto spot) =>
      _spots.doc(spotId).update(spot.toUpdate());

  Future<void> deleteSpot(String spotId) => _spots.doc(spotId).delete();

  // Envoie la photo dans spots/{authorId}/{spotId}/{name}.{ext} et renvoie son URL.
  // L'uid dans le chemin permet aux règles de vérifier qu'on écrit dans son propre dossier.
  Future<String> uploadPhoto({
    required String authorId,
    required String spotId,
    required String filePath,
    required String name,
  }) async {
    final extension = filePath.split('.').last.toLowerCase();
    final ref = _storage.ref('spots/$authorId/$spotId/$name.$extension');
    await ref.putFile(
      File(filePath),
      SettableMetadata(
        contentType: 'image/${extension == 'jpg' ? 'jpeg' : extension}',
      ),
    );
    return ref.getDownloadURL();
  }
}
