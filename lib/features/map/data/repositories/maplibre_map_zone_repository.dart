import 'dart:async';
import 'dart:math' as math;

import 'package:maplibre/maplibre.dart';
import 'package:spotshare/core/error/failure.dart';
import 'package:spotshare/core/error/firebase_failure.dart';
import 'package:spotshare/features/map/domain/entities/map_zone.dart';
import 'package:spotshare/features/map/domain/repositories/map_zone_repository.dart';
import 'package:spotshare/features/spot/domain/entities/geo_position.dart';

// Les zones vivent dans la base de MapLibre, celle que la carte lit déjà : rien à changer pour les afficher.
class MapLibreMapZoneRepository implements MapZoneRepository {
  MapLibreMapZoneRepository({
    required this._styleUrl,
    this._createManager = OfflineManager.createInstance,
    this._now = DateTime.now,
    this._stallLimit = const Duration(seconds: 30),
  });

  // En dessous du zoom 8 on voit tout le pays ; au-delà de 14, la carte agrandit les tuiles du niveau 14.
  static const _minZoom = 8.0;
  static const _maxZoom = 14.0;
  static const _metersPerDegree = 111320.0;

  // Clés des informations rangées avec chaque zone.
  static const _name = 'name';
  static const _size = 'size';
  static const _date = 'downloadedAt';

  final String _styleUrl;
  final Future<OfflineManager> Function() _createManager;
  final DateTime Function() _now;
  // Sans aucun progrès pendant ce temps, on abandonne.
  final Duration _stallLimit;

  Future<OfflineManager>? _opened;
  var _downloading = false;

  Future<OfflineManager> get _manager => _opened ??= _createManager();

  Future<void> dispose() async => (await _opened)?.dispose();

  @override
  Future<List<MapZone>> zones() async {
    try {
      final manager = await _manager;
      final zones = <MapZone>[];
      for (final region in await manager.listOfflineRegions()) {
        final zone = _toZone(region);
        if (zone != null) {
          zones.add(zone);
        } else if (!_downloading) {
          // App fermée pendant le téléchargement : ce morceau incomplet ne sert à rien.
          await manager.deleteRegion(regionId: region.id);
        }
      }
      return zones..sort((a, b) => b.downloadedAt.compareTo(a.downloadedAt));
    } catch (e) {
      throw failureFrom(e);
    }
  }

  @override
  Stream<double> download({
    required String name,
    required GeoPosition center,
    required double radiusInMeters,
  }) async* {
    _downloading = true;
    int? regionId;
    var saved = false;
    var badStyle = false;
    try {
      final manager = await _manager;
      final events = manager
          .downloadRegion(definition: _definition(center, radiusInMeters))
          // Tuile refusée ou coupure passagère : MapLibre réessaie seul, inutile de tout annuler.
          .handleError(
            (_) {},
            test: (error) => error is OfflineResourceException,
          )
          .timeout(_stallLimit);
      await for (final event in events) {
        regionId = event.region.id;
        if (event.downloadCompleted) {
          // Style absent de Hosting : la page d'accueil répond à sa place et MapLibre « réussit » sans tuile.
          badStyle = event.status.completedTileCount == 0;
          if (badStyle) throw StateError('Style de carte absent : $_styleUrl');
          await _save(manager, event, name);
          saved = true;
          break;
        }
        yield event.progress ?? 0;
      }
      if (!saved) throw const NetworkFailure();
    } catch (e) {
      throw failureFrom(e);
    } finally {
      _downloading = false;
      if (!saved && regionId != null) {
        final manager = await _manager;
        await manager.deleteRegion(regionId: regionId);
        // MapLibre garderait la mauvaise réponse et ne redemanderait jamais le style.
        if (badStyle) await manager.clearAmbientCache();
      }
    }
  }

  @override
  Future<void> delete(int id) async {
    try {
      await (await _manager).deleteRegion(regionId: id);
    } catch (e) {
      throw failureFrom(e);
    }
  }

  // Le nom et la taille ne sont écrits qu'à la fin : une zone sans eux est incomplète.
  Future<void> _save(
    OfflineManager manager,
    DownloadProgress event,
    String name,
  ) async {
    await manager.updateRegionMetadata(
      regionId: event.region.id,
      metadata: {
        _name: name,
        _size: event.status.completedResourceSize,
        _date: _now().millisecondsSinceEpoch,
      },
    );
  }

  OfflineRegionDefinition _definition(
    GeoPosition center,
    double radiusInMeters,
  ) {
    final latitudeSpan = radiusInMeters / _metersPerDegree;
    final longitudeSpan =
        latitudeSpan / math.cos(center.latitude * math.pi / 180);
    return OfflineTilePyramidRegionDefinition(
      styleUrl: _styleUrl,
      bounds: GeoBox(
        west: center.longitude - longitudeSpan,
        south: center.latitude - latitudeSpan,
        east: center.longitude + longitudeSpan,
        north: center.latitude + latitudeSpan,
      ),
      minZoom: _minZoom,
      maxZoom: _maxZoom,
      pixelRatio: 1,
    );
  }

  static MapZone? _toZone(OfflineRegion region) {
    final bounds = region.definition.bounds;
    return switch (region.metadata) {
      {
        _name: final String name,
        _size: final int size,
        _date: final int date,
      } =>
        MapZone(
          id: region.id,
          name: name,
          center: GeoPosition(
            latitude: (bounds.south + bounds.north) / 2,
            longitude: (bounds.west + bounds.east) / 2,
          ),
          // Déduit du carré enregistré, arrondi au mètre.
          radiusInMeters: ((bounds.north - bounds.south) / 2 * _metersPerDegree)
              .roundToDouble(),
          sizeInBytes: size,
          downloadedAt: DateTime.fromMillisecondsSinceEpoch(date),
        ),
      _ => null,
    };
  }
}
