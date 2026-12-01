import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

// Couleur des icônes de la barre d'état (heure, batterie). Sans effet sous une AppBar : elle pose son propre style.
class StatusBarStyle extends StatelessWidget {
  const StatusBarStyle({super.key, required this.child, required this.light});

  const StatusBarStyle.dark({super.key, required this.child}) : light = false;

  const StatusBarStyle.light({super.key, required this.child}) : light = true;

  // Icônes claires sur un fond sombre, foncées sur un fond clair.
  StatusBarStyle.forBackground(
    Color background, {
    super.key,
    required this.child,
  }) : light =
           ThemeData.estimateBrightnessForColor(background) == Brightness.dark;

  final Widget child;
  final bool light;

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: light ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark,
      child: child,
    );
  }
}
