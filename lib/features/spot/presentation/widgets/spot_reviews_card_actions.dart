import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:spotshare/core/router/app_router.dart';
import 'package:spotshare/core/theme/app_theme.dart';
import 'package:spotshare/core/widgets/app_button.dart';
import 'package:spotshare/features/auth/presentation/providers/auth_providers.dart';
import 'package:spotshare/features/spot/presentation/providers/spot_providers.dart';
import 'package:spotshare/features/spot/presentation/widgets/review_navigation.dart';
import 'package:spotshare/i18n/strings.g.dart';

class SpotReviewsCardActions extends ConsumerWidget {
  const SpotReviewsCardActions({
    super.key,
    required this.spotId,
    required this.spotAuthorId,
  });

  final String spotId;
  final String spotAuthorId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = context.appTheme;
    final t = context.t.spot.reviews;
    final count = ref.watch(
      spotProvider(spotId).select((s) => s.value?.ratingCount ?? 0),
    );
    final userId = ref.watch(currentUserIdProvider);
    final myReview = ref.watch(myReviewProvider(spotId));
    final canReview =
        userId != null && userId != spotAuthorId && myReview.hasValue;
    return Row(
      spacing: theme.spacing.spacingXs,
      children: [
        if (count > 0)
          Expanded(
            child: AppButton(
              variant: AppButtonVariant.outlined,
              size: AppButtonSize.medium,
              label: t.seeAll(n: count),
              onPressed: () => context.push(AppRoutes.spotReviews(spotId)),
            ),
          ),
        if (canReview)
          Expanded(
            child: AppButton(
              size: AppButtonSize.medium,
              label: myReview.value == null ? t.write : t.editMine,
              icon: myReview.value == null ? Icons.star_rounded : null,
              variant: AppButtonVariant.muted,
              onPressed: () =>
                  openReviewComposer(context, ref, spotId, openListAfter: true),
            ),
          ),
      ],
    );
  }
}
