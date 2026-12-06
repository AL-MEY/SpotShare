import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:spotshare/core/format/one_decimal.dart';
import 'package:spotshare/core/theme/app_theme.dart';
import 'package:spotshare/core/widgets/rating_stars.dart';
import 'package:spotshare/features/spot/presentation/providers/spot_providers.dart';
import 'package:spotshare/features/spot/presentation/widgets/author_header.dart';
import 'package:spotshare/features/spot/presentation/widgets/author_profile_link.dart';
import 'package:spotshare/i18n/strings.g.dart';

class SpotRatingLine extends ConsumerWidget {
  const SpotRatingLine({
    super.key,
    required this.spotId,
    required this.authorId,
  });

  final String spotId;
  final String authorId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = context.appTheme;
    final t = context.t;
    final (average, count) = ref.watch(
      spotProvider(
        spotId,
      ).select((s) => (s.value?.averageRating ?? 0, s.value?.ratingCount ?? 0)),
    );
    final authorState = ref.watch(spotAuthorProvider(authorId));
    final name = authorNameOf(authorState.value);
    final author = switch (name) {
      _ when name.isNotEmpty => t.spot.by(name: name),
      _ when isAuthorPending(authorState) => null,
      _ => t.spot.unknownAuthor,
    };
    final muted = theme.textStyles.b2.copyWith(
      color: theme.colors.foregroundMuted,
    );
    final ratings = count == 0 ? t.spot.noRating : t.spot.ratingCount(n: count);
    final gap = EdgeInsetsDirectional.only(end: theme.spacing.spacingXs);
    // Wrap plutôt que Row : l'auteur passe à la ligne au lieu d'être coupé.
    // Pas d'espacement entre les textes : le séparateur « · » porte ses espaces.
    return Wrap(
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        if (count > 0) ...[
          Padding(
            padding: gap,
            child: RatingStars(value: average, size: theme.spacing.spacingM),
          ),
          Padding(
            padding: gap,
            child: Text(
              formatOneDecimal(t, average),
              style: theme.textStyles.l1,
            ),
          ),
        ],
        Text(count > 0 ? '${t.spot.separator}$ratings' : ratings, style: muted),
        if (author != null)
          AuthorProfileLink(
            authorId: authorId,
            child: Text('${t.spot.separator}$author', style: muted),
          ),
      ],
    );
  }
}
