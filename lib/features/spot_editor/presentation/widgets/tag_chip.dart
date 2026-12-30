import 'package:flutter/material.dart';
import 'package:spotshare/core/feedback/app_haptics.dart';
import 'package:spotshare/core/theme/app_theme.dart';
import 'package:spotshare/i18n/strings.g.dart';

class TagChip extends StatelessWidget {
  const TagChip({required this.tag, required this.onRemove, super.key});

  final String tag;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final theme = context.appTheme;
    return InputChip(
      label: Text('#$tag'),
      labelStyle: theme.textStyles.l1.copyWith(color: theme.colors.onAction),
      backgroundColor: theme.colors.action,
      deleteIconColor: theme.colors.onAction,
      deleteIcon: Icon(Icons.close, size: theme.spacing.spacingM),
      side: BorderSide.none,
      shape: const StadiumBorder(),
      deleteButtonTooltipMessage: context.t.spotEditor.tags.remove(tag: tag),
      onDeleted: AppHaptics.withTap(onRemove),
    );
  }
}
