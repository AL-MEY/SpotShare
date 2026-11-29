import 'package:flutter_test/flutter_test.dart';
import 'package:spotshare/core/format/one_decimal.dart';
import 'package:spotshare/i18n/strings.g.dart';

void main() {
  test('une décimale, séparateur selon la langue', () async {
    final fr = await AppLocale.fr.build();
    final en = await AppLocale.en.build();

    expect(formatOneDecimal(fr, 4), '4,0');
    expect(formatOneDecimal(en, 4.56), '4.6');
  });
}
