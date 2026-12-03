import 'package:flutter/material.dart';
import 'package:spotshare/core/theme/app_theme.dart';
import 'package:spotshare/core/widgets/status_bar_style.dart';
import 'package:spotshare/features/auth/presentation/widgets/welcome_illustration.dart';
import 'package:spotshare/features/auth/presentation/widgets/welcome_sheet.dart';
import 'package:spotshare/i18n/strings.g.dart';

class WelcomePage extends StatelessWidget {
  const WelcomePage({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = context.appTheme;
    return StatusBarStyle.forBackground(
      theme.colors.background,
      child: Scaffold(
        body: Stack(
          children: [
            const Positioned.fill(child: WelcomeIllustration()),
            SafeArea(
              child: Padding(
                padding: EdgeInsets.all(theme.spacing.spacingL),
                child: Row(
                  spacing: theme.spacing.spacingXs,
                  children: [
                    Icon(Icons.place, color: theme.colors.foreground),
                    Text(context.t.app.title, style: theme.textStyles.h3),
                  ],
                ),
              ),
            ),
            const Align(
              alignment: Alignment.bottomCenter,
              child: WelcomeSheet(),
            ),
          ],
        ),
      ),
    );
  }
}
