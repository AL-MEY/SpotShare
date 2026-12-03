import 'package:flutter/material.dart';
import 'package:spotshare/core/theme/app_theme.dart';
import 'package:spotshare/core/widgets/app_icon_button.dart';
import 'package:spotshare/i18n/strings.g.dart';

// Bouton retour à gauche, titre centré, action à droite ; chaque partie est facultative.
class StepPageHeader extends StatelessWidget {
  const StepPageHeader({this.onBack, this.title, this.action, super.key});

  final VoidCallback? onBack;
  final String? title;
  final Widget? action;

  static const _sideWidth = 44.0;

  @override
  Widget build(BuildContext context) {
    final theme = context.appTheme;
    final onBack = this.onBack;
    final title = this.title;
    return Padding(
      padding: EdgeInsets.fromLTRB(
        theme.spacing.spacingM,
        theme.spacing.spacingXs,
        theme.spacing.spacingM,
        0,
      ),
      child: SizedBox(
        height: _sideWidth,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            SizedBox(
              width: _sideWidth,
              child: onBack == null
                  ? null
                  : AppIconButton(
                      icon: Icons.arrow_back_ios_new,
                      tooltip: context.t.auth.back,
                      onPressed: onBack,
                    ),
            ),
            if (title != null) Text(title, style: theme.textStyles.l1),
            ConstrainedBox(
              constraints: const BoxConstraints(minWidth: _sideWidth),
              child: action,
            ),
          ],
        ),
      ),
    );
  }
}
