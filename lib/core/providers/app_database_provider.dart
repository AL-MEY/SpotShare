import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:spotshare/core/database/app_database.dart';

// Une seule connexion pour toute l'app : deux connexions au même fichier ne verraient pas leurs changements.
final appDatabaseProvider = Provider((ref) {
  final database = AppDatabase();
  ref.onDispose(database.close);
  return database;
});
