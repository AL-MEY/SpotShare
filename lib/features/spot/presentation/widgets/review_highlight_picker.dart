import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:spotshare/core/theme/app_theme.dart';
import 'package:spotshare/features/spot/domain/entities/review_highlight.dart';
import 'package:spotshare/features/spot/domain/entities/spot.dart';
import 'package:spotshare/features/spot/presentation/providers/spot_providers.dart';
import 'package:spotshare/features/spot/presentation/review_highlight_ui.dart';
import 'package:spotshare/features/spot/presentation/widgets/spot_choice_chip.dart';
import 'package:spotshare/i18n/strings.g.dart';

class ReviewHighlightPicker extends ConsumerWidget {
  const ReviewHighlightPicker({super.key, required this.spot});

  final Spot spot;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = context.appTheme;
    final t = context.t;
    final draft = ref.watch(reviewDraftProvider(spot.id));
    final notifier = ref.read(reviewDraftProvider(spot.id).notifier);
    final options = {
      ...ReviewHighlight.suggestionsFor(spot.category),
      ...draft.highlights,
    };
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: theme.spacing.spacingXs,
      children: [
        Text(t.spot.composer.highlights, style: theme.textStyles.l1),
        Wrap(
          spacing: theme.spacing.spacingXs,
          runSpacing: theme.spacing.spacingXs,
          children: [
            for (final highlight in options)
              SpotChoiceChip(
                label: highlight.label(t),
                selected: draft.highlights.contains(highlight),
                onTap:
                    draft.highlights.contains(highlight) ||
                        draft.canAddHighlight
                    ? () => notifier.toggleHighlight(highlight)
                    : null,
              ),
          ],
        ),
      ],
    );
  }
}
