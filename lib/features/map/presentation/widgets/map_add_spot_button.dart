import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:spotshare/core/router/app_router.dart';
import 'package:spotshare/core/theme/app_theme.dart';
import 'package:spotshare/i18n/strings.g.dart';

// Ouvre le formulaire de création. La carte ne connaît que la route : elle n'importe rien de la feature spot_editor.
class MapAddSpotButton extends StatelessWidget {
  const MapAddSpotButton({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = context.appTheme;
    return Material(
      color: theme.colors.action,
      shape: const CircleBorder(),
      shadowColor: theme.colors.scrim,
      elevation: theme.spacing.spacing3xs,
      child: IconButton(
        tooltip: context.t.map.addSpot,
        icon: Icon(Icons.add, color: theme.colors.onAction),
        onPressed: () => context.push(AppRoutes.spotCreate),
      ),
    );
  }
}
