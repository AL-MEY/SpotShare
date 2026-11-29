import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:spotshare/core/theme/app_theme.dart';
import 'package:spotshare/core/widgets/spot_category_ui.dart';
import 'package:spotshare/features/spot/domain/entities/spot_category.dart';
import 'package:spotshare/features/spot_editor/domain/entities/spot_draft_rules.dart';
import 'package:spotshare/features/spot_editor/presentation/providers/spot_editor_providers.dart';
import 'package:spotshare/features/spot_editor/presentation/spot_draft_issue_text.dart';
import 'package:spotshare/features/spot_editor/presentation/widgets/editor_section.dart';
import 'package:spotshare/i18n/strings.g.dart';

class SpotCategorySelector extends ConsumerWidget {
  const SpotCategorySelector({required this.spotId, super.key});

  final String? spotId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.t;
    final theme = context.appTheme;
    // select : ce widget ne se reconstruit que si la catégorie change, pas à chaque photo ou tag.
    final selected = ref.watch(
      spotDraftProvider(spotId).select((draft) => draft.category),
    );
    final showIssue = ref.watch(draftIssuesVisibleProvider(spotId));
    return EditorSection(
      title: t.spotEditor.sections.category,
      error: showIssue ? SpotDraftRules.category(selected)?.message(t) : null,
      child: Wrap(
        spacing: theme.spacing.spacingXs,
        children: [
          for (final category in SpotCategory.values)
            ChoiceChip(
              avatar: Icon(category.icon, size: theme.spacing.spacingM),
              label: Text(category.label(t)),
              selected: category == selected,
              onSelected: (_) => ref
                  .read(spotDraftProvider(spotId).notifier)
                  .setCategory(category),
            ),
        ],
      ),
    );
  }
}
