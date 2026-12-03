import 'package:flutter/material.dart';
import 'package:spotshare/core/theme/app_theme.dart';
import 'package:spotshare/core/widgets/onboarding_stepper_step.dart';
import 'package:spotshare/i18n/strings.g.dart';

// Progression de l'onboarding : Profil → Goûts → Position. [current] commence à 0.
class OnboardingStepper extends StatelessWidget {
  const OnboardingStepper({required this.current, super.key});

  final int current;

  static const _connectorTop = 13.0;

  @override
  Widget build(BuildContext context) {
    final theme = context.appTheme;
    final t = context.t.onboarding.steps;
    final labels = [t.profile, t.tastes, t.location];
    return Semantics(
      label: t.label,
      container: true,
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          theme.spacing.spacingXl,
          theme.spacing.spacingS,
          theme.spacing.spacingXl,
          0,
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (var i = 0; i < labels.length; i++) ...[
              if (i > 0)
                Expanded(
                  child: Container(
                    height: theme.stroke.strokeM,
                    margin: const EdgeInsets.only(top: _connectorTop),
                    decoration: BoxDecoration(
                      color: i <= current
                          ? theme.colors.foreground
                          : theme.colors.border,
                      borderRadius: BorderRadius.circular(theme.radius.full),
                    ),
                  ),
                ),
              OnboardingStepperStep(
                number: i + 1,
                label: labels[i],
                state: switch (i.compareTo(current)) {
                  < 0 => OnboardingStepState.done,
                  0 => OnboardingStepState.current,
                  _ => OnboardingStepState.upcoming,
                },
              ),
            ],
          ],
        ),
      ),
    );
  }
}
