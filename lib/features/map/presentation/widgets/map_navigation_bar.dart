import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:spotshare/core/router/app_router.dart';
import 'package:spotshare/core/theme/app_theme.dart';
import 'package:spotshare/core/widgets/app_navigation_bar.dart';
import 'package:spotshare/core/widgets/app_navigation_destination.dart';
import 'package:spotshare/i18n/strings.g.dart';

// Barre flottante en bas de la carte. Le « + » ouvre le formulaire : la carte ne connaît que la route, rien de spot_editor.
class MapNavigationBar extends StatelessWidget {
  const MapNavigationBar({super.key});

  static const _addSpotIndex = 1;

  @override
  Widget build(BuildContext context) {
    final t = context.t.map;
    return Align(
      alignment: Alignment.bottomCenter,
      child: SafeArea(
        top: false,
        child: Padding(
          padding: EdgeInsets.all(context.appTheme.spacing.spacingL),
          child: AppNavigationBar(
            selectedIndex: 0,
            destinations: [
              AppNavigationDestination(icon: Icons.map_outlined, label: t.tab),
              AppNavigationDestination(
                icon: Icons.add,
                label: t.addSpot,
                isPrimary: true,
              ),
            ],
            onSelected: (index) {
              if (index == _addSpotIndex) context.push(AppRoutes.spotCreate);
            },
          ),
        ),
      ),
    );
  }
}
