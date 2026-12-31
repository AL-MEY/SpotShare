import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:spotshare/core/error/failure.dart';
import 'package:spotshare/core/theme/app_theme.dart';
import 'package:spotshare/core/widgets/error_bottom_sheet.dart';
import 'package:spotshare/core/widgets/status_bar_style.dart';
import 'package:spotshare/features/spot/presentation/providers/spot_providers.dart';
import 'package:spotshare/features/spot/presentation/widgets/my_review_section.dart';
import 'package:spotshare/features/spot/presentation/widgets/rating_overview.dart';
import 'package:spotshare/features/spot/presentation/widgets/review_filter_chips.dart';
import 'package:spotshare/features/spot/presentation/widgets/review_list.dart';
import 'package:spotshare/features/spot/presentation/widgets/review_sort_bar.dart';
import 'package:spotshare/features/spot/presentation/widgets/reviews_bottom_bar.dart';
import 'package:spotshare/features/spot/presentation/widgets/reviews_header.dart';
import 'package:spotshare/features/spot/presentation/widgets/spot_detail_dismissible.dart';
import 'package:spotshare/features/spot/presentation/widgets/spot_sheet.dart';

class SpotReviewsPage extends ConsumerWidget {
  const SpotReviewsPage({super.key, required this.spotId});

  final String spotId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = context.appTheme;
    final spacing = theme.spacing;
    ref.listen(deleteReplyControllerProvider, (_, next) {
      if (next case AsyncError(:final Failure error)) {
        showErrorBottomSheet(context, error);
      }
    });
    final hasReviews = ref.watch(
      spotProvider(spotId).select((s) => (s.value?.ratingCount ?? 0) > 0),
    );
    final padding = EdgeInsets.symmetric(horizontal: spacing.spacingL);
    return StatusBarStyle.forBackground(
      theme.colors.background,
      child: SpotDetailDismissible(
        // Sans rebond : il décollerait la feuille du bas de l'écran.
        returnCurve: Curves.easeOutCubic,
        child: Scaffold(
          backgroundColor: Colors.transparent,
          bottomNavigationBar: ReviewsBottomBar(spotId: spotId),
          body: SpotSheet(
            topGap: spacing.spacing3xl,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: spacing.spacingS,
              children: [
                Padding(
                  padding: padding,
                  child: ReviewsHeader(spotId: spotId),
                ),
                Expanded(
                  child: CustomScrollView(
                    slivers: [
                      SliverPadding(
                        padding: padding,
                        sliver: SliverList.list(
                          children: [
                            if (hasReviews) RatingOverview(spotId: spotId),
                            SizedBox(height: spacing.spacingM),
                            ReviewFilterChips(spotId: spotId),
                            ReviewSortBar(spotId: spotId),
                            MyReviewSection(spotId: spotId),
                            SizedBox(height: spacing.spacingS),
                          ],
                        ),
                      ),
                      SliverPadding(
                        padding: padding.copyWith(bottom: spacing.spacingL),
                        sliver: ReviewList(spotId: spotId),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
