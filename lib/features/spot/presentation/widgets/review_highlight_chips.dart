import 'package:flutter/material.dart';
import 'package:spotshare/core/theme/app_theme.dart';
import 'package:spotshare/features/spot/domain/entities/review_highlight.dart';
import 'package:spotshare/features/spot/presentation/review_highlight_ui.dart';
import 'package:spotshare/i18n/strings.g.dart';

class ReviewHighlightChips extends StatelessWidget {
  const ReviewHighlightChips({super.key, required this.highlights});

  final List<ReviewHighlight> highlights;

  @override
  Widget build(BuildContext context) {
    final theme = context.appTheme;
    return Wrap(
      spacing: theme.spacing.spacing2xs,
      runSpacing: theme.spacing.spacing2xs,
      children: [
        for (final highlight in highlights)
          DecoratedBox(
            decoration: BoxDecoration(
              color: theme.colors.surfaceMuted,
              borderRadius: BorderRadius.circular(theme.radius.full),
            ),
            child: Padding(
              padding: EdgeInsets.symmetric(
                horizontal: theme.spacing.spacingS,
                vertical: theme.spacing.spacing2xs,
              ),
              child: Text(
                highlight.label(context.t),
                style: theme.textStyles.b3,
              ),
            ),
          ),
      ],
    );
  }
}
