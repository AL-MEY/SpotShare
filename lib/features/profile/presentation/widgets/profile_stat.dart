import 'package:flutter/material.dart';
import 'package:spotshare/core/theme/app_theme.dart';

// Un chiffre et son libellé, lus ensemble par le lecteur d'écran.
class ProfileStat extends StatelessWidget {
  const ProfileStat({super.key, required this.value, required this.label});

  final int value;
  final String label;

  @override
  Widget build(BuildContext context) {
    final theme = context.appTheme;
    return Expanded(
      child: MergeSemantics(
        child: Column(
          children: [
            Text('$value', style: theme.textStyles.h3),
            Text(
              label,
              style: theme.textStyles.b3.copyWith(
                color: theme.colors.foregroundMuted,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
