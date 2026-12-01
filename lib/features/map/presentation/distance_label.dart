import 'package:spotshare/core/format/one_decimal.dart';
import 'package:spotshare/i18n/strings.g.dart';

// « 350 m » sous le kilomètre (arrondi à 10 m), « 1,2 km » au-delà.
String distanceLabel(Translations t, double meters) {
  if (meters < 1000) {
    return t.map.meters(n: (meters / 10).round() * 10);
  }
  return t.map.kilometers(n: formatOneDecimal(t, meters / 1000));
}
