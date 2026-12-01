import 'package:flutter/material.dart';
import 'package:spotshare/core/theme/app_theme.dart';

class SpotSheet extends StatelessWidget {
  const SpotSheet({super.key, required this.topGap, required this.child});

  final double topGap;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = context.appTheme;
    final radius = Radius.circular(theme.radius.rL);
    return SafeArea(
      bottom: false,
      child: Padding(
        padding: EdgeInsets.only(top: topGap),
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: theme.colors.surface,
            borderRadius: BorderRadius.vertical(top: radius),
            boxShadow: theme.shadows.float,
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.vertical(top: radius),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Padding(
                  padding: EdgeInsets.symmetric(
                    vertical: theme.spacing.spacingXs,
                  ),
                  child: Center(
                    child: Container(
                      width: theme.spacing.spacing3xl,
                      height: theme.spacing.spacing2xs,
                      decoration: BoxDecoration(
                        color: theme.colors.border,
                        borderRadius: BorderRadius.circular(theme.radius.full),
                      ),
                    ),
                  ),
                ),
                Expanded(child: child),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
