import 'package:intl/intl.dart';
import 'package:spotshare/i18n/strings.g.dart';

// « 350 m » sous le kilomètre (arrondi à 10 m), « 1,2 km » au-delà.
String distanceLabel(Translations t, double meters) {
  if (meters < 1000) {
    return t.map.meters(n: (meters / 10).round() * 10);
  }
  final kilometers = NumberFormat.decimalPatternDigits(
    locale: t.$meta.locale.languageCode,
    decimalDigits: 1,
  ).format(meters / 1000);
  return t.map.kilometers(n: kilometers);
}
