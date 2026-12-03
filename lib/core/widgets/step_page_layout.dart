import 'package:flutter/material.dart';
import 'package:spotshare/core/theme/app_theme.dart';
import 'package:spotshare/core/widgets/status_bar_style.dart';
import 'package:spotshare/core/widgets/step_page_header.dart';

// Écran d'auth ou d'onboarding : en-tête, titre, contenu défilant et action principale en bas.
class StepPageLayout extends StatelessWidget {
  const StepPageLayout({
    required this.title,
    required this.children,
    this.subtitle,
    this.onBack,
    this.headerTitle,
    this.headerAction,
    this.belowHeader,
    this.illustration,
    this.bottom,
    this.centered = false,
    super.key,
  });

  final String title;
  final String? subtitle;
  final List<Widget> children;
  final VoidCallback? onBack;
  final String? headerTitle;
  final Widget? headerAction;
  final Widget? belowHeader;
  // Au-dessus du titre, dans la zone qui défile.
  final Widget? illustration;
  final Widget? bottom;
  final bool centered;

  @override
  Widget build(BuildContext context) {
    final theme = context.appTheme;
    final spacing = theme.spacing;
    final textAlign = centered ? TextAlign.center : TextAlign.start;
    final subtitle = this.subtitle;
    final belowHeader = this.belowHeader;
    final illustration = this.illustration;
    final bottom = this.bottom;
    return StatusBarStyle.forBackground(
      theme.colors.background,
      child: Scaffold(
        body: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              StepPageHeader(
                onBack: onBack,
                title: headerTitle,
                action: headerAction,
              ),
              ?belowHeader,
              Expanded(
                child: SingleChildScrollView(
                  padding: EdgeInsets.fromLTRB(
                    spacing.spacingL,
                    spacing.spacingXl,
                    spacing.spacingL,
                    spacing.spacingL,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    spacing: spacing.spacingL,
                    children: [
                      ?illustration,
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        spacing: spacing.spacingXs,
                        children: [
                          Text(
                            title,
                            style: theme.textStyles.h1,
                            textAlign: textAlign,
                          ),
                          if (subtitle != null)
                            Text(
                              subtitle,
                              style: theme.textStyles.b1.copyWith(
                                color: theme.colors.foregroundMuted,
                              ),
                              textAlign: textAlign,
                            ),
                        ],
                      ),
                      ...children,
                    ],
                  ),
                ),
              ),
              if (bottom != null)
                Padding(
                  padding: EdgeInsets.fromLTRB(
                    spacing.spacingL,
                    spacing.spacingXs,
                    spacing.spacingL,
                    spacing.spacingL,
                  ),
                  child: bottom,
                ),
            ],
          ),
        ),
      ),
    );
  }
}
