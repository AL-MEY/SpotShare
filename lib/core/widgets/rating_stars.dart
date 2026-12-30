import 'package:flutter/material.dart';
import 'package:spotshare/core/theme/app_theme.dart';

// Note en étoiles, en lecture seule ; pour noter : ReviewRatingPicker (feature spot).
class RatingStars extends StatelessWidget {
  const RatingStars({required this.value, this.size, super.key});

  static const _starCount = 5;

  final double value;
  final double? size;

  @override
  Widget build(BuildContext context) {
    final theme = context.appTheme;
    final iconSize = size ?? theme.spacing.spacingL;
    final color = theme.colors.accent;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var n = 1; n <= _starCount; n++)
          Icon(_iconFor(n), size: iconSize, color: color),
      ],
    );
  }

  // Arrondi à la demi-étoile la plus proche.
  IconData _iconFor(int n) {
    final rounded = (value * 2).round() / 2;
    if (rounded >= n) return Icons.star;
    if (rounded >= n - 0.5) return Icons.star_half;
    return Icons.star_border;
  }
}
