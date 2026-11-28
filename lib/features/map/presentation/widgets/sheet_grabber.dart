import 'package:flutter/material.dart';
import 'package:spotshare/core/theme/app_theme.dart';

// Poignée du panneau : se tire, et se touche pour déplier ou replier la liste.
class SheetGrabber extends StatelessWidget {
  const SheetGrabber({super.key, required this.label, required this.onTap});

  static const _width = 36.0;
  static const _touchHeight = 28.0;

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = context.appTheme;
    return Semantics(
      button: true,
      label: label,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: SizedBox(
          height: _touchHeight,
          child: Center(
            child: SizedBox(
              width: _width,
              height: theme.spacing.spacing2xs,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: theme.colors.borderSubtle,
                  borderRadius: BorderRadius.circular(theme.radius.full),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
