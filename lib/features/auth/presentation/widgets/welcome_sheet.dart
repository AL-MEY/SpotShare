import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:spotshare/core/router/app_router.dart';
import 'package:spotshare/core/theme/app_theme.dart';
import 'package:spotshare/core/widgets/app_button.dart';
import 'package:spotshare/i18n/strings.g.dart';

class WelcomeSheet extends StatelessWidget {
  const WelcomeSheet({super.key});

  @override
  Widget build(BuildContext context) {
    final t = context.t.welcome;
    final theme = context.appTheme;
    final spacing = theme.spacing;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: theme.colors.background,
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(theme.radius.rL),
        ),
        boxShadow: theme.shadows.float,
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: EdgeInsets.fromLTRB(
            spacing.spacingXl,
            spacing.spacingXl,
            spacing.spacingXl,
            spacing.spacingL,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            spacing: spacing.spacingXs,
            children: [
              Text(t.title, style: theme.textStyles.h1),
              Text(
                t.tagline,
                style: theme.textStyles.b1.copyWith(
                  color: theme.colors.foregroundMuted,
                ),
              ),
              SizedBox(height: spacing.spacingS),
              AppButton(
                label: t.start,
                onPressed: () => context.push(AppRoutes.auth),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
