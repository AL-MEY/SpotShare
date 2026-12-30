import 'dart:convert';
import 'dart:io';
import 'dart:ui';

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

  String hex(Color color) =>
      '#${(color.toARGB32() & 0xFFFFFF).toRadixString(16).padLeft(6, '0')}';

  final light = lightTheme.extension<AppTheme>()!.colors;
  final dark = darkTheme.extension<AppTheme>()!.colors;

  test(
    'le relief est visible au départ et les bâtiments à plat sont masqués',
    () {
      final style = styleOf(light);
      final extruded = layer(style, buildings3dLayerId);
      final flat = layer(style, buildingsFlatLayerId);

      expect(extruded['type'], 'fill-extrusion');
      expect(extruded['layout'], isNull);
      expect((flat['layout'] as Map<String, dynamic>)['visibility'], 'none');
    },
  );

  test('les couleurs viennent des tokens du thème', () {
    final style = styleOf(dark);

    expect(paint(style, 'background')['background-color'], hex(dark.mapLand));
    expect(paint(style, 'water')['fill-color'], hex(dark.mapWater));
    expect(paint(style, 'road-minor')['line-color'], hex(dark.mapRoad));
    expect(paint(style, 'road-major')['line-color'], hex(dark.mapRoadMajor));
    expect(
      paint(style, buildings3dLayerId)['fill-extrusion-color'],
      containsAll([hex(dark.mapBuilding), hex(dark.mapBuildingTall)]),
    );
  });

  // Une adresse différente, et les zones téléchargées ne seraient plus retrouvées.
  test('le style des zones hors ligne a la même source de tuiles', () {
    final hosted = jsonDecode(
      File('hosting/map-style.json').readAsStringSync(),
    ) as Map<String, dynamic>;

    expect(hosted['sources'], styleOf(light)['sources']);
  });

  test('le style change entre clair et sombre', () {
    expect(buildMapStyle(light), isNot(buildMapStyle(dark)));
  });
}
