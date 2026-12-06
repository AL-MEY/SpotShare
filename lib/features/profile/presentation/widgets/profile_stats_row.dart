import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:spotshare/core/theme/app_theme.dart';
import 'package:spotshare/features/profile/domain/entities/profile_stats.dart';
import 'package:spotshare/features/profile/presentation/providers/profile_providers.dart';
import 'package:spotshare/features/profile/presentation/widgets/profile_stat.dart';
import 'package:spotshare/i18n/strings.g.dart';

// Spots publiés, favoris et avis reçus sur ces spots.
class ProfileStatsRow extends ConsumerWidget {
  const ProfileStatsRow({super.key, required this.userId});

  final String userId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = context.appTheme;
    final t = context.t.profile.stats;
    // Chiffres à 0 pendant le chargement : la ligne garde sa hauteur.
    final stats =
        ref.watch(profileStatsProvider(userId)) ?? const ProfileStats();
    return DecoratedBox(
      decoration: BoxDecoration(
        color: theme.colors.surfaceMuted,
        borderRadius: BorderRadius.circular(theme.radius.rL),
      ),
      child: Padding(
        padding: EdgeInsets.symmetric(vertical: theme.spacing.spacingM),
        child: Row(
          children: [
            ProfileStat(
              value: stats.spotCount,
              label: t.spots(n: stats.spotCount),
            ),
            ProfileStat(value: stats.favoritesReceived, label: t.favorites),
            ProfileStat(value: stats.reviewsReceived, label: t.reviews),
          ],
        ),
      ),
    );
  }
}
