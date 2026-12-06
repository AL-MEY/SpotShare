import 'package:flutter/material.dart';
import 'package:spotshare/core/theme/app_theme.dart';

// Dégradés sombres en haut et en bas : le texte blanc reste lisible sur une photo claire.
class FeedScrim extends StatelessWidget {
  const FeedScrim({super.key});

  @override
  Widget build(BuildContext context) {
    final scrim = context.appTheme.colors.scrim;
    final clear = scrim.withValues(alpha: 0);
    return IgnorePointer(
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [scrim, clear, clear, scrim],
            stops: const [0, 0.25, 0.55, 1],
          ),
        ),
      ),
    );
  }
}
