import 'dart:convert';
import 'dart:ui';

import 'package:spotshare/core/theme/app_theme.dart';

const _source = 'openmaptiles';
// « latest » : adresse fixe des tuiles. Celle que publie OpenFreeMap porte une date et change chaque semaine :
// une zone téléchargée ne serait plus retrouvée.
const _tilesUrl = 'https://tiles.openfreemap.org/planet/latest/{z}/{x}/{y}.pbf';
const _attribution =
    '<a href="https://openfreemap.org">OpenFreeMap</a> '
    '<a href="https://www.openmaptiles.org/">&copy; OpenMapTiles</a> '
    'Data from <a href="https://www.openstreetmap.org/copyright">OpenStreetMap</a>';
const buildingsMinZoom = 14.0;
const buildings3dLayerId = 'building-3d';
const buildingsFlatLayerId = 'building-flat';

// Hauteur à partir de laquelle un bâtiment prend la teinte la plus soutenue.
const _tallBuildingHeight = 60;

// Style MapLibre (JSON) construit depuis les tokens du thème : clair et sombre sans fichier séparé.
String buildMapStyle(AppColorsTheme colors) => jsonEncode({
  'version': 8,
  'sources': {
    // Même source dans hosting/map-style.json, lu pour télécharger une zone.
    _source: {
      'type': 'vector',
      'tiles': [_tilesUrl],
      'minzoom': 0,
      'maxzoom': 14,
      'attribution': _attribution,
    },
  },
  // Lumière de côté : les façades se détachent des toits.
  'light': {
    'anchor': 'viewport',
    'color': '#ffffff',
    'intensity': 0.45,
    'position': [1.15, 210, 35],
  },
  'layers': [
    {
      'id': 'background',
      'type': 'background',
      'paint': {'background-color': _hex(colors.mapLand)},
    },
    _fill('green', 'landcover', colors.mapPark, [
      'match',
      ['get', 'class'],
      ['wood', 'grass'],
      true,
      false,
    ]),
    _fill('water', 'water', colors.mapWater, [
      '!=',
      ['get', 'brunnel'],
      'tunnel',
    ]),
    {
      'id': 'waterway',
      'type': 'line',
      'source': _source,
      'source-layer': 'waterway',
      'paint': {
        'line-color': _hex(colors.mapWater),
        'line-width': _zoomWidth(12, 1, 20, 8),
      },
    },
    _road('road-minor', colors.mapRoad, [
      'minor',
      'service',
      'track',
      'path',
    ], _zoomWidth(13, 0.5, 20, 16)),
    _road('road-major', colors.mapRoadMajor, [
      'motorway',
      'trunk',
      'primary',
      'secondary',
      'tertiary',
    ], _zoomWidth(8, 1, 20, 26)),
    // Vue 2D : empreintes à plat, masquées tant que la carte est en relief.
    {
      'id': buildingsFlatLayerId,
      'type': 'fill',
      'source': _source,
      'source-layer': 'building',
      'minzoom': buildingsMinZoom,
      'layout': {'visibility': 'none'},
      'paint': {
        'fill-color': _hex(colors.mapBuilding),
        'fill-outline-color': _hex(colors.mapBuildingTall),
      },
    },
    {
      'id': buildings3dLayerId,
      'type': 'fill-extrusion',
      'source': _source,
      'source-layer': 'building',
      'minzoom': buildingsMinZoom,
      'paint': {
        // Plus un bâtiment est haut, plus sa teinte est soutenue.
        'fill-extrusion-color': [
          'interpolate',
          ['linear'],
          ['get', 'render_height'],
          0,
          _hex(colors.mapBuilding),
          _tallBuildingHeight,
          _hex(colors.mapBuildingTall),
        ],
        // Les bâtiments sortent du sol en zoomant : de loin, un quartier dense reste lisible.
        'fill-extrusion-height': [
          'interpolate',
          ['linear'],
          ['zoom'],
          buildingsMinZoom,
          0,
          buildingsMinZoom + 1.5,
          ['get', 'render_height'],
        ],
        'fill-extrusion-base': [
          'interpolate',
          ['linear'],
          ['zoom'],
          buildingsMinZoom,
          0,
          buildingsMinZoom + 1.5,
          ['get', 'render_min_height'],
        ],
        'fill-extrusion-opacity': 1,
      },
    },
  ],
});

Map<String, Object?> _fill(
  String id,
  String sourceLayer,
  Color color,
  List<Object>? filter,
) => {
  'id': id,
  'type': 'fill',
  'source': _source,
  'source-layer': sourceLayer,
  'filter': ?filter,
  'paint': {'fill-color': _hex(color)},
};

Map<String, Object?> _road(
  String id,
  Color color,
  List<String> classes,
  List<Object> width,
) => {
  'id': id,
  'type': 'line',
  'source': _source,
  'source-layer': 'transportation',
  'filter': [
    'all',
    [
      'match',
      ['geometry-type'],
      ['LineString', 'MultiLineString'],
      true,
      false,
    ],
    [
      'match',
      ['get', 'class'],
      classes,
      true,
      false,
    ],
  ],
  'layout': {'line-cap': 'round', 'line-join': 'round'},
  'paint': {'line-color': _hex(color), 'line-width': width},
};

List<Object> _zoomWidth(double z0, double w0, double z1, double w1) => [
  'interpolate',
  ['exponential', 1.4],
  ['zoom'],
  z0,
  w0,
  z1,
  w1,
];

String _hex(Color color) {
  final rgb = color.toARGB32() & 0xFFFFFF;
  return '#${rgb.toRadixString(16).padLeft(6, '0')}';
}
