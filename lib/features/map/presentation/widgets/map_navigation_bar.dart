import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:spotshare/core/router/app_router.dart';
import 'package:spotshare/core/widgets/app_navigation_bar.dart';
import 'package:spotshare/core/widgets/app_navigation_destination.dart';
import 'package:spotshare/i18n/strings.g.dart';

// Barre de l'app : la carte l'affiche, le feed, les favoris et le profil la reçoivent du routeur (sans connaître map).
class MapNavigationBar extends StatelessWidget {
  const MapNavigationBar({super.key, this.selectedIndex = mapIndex});

  static const mapIndex = 0;
  static const feedIndex = 1;
  static const _addSpotIndex = 2;
  static const favoritesIndex = 3;
  static const profileIndex = 4;

  // Onglet de l'écran qui affiche la barre (carte, feed, favoris ou profil).
  final int selectedIndex;

  // Toucher l'onglet déjà affiché ne fait rien.
  void _open(BuildContext context, int index, String location) {
    if (index != selectedIndex) context.go(location);
  }

  @override
  Widget build(BuildContext context) {
    final t = context.t.map;
    return AppNavigationBar(
      selectedIndex: selectedIndex,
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
        AppNavigationDestination(
          icon: Icons.favorite_outline_rounded,
          label: t.favorites,
        ),
        AppNavigationDestination(icon: Icons.person_outline, label: t.profile),
      ],
      onSelected: (index) => switch (index) {
        mapIndex => _open(context, mapIndex, AppRoutes.home),
        feedIndex => _open(context, feedIndex, AppRoutes.feed),
        _addSpotIndex => context.push(AppRoutes.spotCreate),
        favoritesIndex => _open(context, favoritesIndex, AppRoutes.favorites),
        profileIndex => _open(context, profileIndex, AppRoutes.profile),
        _ => null,
      },
    );
  }
}
