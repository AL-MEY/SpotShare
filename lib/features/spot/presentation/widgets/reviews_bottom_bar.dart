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

class ReviewsBottomBar extends ConsumerWidget {
  const ReviewsBottomBar({super.key, required this.spotId});

  final String spotId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = context.appTheme;
    final t = context.t.spot.reviews;
    final userId = ref.watch(currentUserIdProvider);
    final spotAuthorId = ref.watch(
      spotContentProvider(spotId).select((s) => s.value?.authorId),
    );
    final hasNoReview = ref.watch(
      myReviewProvider(spotId).select((r) => r.hasValue && r.value == null),
    );
    final canReview =
        userId != null &&
        spotAuthorId != null &&
        spotAuthorId != userId &&
        hasNoReview;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: theme.colors.surface,
        border: Border(top: BorderSide(color: theme.colors.border)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: EdgeInsets.fromLTRB(
            theme.spacing.spacingL,
            theme.spacing.spacingS,
            theme.spacing.spacingL,
            theme.spacing.spacingM,
          ),
          child: canReview
              ? AppButton(
                  label: t.write,
                  icon: Icons.star_rounded,
                  onPressed: () => openReviewComposer(context, ref, spotId),
                )
              : AppButton(
                  label: t.backToSpot,
                  onPressed: () => context.canPop()
                      ? context.pop()
                      : context.go(AppRoutes.spotDetail(spotId)),
                ),
        ),
      ),
    );
  }
}
