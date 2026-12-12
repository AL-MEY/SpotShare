import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:spotshare/core/theme/app_theme.dart';
import 'package:spotshare/features/spot/domain/entities/spot_category.dart';
import 'package:spotshare/features/spot_editor/domain/entities/spot_draft_rules.dart';
import 'package:spotshare/features/spot_editor/presentation/providers/spot_editor_providers.dart';
import 'package:spotshare/features/spot_editor/presentation/spot_draft_issue_text.dart';
import 'package:spotshare/features/spot_editor/presentation/widgets/category_tile.dart';
import 'package:spotshare/features/spot_editor/presentation/widgets/editor_issue_text.dart';
import 'package:spotshare/i18n/strings.g.dart';

class SpotCategorySelector extends ConsumerWidget {
  const SpotCategorySelector({required this.spotId, super.key});

  static const columns = 3;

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
    final issue = showIssue ? SpotDraftRules.category(selected) : null;
    return Semantics(
      container: true,
      label: t.spotEditor.sections.category,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: theme.spacing.spacingXs,
        children: [
          ExcludeSemantics(
            child: Text(
              t.spotEditor.sections.category,
              style: theme.textStyles.l1,
            ),
          ),
          GridView(
            shrinkWrap: true,
            padding: EdgeInsets.zero,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: columns,
              mainAxisExtent: CategoryTile.height,
              mainAxisSpacing: theme.spacing.spacingXs,
              crossAxisSpacing: theme.spacing.spacingXs,
            ),
            children: [
              for (final category in SpotCategory.values)
                CategoryTile(
                  category: category,
                  selected: category == selected,
                  onTap: () => ref
                      .read(spotDraftProvider(spotId).notifier)
                      .setCategory(category),
                ),
            ],
          ),
          if (issue != null) EditorIssueText(issue.message(t)),
        ],
      ),
    );
  }
}
