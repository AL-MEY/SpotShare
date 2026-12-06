import 'package:spotshare/core/format/one_decimal.dart';
import 'package:spotshare/i18n/strings.g.dart';

// « 350 m » sous le kilomètre (arrondi à 10 m), « 1,2 km » au-delà, « 2 km » pour un nombre rond.
String distanceLabel(Translations t, double meters) {
  if (meters < 1000) {
    return t.map.meters(n: (meters / 10).round() * 10);
  }
  final kilometers = (meters / 100).round() / 10;
  final whole = kilometers == kilometers.roundToDouble();
  return t.map.kilometers(
    n: whole ? '${kilometers.round()}' : formatOneDecimal(t, kilometers),
  );
}
