import 'dart:io';

import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:spotshare/core/database/app_database.dart';
import 'package:spotshare/features/spot/data/mappers/spot_row_mapper.dart';
import 'package:spotshare/features/spot_editor/data/mappers/pending_spot_mapper.dart';

import '../../helpers/spot_draft_fixtures.dart';
import '../../helpers/spot_fixtures.dart';

void main() {
  test('de la version 1 à la 2, la file d\'attente est gardée', () async {
    final folder = await Directory.systemTemp.createTemp('app_database_test');
    addTearDown(() => folder.delete(recursive: true));
    final file = File('${folder.path}/test.sqlite');
    driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

    // Une base telle que la version 1 la laissait : la file seulement.
    final old = AppDatabase(NativeDatabase(file));
    await old.into(old.pendingSpots).insert(buildPending().toRow());
    for (final table in ['spots', 'spot_authors', 'favorites']) {
      await old.customStatement('DROP TABLE $table');
    }
    await old.customStatement('PRAGMA user_version = 1');
    await old.close();

    final upgraded = AppDatabase(NativeDatabase(file));
    final pending = await upgraded.select(upgraded.pendingSpots).get();
    await upgraded
        .into(upgraded.spots)
        .insert(buildSpot().toRow(geohash: null));
    final spots = await upgraded.select(upgraded.spots).get();
    await upgraded.close();

    expect(pending.single.spotId, 'p1');
    expect(spots.single.toEntity(), buildSpot());
  });
}
