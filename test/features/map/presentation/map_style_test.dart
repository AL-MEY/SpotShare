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

  test('les bâtiments sont extrudés à leur hauteur réelle', () {
    final style = styleOf(light);

    expect(layer(style, 'building-3d')['type'], 'fill-extrusion');
    expect(paint(style, 'building-3d')['fill-extrusion-height'], [
      'get',
      'render_height',
    ]);
  });

  test('les couleurs viennent des tokens du thème', () {
    final style = styleOf(light);

    expect(paint(style, 'background')['background-color'], '#eaeef4');
    expect(paint(style, 'water')['fill-color'], '#a8d2f2');
    expect(paint(style, 'road-major')['line-color'], '#ffffff');
  });

  test('le style change entre clair et sombre', () {
    expect(buildMapStyle(light), isNot(buildMapStyle(dark)));
  });
}
