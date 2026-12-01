import 'package:flutter/widgets.dart';

class AppNavigationDestination {
  const AppNavigationDestination({
    required this.icon,
    required this.label,
    this.isPrimary = false,
  });

  final IconData icon;
  final String label;

  // Action centrale (ajouter un spot) : cerclée, jamais affichée comme sélectionnée.
  final bool isPrimary;
}
