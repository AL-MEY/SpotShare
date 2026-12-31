import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:spotshare/core/theme/app_theme.dart';
import 'package:spotshare/core/widgets/app_icon_button.dart';
import 'package:spotshare/core/widgets/bottom_navigation_slot.dart';
import 'package:spotshare/core/widgets/status_bar_style.dart';
import 'package:spotshare/features/profile/presentation/widgets/profile_content.dart';
import 'package:spotshare/features/profile/presentation/widgets/profile_share_button.dart';
import 'package:spotshare/i18n/strings.g.dart';

// Profil d'un utilisateur. Avec [navigationBar] : mon onglet Profil (la barre vient du routeur,
// comme pour le feed). Sans : un profil ouvert depuis une fiche, avec un bouton fermer.
class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key, required this.userId, this.navigationBar});

  final String userId;
  final Widget? navigationBar;

  @override
  Widget build(BuildContext context) {
    final theme = context.appTheme;
    final spacing = theme.spacing;
    final navigationBar = this.navigationBar;
    final bottomInset = navigationBar == null
        ? spacing.spacingL
        : BottomNavigationSlot.insetOf(context);
    return StatusBarStyle.forBackground(
      theme.colors.background,
      child: Scaffold(
        body: Stack(
          fit: StackFit.expand,
          children: [
            ProfileContent(userId: userId, bottomInset: bottomInset),
            Align(
              alignment: Alignment.topRight,
              child: SafeArea(
                child: Padding(
                  padding: EdgeInsets.all(spacing.spacingS),
                  child: ProfileShareButton(userId: userId),
                ),
              ),
            ),
            if (navigationBar == null)
              Align(
                alignment: Alignment.topLeft,
                child: SafeArea(
                  child: Padding(
                    padding: EdgeInsets.all(spacing.spacingS),
                    child: AppIconButton(
                      icon: Icons.close_rounded,
                      tooltip: context.t.profile.close,
                      onPressed: context.pop,
                    ),
                  ),
                ),
              )
            else
              BottomNavigationSlot(child: navigationBar),
          ],
        ),
      ),
    );
  }
}
