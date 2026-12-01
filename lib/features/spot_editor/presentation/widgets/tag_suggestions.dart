import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:spotshare/core/theme/app_theme.dart';
import 'package:spotshare/features/spot/domain/entities/spot.dart';
import 'package:spotshare/features/spot_editor/presentation/providers/spot_editor_providers.dart';
import 'package:spotshare/features/spot_editor/presentation/tag_suggestions_for.dart';
import 'package:spotshare/i18n/strings.g.dart';

class TagSuggestions extends ConsumerWidget {
  const TagSuggestions({required this.spotId, super.key});

  final String? spotId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.t;
    final theme = context.appTheme;
    final category = ref.watch(
      spotDraftProvider(spotId).select((draft) => draft.category),
    );
    final tags = ref.watch(
      spotDraftProvider(spotId).select((draft) => draft.tags),
    );
    final suggestions = [
      for (final tag in tagSuggestionsFor(t, category))
        if (!tags.contains(tag)) tag,
    ];
    if (suggestions.isEmpty || tags.length >= Spot.maxTags) {
      return const SizedBox.shrink();
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: theme.spacing.spacingS,
      children: [
        Padding(
          padding: EdgeInsets.only(top: theme.spacing.spacingXs),
          child: Text(
            t.spotEditor.tags.suggestions,
            style: theme.textStyles.l1,
          ),
        ),
        Wrap(
          spacing: theme.spacing.spacingXs,
          runSpacing: theme.spacing.spacingXs,
          children: [
            for (final tag in suggestions)
              ActionChip(
                avatar: Icon(Icons.add, size: theme.spacing.spacingM),
                label: Text('#$tag'),
                labelStyle: theme.textStyles.b2.copyWith(
                  fontWeight: FontWeight.w500,
                ),
                backgroundColor: theme.colors.surface,
                side: BorderSide(
                  color: theme.colors.border,
                  width: theme.stroke.strokeS,
                ),
                shape: const StadiumBorder(),
                onPressed: () =>
                    ref.read(spotDraftProvider(spotId).notifier).addTag(tag),
              ),
          ],
        ),
      ],
    );
  }
}
