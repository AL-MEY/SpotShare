import 'package:flutter_test/flutter_test.dart';
import 'package:spotshare/core/format/distance_label.dart';
import 'package:spotshare/i18n/strings.g.dart';

void main() {
  late Translations fr;
  late Translations en;

  setUpAll(() async {
    fr = await AppLocale.fr.build();
    en = await AppLocale.en.build();
  });

  test('arrondit à 10 m sous le kilomètre', () {
    expect(distanceLabel(fr, 347), '350 m');
    expect(distanceLabel(fr, 4), '0 m');
  });

  test('passe en kilomètres avec une décimale, selon la langue', () {
    expect(distanceLabel(fr, 1240), '1,2 km');
    expect(distanceLabel(en, 1240), '1.2 km');
  });

  test('écrit un nombre rond de kilomètres sans décimale', () {
    expect(distanceLabel(fr, 2000), '2 km');
    expect(distanceLabel(fr, 9980), '10 km');
    expect(distanceLabel(en, 20000), '20 km');
  });
}
