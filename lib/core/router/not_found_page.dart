import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:spotshare/core/router/app_router.dart';
import 'package:spotshare/core/theme/app_theme.dart';
import 'package:spotshare/core/widgets/app_button.dart';
import 'package:spotshare/core/widgets/status_bar_style.dart';
import 'package:spotshare/i18n/strings.g.dart';

class NotFoundPage extends StatelessWidget {
  const NotFoundPage({super.key});

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    return StatusBarStyle.forBackground(
      context.appTheme.colors.background,
      child: Scaffold(
        body: SafeArea(
          child: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              spacing: context.appTheme.spacing.spacingS,
              children: [
                Text(t.errors.notFound.message),
                AppButton(
                  label: t.errors.backHome,
                  variant: AppButtonVariant.text,
                  onPressed: () => context.go(AppRoutes.home),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
