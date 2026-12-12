import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:spotshare/core/error/failure.dart';
import 'package:spotshare/core/error/failure_message.dart';
import 'package:spotshare/core/theme/app_theme.dart';
import 'package:spotshare/core/widgets/app_button.dart';
import 'package:spotshare/features/spot/presentation/providers/spot_providers.dart';
import 'package:spotshare/features/spot/presentation/widgets/review_list_empty.dart';
import 'package:spotshare/features/spot/presentation/widgets/review_tile.dart';
import 'package:spotshare/i18n/strings.g.dart';

class ReviewList extends ConsumerWidget {
  const ReviewList({super.key, required this.spotId});

  final String spotId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = context.appTheme;
    final t = context.t;
    final page = ref.watch(reviewPageProvider(spotId));
    return page.when(
      skipLoadingOnReload: true,
      loading: () => const SliverToBoxAdapter(
        child: Center(child: CircularProgressIndicator()),
      ),
      error: (error, _) => SliverToBoxAdapter(
        child: Text(asFailure(error).message(t), style: theme.textStyles.b2),
      ),
      data: (data) {
        final ids = data.ids;
        if (ids.isEmpty) {
          return SliverToBoxAdapter(child: ReviewListEmpty(spotId: spotId));
        }
        return SliverList.separated(
          itemCount: ids.length + (data.hasMore ? 1 : 0),
          separatorBuilder: (_, _) => SizedBox(height: theme.spacing.spacingS),
          findItemIndexCallback: (key) {
            final i = ids.indexOf((key as ValueKey<String>).value);
            return i < 0 ? null : i;
          },
          itemBuilder: (context, i) {
            if (i == ids.length) {
              return Align(
                alignment: Alignment.centerLeft,
                child: AppButton(
                  label: t.spot.reviews.showMore,
                  variant: AppButtonVariant.text,
                  size: AppButtonSize.small,
                  onPressed: ref
                      .read(reviewsLimitProvider(spotId).notifier)
                      .showMore,
                ),
              );
            }
            final id = ids[i];
            return ReviewTile(key: ValueKey(id), spotId: spotId, reviewId: id);
          },
        );
      },
    );
  }
}
