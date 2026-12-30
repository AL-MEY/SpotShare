import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';
import 'package:spotshare/core/database/pending_spots_table.dart';
import 'package:spotshare/core/database/spots_tables.dart';
import 'package:spotshare/core/database/string_list_converter.dart';

part 'app_database.g.dart';

// La base SQLite de l'app. Les tests passent leur propre [executor] (base en mémoire ou fichier temporaire).
@DriftDatabase(tables: [PendingSpots, Spots, SpotAuthors, Favorites])
class AppDatabase extends _$AppDatabase {
  AppDatabase([QueryExecutor? executor])
    : super(executor ?? driftDatabase(name: 'spotshare'));

  // À augmenter à chaque changement de table, avec la migration correspondante.
  @override
  int get schemaVersion => 2;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onUpgrade: (migrator, from, to) async {
      // Version 2 : copie locale des spots, auteurs et favoris.
      if (from < 2) {
        await migrator.createTable(spots);
        await migrator.createTable(spotAuthors);
        await migrator.createTable(favorites);
      }
    },
  );
}
