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

class ReviewList extends ConsumerStatefulWidget {
  const ReviewList({super.key, required this.spotId});

  final String spotId;

  @override
  ConsumerState<ReviewList> createState() => _ReviewListState();
}

class _ReviewListState extends ConsumerState<ReviewList> {
  // null tant que la première page n'est pas arrivée.
  Set<String>? _seen;
  final _appearing = <String>{};
  int _limit = 0;

  // Seuls les ids absents de l'émission précédente, à limite égale, s'animent.
  void _track(List<String> ids, int limit) {
    final seen = _seen;
    if (seen == null || limit != _limit) {
      _appearing.clear();
      _seen = ids.toSet();
      _limit = limit;
      return;
    }
    for (final id in ids) {
      if (seen.add(id)) _appearing.add(id);
    }
  }

  @override
  Widget build(BuildContext context) {
    final spotId = widget.spotId;
    final theme = context.appTheme;
    final t = context.t;
    final page = ref.watch(reviewPageProvider(spotId));
    final limit = ref.watch(reviewsLimitProvider(spotId));
    final isReloading = ref.watch(
      reviewsProvider(spotId).select((r) => r.isLoading),
    );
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
        child: Text(
          (error is Failure ? error : const UnknownFailure()).message(t),
          style: theme.textStyles.b2,
        ),
      ),
      data: (data) {
        final ids = data.ids;
        // Pendant un rechargement, la liste affichée est l'ancienne : rien à suivre.
        if (!isReloading) _track(ids, limit);
        if (ids.isEmpty && hasNoReview) {
          return SliverToBoxAdapter(child: _NoReviews(spotId: spotId));
        }
        return SliverList.builder(
          itemCount: ids.length + (data.hasMore ? 1 : 0),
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
            // Même type de widget à chaque build : la tuile garde son fil déplié.
            return _Appearing(
              key: ValueKey(id),
              animate: _appearing.contains(id),
              onEnd: () => _appearing.remove(id),
              child: ReviewTile(spotId: spotId, reviewId: id),
            );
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
      ownSpot ? t.noneYet : t.none,
      style: context.appTheme.textStyles.b1,
    );
  }
}

class _Appearing extends StatelessWidget {
  const _Appearing({
    super.key,
    required this.animate,
    required this.onEnd,
    required this.child,
  });

  final bool animate;
  final VoidCallback onEnd;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      onEnd: onEnd,
      // Seul le premier begin compte : passer animate à false ne relance rien.
      tween: Tween(begin: animate ? 0 : 1, end: 1),
      duration: const Duration(milliseconds: 250),
      builder: (_, value, child) => Align(
        alignment: Alignment.topCenter,
        heightFactor: value,
        child: Opacity(opacity: value, child: child),
      ),
      child: child,
    );
  }
}
