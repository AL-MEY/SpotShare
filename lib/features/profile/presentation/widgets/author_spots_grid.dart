import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:spotshare/core/error/failure.dart';
import 'package:spotshare/features/profile/presentation/providers/profile_providers.dart';
import 'package:spotshare/features/profile/presentation/widgets/profile_message.dart';
import 'package:spotshare/features/profile/presentation/widgets/profile_spot_grid.dart';
import 'package:spotshare/features/profile/presentation/widgets/profile_spot_tile.dart';
import 'package:spotshare/i18n/strings.g.dart';

// Spots publiés par l'utilisateur (sliver).
class AuthorSpotsGrid extends ConsumerWidget {
  const AuthorSpotsGrid({super.key, required this.userId, required this.isMe});

  final String userId;
  final bool isMe;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.t.profile;
    return switch (ref.watch(authorSpotsProvider(userId))) {
      AsyncValue(value: final spots?) when spots.isEmpty => ProfileMessage(
        isMe ? t.empty.mySpots : t.empty.spots,
      ),
      AsyncValue(value: final spots?) => ProfileSpotGrid(
        children: [for (final spot in spots) ProfileSpotTile(spot: spot)],
      ),
      AsyncError(:final error) => ProfileMessage(
        error is NetworkFailure
            ? context.t.errors.notLoaded.spots
            : t.spotsError,
        onRetry: () => ref.invalidate(authorSpotsProvider(userId)),
      ),
      _ => const ProfileMessage.loading(),
    };
  }
}
