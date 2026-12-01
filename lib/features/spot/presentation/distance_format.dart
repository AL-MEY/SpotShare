import 'package:spotshare/core/format/one_decimal.dart';
import 'package:spotshare/i18n/strings.g.dart';

String formatDistance(Translations t, double meters) {
  final place = t.spot.place;
  if (meters < 1000) return place.meters(n: (meters / 10).round() * 10);
  return place.kilometers(n: formatOneDecimal(t, meters / 1000));
}
