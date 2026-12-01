import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:spotshare/core/error/failure.dart';
import 'package:spotshare/core/error/failure_message.dart';
import 'package:spotshare/core/theme/app_theme.dart';
import 'package:spotshare/core/widgets/error_bottom_sheet.dart';
import 'package:spotshare/features/auth/presentation/providers/auth_providers.dart';
import 'package:spotshare/features/spot/presentation/providers/spot_providers.dart';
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
    // Vrai seulement quand mon avis est résolu et absent.
    final hasNoReview = ref.watch(
      myReviewProvider(spotId).select((r) => r.hasValue && r.value == null),
    );
    // Une seule écoute ici ; MyReviewCard gère la suppression de mon avis.
    ref.listen(deleteReplyControllerProvider, (_, next) {
      final error = next.error;
      if (error is Failure) showErrorBottomSheet(context, error);
    });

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
        if (ids.isEmpty && hasNoReview) {
          return SliverToBoxAdapter(child: _NoReviews(spotId: spotId));
        }
        return SliverList.builder(
          itemCount: ids.length + (data.hasMore ? 1 : 0),
          // Retrouve la tuile par id quand un avis s'insère en tête : son fil déplié est conservé.
          findChildIndexCallback: (key) {
            final id = (key as ValueKey<String>).value;
            final i = ids.indexOf(id);
            return i < 0 ? null : i;
          },
          itemBuilder: (context, i) {
            if (i == ids.length) {
              return Align(
                alignment: Alignment.centerLeft,
                child: TextButton(
                  onPressed: ref
                      .read(reviewsLimitProvider(spotId).notifier)
                      .showMore,
                  child: Text(t.spot.reviews.showMore),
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

class _NoReviews extends ConsumerWidget {
  const _NoReviews({required this.spotId});

  final String spotId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.t.spot.reviews;
    final userId = ref.watch(currentUserIdProvider);
    // L'auteur du spot ne peut pas donner le premier avis.
    final ownSpot = ref.watch(
      spotContentProvider(spotId)
          .select((s) => userId != null && s.value?.authorId == userId),
    );
    return Text(
      ownSpot ? t.noneForAuthor : t.none,
      style: context.appTheme.textStyles.b1,
    );
  }
}
