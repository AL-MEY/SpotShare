import 'package:drift/drift.dart';

// Les spots déjà chargés depuis Firestore, relus sans réseau.
@DataClassName('SpotRow')
class Spots extends Table {
  TextColumn get id => text()();
  TextColumn get title => text()();
  TextColumn get description => text()();
  TextColumn get category => text()();
  TextColumn get address => text()();
  RealColumn get latitude => real()();
  RealColumn get longitude => real()();
  // Écrit par une Cloud Function juste après la création : absent tant qu'elle n'a pas tourné.
  TextColumn get geohash => text().nullable()();
  // JSON brut, pour pouvoir comparer deux lignes directement ; le mapper le décode.
  TextColumn get mediaJson => text()();
  TextColumn get tagsJson => text()();
  TextColumn get authorId => text()();
  IntColumn get createdAtMicros => integer()();
  RealColumn get averageRating => real()();
  IntColumn get ratingCount => integer()();
  IntColumn get favoriteCount => integer()();
  IntColumn get oneStar => integer()();
  IntColumn get twoStars => integer()();
  IntColumn get threeStars => integer()();
  IntColumn get fourStars => integer()();
  IntColumn get fiveStars => integer()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

// Nom et photo des auteurs déjà affichés.
@DataClassName('SpotAuthorRow')
class SpotAuthors extends Table {
  TextColumn get id => text()();
  TextColumn get displayName => text()();
  TextColumn get avatarUrl => text().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

// Les favoris, par utilisateur : deux comptes sur le même téléphone ne se mélangent pas.
@DataClassName('FavoriteRow')
class Favorites extends Table {
  TextColumn get userId => text()();
  TextColumn get spotId => text()();
  IntColumn get createdAtMicros => integer()();

  @override
  Set<Column<Object>> get primaryKey => {userId, spotId};
}
