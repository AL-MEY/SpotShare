import 'package:flutter/material.dart';
import 'package:spotshare/core/theme/app_theme.dart';
import 'package:spotshare/core/widgets/app_navigation_bar.dart';

// Place de la barre de navigation flottante, en bas d'une page en Stack.
class BottomNavigationSlot extends StatelessWidget {
  const BottomNavigationSlot({required this.child, super.key});

  // À laisser vide sous le contenu, pour qu'il défile au-dessus de la barre.
  static double insetOf(BuildContext context) =>
      AppNavigationBar.height + context.appTheme.spacing.spacingL * 2;

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final inset = context.appTheme.spacing.spacingL;
    return Align(
      alignment: Alignment.bottomCenter,
      child: SafeArea(
        top: false,
        child: Padding(
          padding: EdgeInsets.fromLTRB(inset, 0, inset, inset),
          child: child,
        ),
      ),
    );
  }
}
