import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:spotshare/core/network/connectivity_provider.dart';
import 'package:spotshare/core/theme/app_theme.dart';
import 'package:spotshare/features/auth/presentation/providers/auth_providers.dart';
import 'package:spotshare/features/spot/domain/entities/review_query.dart';
import 'package:spotshare/features/spot/presentation/providers/spot_providers.dart';
import 'package:spotshare/i18n/strings.g.dart';

class ReviewListEmpty extends ConsumerWidget {
  const ReviewListEmpty({super.key, required this.spotId});

  final String spotId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.t.spot.reviews;
    final userId = ref.watch(currentUserIdProvider);
    final filtered = ref.watch(
      reviewQueryProvider(spotId).select((q) => q.filter != ReviewFilter.all),
    );
    final hasMine = ref.watch(
      myReviewProvider(spotId).select((r) => r.value != null),
    );
    final ownSpot = ref.watch(
      spotContentProvider(spotId)
          .select((s) => userId != null && s.value?.authorId == userId),
    );
    // Le spot a des avis mais aucun n'est sur l'appareil : « aucun avis » serait faux.
    final notLoaded =
        !ref.watch(isOnlineNowProvider) &&
        ref.watch(
          spotProvider(spotId).select((s) => (s.value?.ratingCount ?? 0) > 0),
        );
    final text = switch (filtered) {
      true => t.noMatch,
      false when hasMine => null,
      false when notLoaded => t.offline.notLoaded,
      false when ownSpot => t.noneForAuthor,
      false => t.none,
    };
    if (text == null) return const SizedBox.shrink();
    return Text(text, style: context.appTheme.textStyles.b1);
  }
}
