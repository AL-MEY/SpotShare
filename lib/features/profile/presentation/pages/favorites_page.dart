import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:spotshare/core/network/connectivity_provider.dart';
import 'package:spotshare/core/theme/app_theme.dart';
import 'package:spotshare/core/widgets/bottom_navigation_slot.dart';
import 'package:spotshare/core/widgets/offline_banner.dart';
import 'package:spotshare/core/widgets/status_bar_style.dart';
import 'package:spotshare/features/profile/presentation/widgets/favorite_spots_grid.dart';
import 'package:spotshare/i18n/strings.g.dart';

// Onglet Favoris : les spots que j'ai aimés. La barre vient du routeur, comme pour le profil.
class FavoritesPage extends ConsumerWidget {
  const FavoritesPage({required this.navigationBar, super.key});

  final Widget navigationBar;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = context.appTheme;
    final spacing = theme.spacing;
    final online = ref.watch(isOnlineNowProvider);
    return StatusBarStyle.forBackground(
      theme.colors.background,
      child: Scaffold(
        body: Stack(
          fit: StackFit.expand,
          children: [
            CustomScrollView(
              slivers: [
                SliverSafeArea(
                  bottom: false,
                  sliver: SliverPadding(
                    padding: EdgeInsets.all(spacing.spacingL),
                    sliver: SliverToBoxAdapter(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        spacing: spacing.spacingM,
                        children: [
                          Semantics(
                            header: true,
                            child: Text(
                              context.t.profile.favorites,
                              style: theme.textStyles.h1,
                            ),
                          ),
                          if (!online) const OfflineBanner(),
                        ],
                      ),
                    ),
                  ),
                ),
                const FavoriteSpotsGrid(),
                SliverSafeArea(
                  top: false,
                  sliver: SliverToBoxAdapter(
                    child: SizedBox(
                      height: BottomNavigationSlot.insetOf(context),
                    ),
                  ),
                ),
              ],
            ),
            BottomNavigationSlot(child: navigationBar),
          ],
        ),
      ),
    );
  }
}
