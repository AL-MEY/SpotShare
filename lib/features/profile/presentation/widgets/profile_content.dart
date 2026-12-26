import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:spotshare/core/error/failure.dart';
import 'package:spotshare/core/error/failure_message.dart';
import 'package:spotshare/core/network/connectivity_provider.dart';
import 'package:spotshare/core/theme/app_theme.dart';
import 'package:spotshare/core/widgets/app_message.dart';
import 'package:spotshare/core/widgets/offline_banner.dart';
import 'package:spotshare/features/auth/presentation/providers/auth_providers.dart';
import 'package:spotshare/features/profile/domain/entities/profile_tab.dart';
import 'package:spotshare/features/profile/presentation/providers/profile_providers.dart';
import 'package:spotshare/features/profile/presentation/widgets/author_spots_grid.dart';
import 'package:spotshare/features/profile/presentation/widgets/favorite_spots_grid.dart';
import 'package:spotshare/features/profile/presentation/widgets/profile_header.dart';
import 'package:spotshare/features/profile/presentation/widgets/profile_stats_row.dart';
import 'package:spotshare/features/profile/presentation/widgets/profile_tabs.dart';
import 'package:spotshare/i18n/strings.g.dart';

// En-tête, chiffres, onglets puis grille : un seul défilement.
class ProfileContent extends ConsumerWidget {
  const ProfileContent({
    super.key,
    required this.userId,
    required this.bottomInset,
  });

  final String userId;

  // Place laissée sous la grille (barre de navigation).
  final double bottomInset;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final spacing = context.appTheme.spacing;
    final online = ref.watch(isOnlineNowProvider);
    final isMe = ref.watch(currentUserIdProvider) == userId;
    // Les favoris sont privés : seul mon profil a l'onglet.
    final tab = isMe ? ref.watch(profileTabProvider) : ProfileTab.spots;
    final missing = ref.watch(
      userProfileProvider(userId).select((s) => s.hasValue && s.value == null),
    );
    if (missing) {
      const failure = NotFoundFailure();
      return AppMessage(
        icon: Icons.person_off_outlined,
        title: failure.title(context.t),
        message: failure.message(context.t),
      );
    }
    return CustomScrollView(
      slivers: [
        SliverSafeArea(
          bottom: false,
          sliver: SliverPadding(
            padding: EdgeInsets.fromLTRB(
              spacing.spacingL,
              spacing.spacing3xl,
              spacing.spacingL,
              spacing.spacingL,
            ),
            sliver: SliverToBoxAdapter(
              child: Column(
                spacing: spacing.spacingL,
                children: [
                  if (!online) const OfflineBanner(),
                  ProfileHeader(userId: userId, isMe: isMe),
                  ProfileStatsRow(userId: userId),
                  if (isMe) const ProfileTabs(),
                ],
              ),
            ),
          ),
        ),
        switch (tab) {
          ProfileTab.spots => AuthorSpotsGrid(userId: userId, isMe: isMe),
          ProfileTab.favorites => const FavoriteSpotsGrid(),
        },
        SliverSafeArea(
          top: false,
          sliver: SliverToBoxAdapter(child: SizedBox(height: bottomInset)),
        ),
      ],
    );
  }
}
