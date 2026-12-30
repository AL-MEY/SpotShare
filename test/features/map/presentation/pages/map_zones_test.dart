import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:spotshare/core/error/failure.dart';
import 'package:spotshare/core/router/app_router.dart';
import 'package:spotshare/features/map/domain/entities/map_zone.dart';
import 'package:spotshare/features/map/presentation/providers/map_providers.dart';
import 'package:spotshare/features/map/presentation/providers/map_zone_providers.dart';
import 'package:spotshare/features/map/presentation/widgets/map_zone_tile.dart';
import 'package:spotshare/features/settings/domain/entities/app_preferences.dart';
import 'package:spotshare/features/spot/domain/entities/geo_position.dart';

import '../../../../helpers/fake_auth_repository.dart';
import '../../../../helpers/fake_connectivity.dart';
import '../../../../helpers/fake_map_zone_repository.dart';
import '../../../../helpers/fake_preferences_repository.dart';
import '../../../../helpers/haptics.dart';
import '../../../../helpers/pump_app.dart';

const _suggestion = 'Garder cette zone hors ligne';

MapZone _zone(GeoPosition center) => MapZone(
  id: 1,
  name: 'Centre',
  center: center,
  radiusInMeters: 5000,
  sizeInBytes: 21400000,
  downloadedAt: DateTime(2026, 12, 26),
);

void main() {
  Future<ProviderContainer> pumpMap(
    WidgetTester tester, {
    FakeMapZoneRepository? zones,
    FakePreferencesRepository? preferences,
    FakeConnectivity? connectivity,
  }) async {
    await tester.binding.setSurfaceSize(const Size(400, 1400));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final container = await pumpApp(
      tester,
      auth: FakeAuthRepository(FakeAuthRepository.user),
      zones: zones,
      preferences: preferences,
      connectivity: connectivity,
    );
    await tester.pumpAndSettle();
    return container;
  }

  testWidgets('propose la zone, la télécharge, puis ne la propose plus', (
    tester,
  ) async {
    final zones = FakeMapZoneRepository();
    await pumpMap(tester, zones: zones);

    await tester.tap(find.text(_suggestion));
    await tester.pumpAndSettle();
    expect(zones.requested, isEmpty);
    await tester.enterText(find.byType(TextFormField), 'Maison');
    await tester.tap(find.text('Télécharger'));
    await tester.pumpAndSettle();
    expect(zones.requested.single.name, 'Maison');
    expect(zones.requested.single.radiusInMeters, 5000);

    zones.progress.add(0.42);
    await tester.pumpAndSettle();
    expect(find.text('Téléchargement 42 %'), findsOneWidget);

    final haptics = recordHaptics(tester);
    zones.finish();
    await tester.pumpAndSettle();
    expect(haptics, ['HapticFeedbackType.mediumImpact']);
    expect(find.text('Zone enregistrée, visible hors ligne.'), findsOneWidget);
    expect(find.text(_suggestion), findsNothing);
  });

  testWidgets('le rayon choisi change le poids annoncé et la zone demandée', (
    tester,
  ) async {
    final zones = FakeMapZoneRepository();
    await pumpMap(tester, zones: zones);
    await tester.tap(find.text(_suggestion));
    await tester.pumpAndSettle();
    expect(find.text('Rayon : 5 km'), findsOneWidget);
    expect(find.textContaining('25 Mo'), findsOneWidget);

    // Glisser jusqu'au bout du curseur.
    await tester.drag(find.byType(Slider), const Offset(400, 0));
    await tester.pumpAndSettle();
    expect(find.text('Rayon : 10 km'), findsOneWidget);
    expect(find.textContaining('45 Mo'), findsOneWidget);

    await tester.tap(find.text('Télécharger'));
    await tester.pumpAndSettle();
    expect(zones.requested.single.radiusInMeters, 10000);
    zones.finish();
  });

  testWidgets('une zone déjà téléchargée n\'est pas proposée ; plus loin, si', (
    tester,
  ) async {
    final container = await pumpMap(
      tester,
      zones: FakeMapZoneRepository([_zone(defaultMapCenter)]),
    );
    container.read(viewedMapCenterProvider.notifier).follow(defaultMapCenter);
    await tester.pumpAndSettle();
    expect(find.text(_suggestion), findsNothing);

    container
        .read(viewedMapCenterProvider.notifier)
        .follow(const GeoPosition(latitude: 45.76, longitude: 4.83));
    await tester.pumpAndSettle();
    expect(find.text(_suggestion), findsOneWidget);

    // Trop loin pour qu'une zone ait un sens.
    container.read(mapZoomProvider.notifier).update(9);
    await tester.pumpAndSettle();
    expect(find.text(_suggestion), findsNothing);
  });

  testWidgets('rien n\'est proposé en données mobiles', (tester) async {
    await pumpMap(
      tester,
      connectivity: FakeConnectivity()..emit([ConnectivityResult.mobile]),
    );

    expect(find.text(_suggestion), findsNothing);
  });

  testWidgets('« Ne plus me proposer » est retenu', (tester) async {
    final preferences = FakePreferencesRepository();
    await pumpMap(tester, preferences: preferences);

    await tester.tap(find.text(_suggestion));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Ne plus me proposer'));
    await tester.pumpAndSettle();

    expect(find.text(_suggestion), findsNothing);
    expect(preferences.stored.mapDownload, MapDownloadPreference.never);
  });

  testWidgets('un échec s\'affiche, un appui le referme', (tester) async {
    final zones = FakeMapZoneRepository();
    final container = await pumpMap(tester, zones: zones);
    container
        .read(mapZoneDownloadProvider.notifier)
        .start(name: 'Paris', center: defaultMapCenter, radiusInMeters: 5000)
        .ignore();
    zones.progress.addError(const NetworkFailure());
    await tester.pumpAndSettle();

    await tester.tap(find.text('Zone non téléchargée'));
    await tester.pumpAndSettle();

    expect(find.text('Zone non téléchargée'), findsNothing);
  });

  testWidgets('les Réglages listent les zones et les suppriment', (
    tester,
  ) async {
    final container = await pumpMap(
      tester,
      zones: FakeMapZoneRepository([_zone(defaultMapCenter)]),
    );
    container.read(routerProvider).go(AppRoutes.profileSettings);
    await tester.pumpAndSettle();
    expect(find.text('5 km · 22 Mo · 26 déc. 2026'), findsOneWidget);

    await tester.tap(find.byTooltip('Supprimer Centre'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Supprimer'));
    await tester.pumpAndSettle();

    expect(find.byType(MapZoneTile), findsNothing);
    expect(find.text('Aucune zone téléchargée.'), findsOneWidget);
  });
}
