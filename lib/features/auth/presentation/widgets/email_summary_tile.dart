import 'package:flutter/material.dart';
import 'package:spotshare/core/theme/app_theme.dart';
import 'package:spotshare/core/widgets/app_button.dart';
import 'package:spotshare/i18n/strings.g.dart';

// Rappel de l'e-mail saisi à l'étape précédente, avec un lien pour y revenir.
class EmailSummaryTile extends StatelessWidget {
  const EmailSummaryTile({
    required this.email,
    required this.onEdit,
    super.key,
  });

  final String email;
  final VoidCallback onEdit;

  static const _height = 56.0;

  @override
  Widget build(BuildContext context) {
    final theme = context.appTheme;
    final colors = theme.colors;
    return Container(
      height: _height,
      padding: EdgeInsetsDirectional.only(
        start: theme.spacing.spacingM,
        end: theme.spacing.spacing2xs,
      ),
      decoration: BoxDecoration(
        color: colors.surfaceMuted,
        borderRadius: BorderRadius.circular(theme.radius.rM),
      ),
      child: Row(
        spacing: theme.spacing.spacingS,
        children: [
          Icon(
            Icons.mail_outline,
            size: theme.spacing.spacingL,
            color: colors.foregroundMuted,
          ),
          Expanded(
            child: Text(
              email,
              style: theme.textStyles.b2.copyWith(fontWeight: FontWeight.w500),
              overflow: TextOverflow.ellipsis,
            ),
          ),
          AppButton(
            label: context.t.auth.passwordStep.edit,
            variant: AppButtonVariant.text,
            size: AppButtonSize.small,
            onPressed: onEdit,
          ),
        ],
      ),
    );
  }
}
