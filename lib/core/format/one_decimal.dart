import 'package:intl/intl.dart';
import 'package:spotshare/i18n/strings.g.dart';

// « 4,6 » en français, « 4.6 » en anglais.
String formatOneDecimal(Translations t, double value) =>
    NumberFormat.decimalPatternDigits(
      locale: t.$meta.locale.languageCode,
      decimalDigits: 1,
    ).format(value);
