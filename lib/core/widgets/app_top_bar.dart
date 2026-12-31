import 'package:flutter/material.dart';
import 'package:spotshare/core/theme/app_theme.dart';
import 'package:spotshare/core/widgets/app_icon_button.dart';

// AppBar de l'app : titre centré et retour en AppIconButton, au lieu de la flèche de Material.
class AppTopBar extends StatelessWidget implements PreferredSizeWidget {
  const AppTopBar({required this.title, this.actions, super.key});

  final String title;
  final List<Widget>? actions;

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  @override
  Widget build(BuildContext context) {
    final inset = context.appTheme.spacing.spacingM;
    final canGoBack = ModalRoute.canPopOf(context) ?? false;
    return AppBar(
      title: Text(title),
      actions: actions,
      automaticallyImplyLeading: false,
      leadingWidth: inset + AppIconButton.defaultSize,
      leading: canGoBack
          ? Padding(
              padding: EdgeInsets.only(left: inset),
              child: Center(
                child: AppIconButton(
                  icon: Icons.arrow_back_ios_new_rounded,
                  tooltip: MaterialLocalizations.of(context).backButtonTooltip,
                  onPressed: () => Navigator.maybePop(context),
                ),
              ),
            )
          : null,
    );
  }
}
