import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:spotshare/core/theme/app_theme.dart';
import 'package:spotshare/core/widgets/app_icon_button.dart';
import 'package:spotshare/core/widgets/app_navigation_bar.dart';
import 'package:spotshare/features/profile/presentation/widgets/profile_content.dart';
import 'package:spotshare/features/profile/presentation/widgets/profile_share_button.dart';
import 'package:spotshare/i18n/strings.g.dart';

// Profil d'un utilisateur. Avec [navigationBar] : mon onglet Profil (la barre vient du routeur,
// comme pour le feed). Sans : un profil ouvert depuis une fiche, avec un bouton retour.
class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key, required this.userId, this.navigationBar});

  final String userId;
  final Widget? navigationBar;

  @override
  Widget build(BuildContext context) {
    final spacing = context.appTheme.spacing;
    final navigationBar = this.navigationBar;
    final bottomInset = navigationBar == null
        ? spacing.spacingL
        : AppNavigationBar.height + spacing.spacingL * 2;
    return Scaffold(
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
                    icon: Icons.arrow_back,
                    tooltip: context.t.profile.back,
                    onPressed: context.pop,
                  ),
                ),
              ),
            )
          else
            Align(
              alignment: Alignment.bottomCenter,
              child: SafeArea(
                top: false,
                child: Padding(
                  padding: EdgeInsets.fromLTRB(
                    spacing.spacingL,
                    0,
                    spacing.spacingL,
                    spacing.spacingL,
                  ),
                  child: navigationBar,
                ),
              ),
            ),
        ],
      ),
    );
  }
}
