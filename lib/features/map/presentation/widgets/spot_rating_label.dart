import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:spotshare/core/theme/app_theme.dart';
import 'package:spotshare/features/spot/domain/entities/spot.dart';
import 'package:spotshare/i18n/strings.g.dart';

// Note moyenne compacte (« ★ 4,6 ») ; rien tant que le spot n'a pas de note.
class SpotRatingLabel extends StatelessWidget {
  const SpotRatingLabel({super.key, required this.spot});

  final Spot spot;

  @override
  Widget build(BuildContext context) {
    if (spot.ratingCount == 0) return const SizedBox.shrink();
    final theme = context.appTheme;
    final average = NumberFormat.decimalPatternDigits(
      locale: context.t.$meta.locale.languageCode,
      decimalDigits: 1,
    ).format(spot.averageRating);
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(
          Icons.star_rounded,
          size: theme.spacing.spacingL,
          color: theme.colors.accent,
        ),
        SizedBox(width: theme.spacing.spacing3xs),
        Text(average, style: theme.textStyles.l1),
      ],
    );
  }
}
