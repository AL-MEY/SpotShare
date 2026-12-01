import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:spotshare/core/router/app_router.dart';
import 'package:spotshare/core/theme/app_theme.dart';
import 'package:spotshare/core/widgets/app_button.dart';
import 'package:spotshare/core/widgets/status_bar_style.dart';
import 'package:spotshare/i18n/strings.g.dart';

class WelcomePage extends StatelessWidget {
  const WelcomePage({super.key});

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    final theme = context.appTheme;
    return StatusBarStyle.forBackground(
      theme.colors.background,
      child: Scaffold(
        body: SafeArea(
          child: Padding(
            padding: EdgeInsets.all(theme.spacing.spacingL),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: theme.spacing.spacingS,
              children: [
                const Spacer(),
                Text(
                  t.app.title,
                  style: theme.textStyles.h1,
                  textAlign: TextAlign.center,
                ),
                Text(
                  t.welcome.tagline,
                  style: theme.textStyles.b1.copyWith(
                    color: theme.colors.foregroundMuted,
                  ),
                  textAlign: TextAlign.center,
                ),
                const Spacer(),
                AppButton(
                  label: t.welcome.start,
                  onPressed: () => context.push(AppRoutes.onboarding),
                ),
                AppButton(
                  label: t.welcome.alreadyHaveAccount,
                  variant: AppButtonVariant.outlined,
                  onPressed: () => context.push(AppRoutes.login),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
