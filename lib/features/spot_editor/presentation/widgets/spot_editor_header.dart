import 'package:flutter/material.dart';
import 'package:spotshare/core/theme/app_theme.dart';
import 'package:spotshare/core/widgets/app_icon_button.dart';
import 'package:spotshare/i18n/strings.g.dart';

class SpotEditorHeader extends StatelessWidget {
  const SpotEditorHeader({
    required this.title,
    required this.onClose,
    super.key,
  });

  final String title;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    final theme = context.appTheme;
    return Padding(
      padding: EdgeInsets.fromLTRB(
        theme.spacing.spacingM,
        theme.spacing.spacingXs,
        theme.spacing.spacingM,
        0,
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          Align(
            alignment: Alignment.centerLeft,
            child: AppIconButton(
              icon: Icons.close,
              tooltip: context.t.spotEditor.close,
              onPressed: onClose,
            ),
          ),
          Semantics(
            header: true,
            child: Text(title, style: theme.textStyles.h3),
          ),
        ],
      ),
    );
  }
}
