import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:spotshare/core/theme/app_theme.dart';
import 'package:spotshare/core/theme/app_theme_impl.dart';
import 'package:spotshare/features/map/presentation/map_style.dart';

void main() {
  Map<String, dynamic> styleOf(AppColorsTheme colors) =>
      jsonDecode(buildMapStyle(colors)) as Map<String, dynamic>;

  Map<String, dynamic> layer(Map<String, dynamic> style, String id) =>
      (style['layers'] as List).cast<Map<String, dynamic>>().firstWhere(
        (l) => l['id'] == id,
      );

  Map<String, dynamic> paint(Map<String, dynamic> style, String id) =>
      layer(style, id)['paint'] as Map<String, dynamic>;

  final light = lightTheme.extension<AppTheme>()!.colors;
  final dark = darkTheme.extension<AppTheme>()!.colors;

  test('est un style MapLibre v8 branché sur une source vectorielle', () {
    final style = styleOf(light);

    expect(style['version'], 8);
    final source =
        (style['sources'] as Map<String, dynamic>).values.single
            as Map<String, dynamic>;
    expect(source['type'], 'vector');
  });

  test('les bâtiments sont extrudés depuis les données de la carte', () {
    final style = styleOf(light);

    expect(layer(style, buildings3dLayerId)['type'], 'fill-extrusion');
    expect(layer(style, buildings3dLayerId)['source-layer'], 'building');
  });

  test('les couleurs viennent des tokens du thème', () {
    final style = styleOf(light);

    expect(paint(style, 'background')['background-color'], '#eaeef4');
    expect(paint(style, 'water')['fill-color'], '#8cc8f5');
    expect(paint(style, 'road-minor')['line-color'], '#ffffff');
    expect(paint(style, 'road-major')['line-color'], '#ffe7a3');
  });

  test('les bâtiments se détachent du terrain et des routes', () {
    expect(light.mapBuilding, isNot(light.mapLand));
    expect(light.mapBuilding, isNot(light.mapRoad));
    expect(dark.mapBuilding, isNot(dark.mapLand));
    expect(dark.mapBuilding, isNot(dark.mapRoad));
  });

  test('la teinte des bâtiments suit leur hauteur', () {
    final color =
        paint(styleOf(light), buildings3dLayerId)['fill-extrusion-color']
            as List<dynamic>;

    expect(color.first, 'interpolate');
    expect(color, containsAll(['#d0daf0', '#a3b6df']));
  });

  test('les bâtiments sortent du sol en zoomant', () {
    final height =
        paint(styleOf(light), buildings3dLayerId)['fill-extrusion-height']
            as List<dynamic>;

    expect(height.sublist(0, 3), [
      'interpolate',
      ['linear'],
      ['zoom'],
    ]);
    expect(height[4], 0);
    expect(height.last, ['get', 'render_height']);
  });

  test('la vue 2D a son calque de bâtiments à plat, masqué au départ', () {
    final flat = layer(styleOf(light), buildingsFlatLayerId);

    expect(flat['type'], 'fill');
    expect((flat['layout'] as Map<String, dynamic>)['visibility'], 'none');
  });

  test('le style change entre clair et sombre', () {
    expect(buildMapStyle(light), isNot(buildMapStyle(dark)));
  });
}
