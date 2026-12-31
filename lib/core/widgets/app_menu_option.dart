import 'package:flutter/widgets.dart';

class AppMenuOption<T> {
  const AppMenuOption({
    required this.value,
    required this.label,
    this.icon,
    this.enabled = true,
    this.isDanger = false,
  });

  final T value;
  final String label;
  final IconData? icon;
  final bool enabled;
  // Action destructrice, en rouge.
  final bool isDanger;
}
