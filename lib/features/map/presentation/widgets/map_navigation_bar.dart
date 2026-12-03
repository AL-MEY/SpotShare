import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:spotshare/core/router/app_router.dart';
import 'package:spotshare/core/widgets/app_navigation_bar.dart';
import 'package:spotshare/core/widgets/app_navigation_destination.dart';
import 'package:spotshare/features/map/presentation/widgets/account_sheet.dart';
import 'package:spotshare/i18n/strings.g.dart';

class MapNavigationBar extends StatelessWidget {
  const MapNavigationBar({super.key});

  static const _feedIndex = 1;
  static const _addSpotIndex = 2;
  static const _accountIndex = 3;

  void _showFeedSoon(BuildContext context) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(context.t.map.feedSoon)));
  }

  @override
  Widget build(BuildContext context) {
    final t = context.t.map;
    return AppNavigationBar(
      selectedIndex: 0,
      destinations: [
        AppNavigationDestination(icon: Icons.map_outlined, label: t.tab),
        AppNavigationDestination(
          icon: Icons.smart_display_outlined,
          label: t.feed,
        ),
        AppNavigationDestination(
          icon: Icons.add,
          label: t.addSpot,
          isPrimary: true,
        ),
        AppNavigationDestination(icon: Icons.person_outline, label: t.profile),
      ],
      onSelected: (index) => switch (index) {
        _feedIndex => _showFeedSoon(context),
        _addSpotIndex => context.push(AppRoutes.spotCreate),
        _accountIndex => showAccountSheet(context),
        _ => null,
      },
    );
  }
}
