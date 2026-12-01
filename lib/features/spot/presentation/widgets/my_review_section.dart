import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:spotshare/core/error/failure.dart';
import 'package:spotshare/core/error/failure_message.dart';
import 'package:spotshare/core/theme/app_theme.dart';
import 'package:spotshare/features/auth/presentation/providers/auth_providers.dart';
import 'package:spotshare/features/spot/presentation/providers/spot_providers.dart';
import 'package:spotshare/features/spot/presentation/widgets/my_review_tile.dart';
import 'package:spotshare/i18n/strings.g.dart';

class MyReviewSection extends ConsumerWidget {
  const MyReviewSection({super.key, required this.spotId});

  final String spotId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = context.appTheme;
    final t = context.t;
    final userId = ref.watch(currentUserIdProvider);
    final ownSpot = ref.watch(
      spotContentProvider(spotId)
          .select((s) => userId != null && s.value?.authorId == userId),
    );
    if (ownSpot) {
      return Text(t.spot.reviews.ownSpot, style: theme.textStyles.b2);
    }
    return switch (ref.watch(myReviewProvider(spotId))) {
      AsyncData(value: final review?) => MyReviewTile(
        spotId: spotId,
        review: review,
      ),
      AsyncError(:final error) => Text(
        asFailure(error).message(t),
        style: theme.textStyles.b2,
      ),
      _ => const SizedBox.shrink(),
    };
  }
}
