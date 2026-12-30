import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:spotshare/core/feedback/app_haptics.dart';
import 'package:spotshare/core/router/app_router.dart';
import 'package:spotshare/core/theme/app_theme.dart';

// Rend [child] (photo, nom de l'auteur) touchable : ouvre le profil de [authorId].
class AuthorProfileLink extends StatelessWidget {
  const AuthorProfileLink({
    super.key,
    required this.authorId,
    required this.child,
  });

  final String authorId;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(context.appTheme.radius.rS),
      onTap: AppHaptics.withTap(
        () => context.push(AppRoutes.userProfile(authorId)),
      ),
      child: child,
    );
  }
}
