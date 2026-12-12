import 'package:flutter/material.dart';
import 'package:spotshare/core/feedback/app_haptics.dart';

// Choix exclusif entre quelques options, avec retour haptique. Le style vient de segmentedButtonTheme.
class AppSegmentedControl<T> extends StatelessWidget {
  const AppSegmentedControl({
    required this.segments,
    required this.selected,
    required this.onChanged,
    super.key,
  });

  final List<ButtonSegment<T>> segments;
  final T selected;
  final ValueChanged<T> onChanged;

  @override
  Widget build(BuildContext context) => SegmentedButton<T>(
    showSelectedIcon: false,
    segments: segments,
    selected: {selected},
    onSelectionChanged: (selection) {
      AppHaptics.selection();
      onChanged(selection.single);
    },
  );
}
