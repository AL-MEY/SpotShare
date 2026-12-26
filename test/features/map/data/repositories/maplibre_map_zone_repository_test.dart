import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:maplibre/maplibre.dart';
import 'package:mocktail/mocktail.dart';
import 'package:spotshare/core/error/failure.dart';
import 'package:spotshare/features/map/data/repositories/maplibre_map_zone_repository.dart';
import 'package:spotshare/features/spot/domain/entities/geo_position.dart';

class _MockManager extends Mock implements OfflineManager {}

const _definition = OfflineTilePyramidRegionDefinition(
  styleUrl: 'https://exemple.test/map-style.json',
  bounds: GeoBox(west: 2, south: 48, east: 3, north: 49),
  minZoom: 8,
  maxZoom: 14,
  pixelRatio: 1,
);
const _region = OfflineRegion(id: 7, definition: _definition);

DownloadProgress _progress(int done, {bool complete = false, int? tiles}) =>
    DownloadProgress(
      region: _region,
      status: OfflineRegionStatus(
        downloadState: OfflineRegionDownloadState.active,
        completedResourceCount: done,
        completedResourceSize: done * 1000,
        completedTileCount: tiles ?? done,
        completedTileSize: done * 1000,
        requiredResourceCount: 4,
        requiredTileCount: 4,
        requiredResourceCountIsPrecise: true,
        complete: complete,
      ),
    );

OfflineRegion _saved(int id, String name, int date) => OfflineRegion(
  id: id,
  definition: _definition,
  metadata: {'name': name, 'size': 100, 'downloadedAt': date},
);

void main() {
  const paris = GeoPosition(latitude: 48.8566, longitude: 2.3522);
  late _MockManager manager;
  late MapLibreMapZoneRepository repository;
  late StreamController<DownloadProgress> events;

  setUpAll(() => registerFallbackValue(_definition));

  setUp(() {
    manager = _MockManager();
    events = StreamController();
    addTearDown(() => unawaited(events.close()));
    repository = MapLibreMapZoneRepository(
      styleUrl: _definition.styleUrl,
      createManager: () async => manager,
      now: () => DateTime.fromMillisecondsSinceEpoch(42),
      stallLimit: const Duration(milliseconds: 50),
    );
    when(() => manager.downloadRegion(definition: any(named: 'definition')))
        .thenAnswer((_) => events.stream);
    when(() => manager.deleteRegion(regionId: any(named: 'regionId')))
        .thenAnswer((_) async {});
    when(() => manager.clearAmbientCache()).thenAnswer((_) async {});
    when(
      () => manager.updateRegionMetadata(
        regionId: any(named: 'regionId'),
        metadata: any(named: 'metadata'),
      ),
    ).thenAnswer((_) async => _region);
  });

  Stream<double> download({double radiusInMeters = 5000}) => repository
      .download(name: 'Paris', center: paris, radiusInMeters: radiusInMeters);

  test('télécharge 5 km autour du point, puis enregistre la zone', () async {
    events
      ..add(_progress(1))
      ..add(_progress(2))
      ..add(_progress(4, complete: true));

    expect(await download().toList(), [0.25, 0.5]);

    final definition =
        verify(
              () => manager.downloadRegion(
                definition: captureAny(named: 'definition'),
              ),
            ).captured.single
            as OfflineRegionDefinition;
    expect(definition.styleUrl, _definition.styleUrl);
    expect(definition.bounds.north - paris.latitude, closeTo(0.0449, 0.001));
    expect(definition.bounds.east - paris.longitude, closeTo(0.0683, 0.001));
    verify(
      () => manager.updateRegionMetadata(
        regionId: 7,
        metadata: {'name': 'Paris', 'size': 4000, 'downloadedAt': 42},
      ),
    ).called(1);
    verifyNever(() => manager.deleteRegion(regionId: any(named: 'regionId')));
  });

  test(
    'réseau perdu pour de bon : NetworkFailure et rien n\'est gardé',
    () async {
      events
        ..add(_progress(1))
        ..addError(
          const OfflineResourceException(
            regionId: 7,
            reason: OfflineResourceErrorReason.connection,
          ),
        );

      await expectLater(
        download(),
        emitsInOrder([0.25, emitsError(isA<NetworkFailure>())]),
      );
      verify(() => manager.deleteRegion(regionId: 7)).called(1);
    },
  );

  for (final reason in OfflineResourceErrorReason.values) {
    test('une tuile en échec (${reason.name}) n\'arrête pas tout', () async {
      events
        ..add(_progress(1))
        ..addError(OfflineResourceException(regionId: 7, reason: reason))
        ..add(_progress(4, complete: true));

      expect(await download().toList(), [0.25]);
      verifyNever(() => manager.deleteRegion(regionId: any(named: 'regionId')));
    });
  }

  test('le rayon choisi élargit la zone', () async {
    events.add(_progress(4, complete: true));
    await download(radiusInMeters: 10000).drain<void>();

    final definition =
        verify(
              () => manager.downloadRegion(
                definition: captureAny(named: 'definition'),
              ),
            ).captured.single
            as OfflineRegionDefinition;
    expect(definition.bounds.north - paris.latitude, closeTo(0.0898, 0.001));
  });

  test('style absent du serveur : échec, pas une zone vide', () async {
    events.add(_progress(1, complete: true, tiles: 0));

    await expectLater(download(), emitsError(isA<UnknownFailure>()));
    verifyInOrder([
      () => manager.deleteRegion(regionId: 7),
      () => manager.clearAmbientCache(),
    ]);
  });

  test('liste les zones récentes d\'abord, efface les incomplètes', () async {
    when(() => manager.listOfflineRegions()).thenAnswer(
      (_) async => [_saved(1, 'Lyon', 10), _region, _saved(2, 'Paris', 20)],
    );

    final zones = await repository.zones();

    expect(zones.map((z) => z.name), ['Paris', 'Lyon']);
    expect(zones.first.center.latitude, 48.5);
    // Carré d'un degré de haut : un demi-degré de rayon.
    expect(zones.first.radiusInMeters, 55660);
    verify(() => manager.deleteRegion(regionId: 7)).called(1);
  });

  test('ne touche pas à la zone en cours de téléchargement', () async {
    when(() => manager.listOfflineRegions()).thenAnswer((_) async => [_region]);
    final done = download().drain<void>();
    events.add(_progress(1));
    await pumpEventQueue();

    expect(await repository.zones(), isEmpty);
    verifyNever(() => manager.deleteRegion(regionId: any(named: 'regionId')));
    events.add(_progress(4, complete: true));
    await done;
  });
}
