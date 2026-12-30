import 'package:drift/drift.dart';
import 'package:spotshare/core/database/string_list_converter.dart';

// La file des spots créés hors ligne : une ligne par spot à publier.
@DataClassName('PendingSpotRow')
class PendingSpots extends Table {
  TextColumn get spotId => text()();
  TextColumn get authorId => text()();
  IntColumn get queuedAtMillis => integer()();
  TextColumn get status => text()();
  TextColumn get title => text()();
  TextColumn get description => text()();
  TextColumn get category => text()();
  TextColumn get address => text()();
  // Absentes pour un spot enregistré avec une adresse tapée, pas encore placé.
  RealColumn get latitude => real().nullable()();
  RealColumn get longitude => real().nullable()();
  // Noms des fichiers seulement : sur iOS, le chemin complet du dossier change à chaque mise à jour de l'app.
  TextColumn get photoNames => text().map(const StringListConverter())();
  TextColumn get tags => text().map(const StringListConverter())();

  @override
  Set<Column<Object>> get primaryKey => {spotId};
}
