import 'dart:convert';

import 'package:drift/drift.dart';

// SQLite n'a pas de type liste : une petite liste de textes est rangée en JSON dans une seule colonne.
class StringListConverter extends TypeConverter<List<String>, String> {
  const StringListConverter();

  @override
  List<String> fromSql(String fromDb) =>
      (jsonDecode(fromDb) as List<dynamic>).cast<String>();

  @override
  String toSql(List<String> value) => jsonEncode(value);
}
