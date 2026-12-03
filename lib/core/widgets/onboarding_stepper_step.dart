import 'package:flutter/material.dart';
import 'package:spotshare/core/theme/app_theme.dart';

enum OnboardingStepState { done, current, upcoming }

class OnboardingStepperStep extends StatelessWidget {
  const OnboardingStepperStep({
    required this.number,
    required this.label,
    required this.state,
    super.key,
  });

  final int number;
  final String label;
  final OnboardingStepState state;

  static const _dotSize = 28.0;
  static const _width = 64.0;

  @override
  Widget build(BuildContext context) {
    final theme = context.appTheme;
    final colors = theme.colors;
    final upcoming = state == OnboardingStepState.upcoming;
    final current = state == OnboardingStepState.current;
    return Semantics(
      selected: current,
      child: SizedBox(
        width: _width,
        child: Column(
          spacing: theme.spacing.spacingXs,
          children: [
            Container(
              width: _dotSize,
              height: _dotSize,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: upcoming ? null : colors.action,
                border: upcoming
                    ? Border.all(
                        color: colors.border,
                        width: theme.stroke.strokeM,
                      )
                    : null,
                boxShadow: current
                    ? [
                        BoxShadow(
                          color: colors.border,
                          spreadRadius: theme.spacing.spacing2xs,
                        ),
                      ]
                    : null,
              ),
              child: state == OnboardingStepState.done
                  ? Icon(
                      Icons.check,
                      size: theme.spacing.spacingM,
                      color: colors.onAction,
                    )
                  : Text(
                      '$number',
                      style: theme.textStyles.b3.copyWith(
                        fontWeight: FontWeight.w600,
                        color: upcoming
                            ? colors.foregroundMuted
                            : colors.onAction,
                      ),
                    ),
            ),
            Text(
              label,
              style: theme.textStyles.b3.copyWith(
                fontWeight: current ? FontWeight.w600 : FontWeight.w500,
                color: upcoming ? colors.foregroundMuted : colors.foreground,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
