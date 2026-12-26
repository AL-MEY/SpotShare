import 'package:flutter/material.dart';
import 'package:spotshare/core/feedback/app_haptics.dart';
import 'package:spotshare/core/format/distance_label.dart';
import 'package:spotshare/i18n/strings.g.dart';

// Curseur à crans : chaque cran est un rayon de la liste, désigné par son indice.
class RadiusSlider extends StatelessWidget {
  const RadiusSlider({
    required this.radiiInMeters,
    required this.index,
    required this.onChanged,
    this.onChangeEnd,
    super.key,
  });

  final List<double> radiiInMeters;
  final int index;
  final ValueChanged<int> onChanged;
  final ValueChanged<int>? onChangeEnd;

  @override
  Widget build(BuildContext context) {
    final label = distanceLabel(context.t, radiiInMeters[index]);
    return Slider(
      value: index.toDouble(),
      max: (radiiInMeters.length - 1).toDouble(),
      divisions: radiiInMeters.length - 1,
      label: label,
      semanticFormatterCallback: (_) => label,
      onChanged: (value) {
        if (value.round() == index) return;
        AppHaptics.selection();
        onChanged(value.round());
      },
      onChangeEnd: (value) => onChangeEnd?.call(value.round()),
    );
  }
}
