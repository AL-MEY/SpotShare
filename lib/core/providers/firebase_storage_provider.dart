import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

// Sans réseau, Storage réessaie un envoi pendant 10 minutes par défaut : bien trop long devant un bouton en chargement.
// Seul le temps passé à réessayer est limité : un envoi lent mais qui avance n'est pas coupé.
const storageRetryTime = Duration(seconds: 20);

final firebaseStorageProvider = Provider(
  (ref) => FirebaseStorage.instance
    ..setMaxUploadRetryTime(storageRetryTime)
    ..setMaxOperationRetryTime(storageRetryTime),
);
