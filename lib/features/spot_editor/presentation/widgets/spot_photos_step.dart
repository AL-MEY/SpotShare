import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:spotshare/core/theme/app_theme.dart';
import 'package:spotshare/features/spot_editor/domain/entities/spot_draft_rules.dart';
import 'package:spotshare/features/spot_editor/presentation/providers/spot_editor_providers.dart';
import 'package:spotshare/features/spot_editor/presentation/spot_draft_issue_text.dart';
import 'package:spotshare/features/spot_editor/presentation/widgets/draft_media_grid.dart';
import 'package:spotshare/features/spot_editor/presentation/widgets/editor_issue_text.dart';
import 'package:spotshare/features/spot_editor/presentation/widgets/editor_step_title.dart';
import 'package:spotshare/features/spot_editor/presentation/widgets/photo_reorder_hint.dart';
import 'package:spotshare/features/spot_editor/presentation/widgets/photo_source_buttons.dart';
import 'package:spotshare/i18n/strings.g.dart';

class SpotPhotosStep extends ConsumerWidget {
  const SpotPhotosStep({required this.spotId, super.key});

  final String? spotId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.t;
    final theme = context.appTheme;
    final media = ref.watch(
      spotDraftProvider(spotId).select((draft) => draft.media),
    );
    final showIssue = ref.watch(draftIssuesVisibleProvider(spotId));
    final issue = showIssue ? SpotDraftRules.media(media) : null;
    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(
        theme.spacing.spacingL,
        0,
        theme.spacing.spacingL,
        theme.spacing.spacingM,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: theme.spacing.spacingM,
        children: [
          EditorStepTitle(
            title: t.spotEditor.photos.title,
            subtitle: t.spotEditor.photos.subtitle,
          ),
          DraftMediaGrid(spotId: spotId),
          if (issue != null) EditorIssueText(issue.message(t)),
          PhotoReorderHint(count: media.length),
          PhotoSourceButtons(spotId: spotId),
        ],
      ),
    );
  }
}
