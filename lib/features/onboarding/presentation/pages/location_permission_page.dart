import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:spotshare/core/error/failure.dart';
import 'package:spotshare/core/router/app_router.dart';
import 'package:spotshare/core/theme/app_theme.dart';
import 'package:spotshare/core/widgets/app_button.dart';
import 'package:spotshare/core/widgets/onboarding_stepper.dart';
import 'package:spotshare/core/widgets/step_page_layout.dart';
import 'package:spotshare/features/map/presentation/providers/map_providers.dart';
import 'package:spotshare/features/onboarding/presentation/widgets/location_illustration.dart';
import 'package:spotshare/i18n/strings.g.dart';

// Étape 3 de l'onboarding : déclenche la demande d'autorisation du système, puis ouvre la carte.
class LocationPermissionPage extends ConsumerWidget {
  const LocationPermissionPage({super.key});

  Future<void> _enable(BuildContext context, WidgetRef ref) async {
    try {
      await ref.read(getCurrentPositionProvider)();
    } on Failure {
      // Refus ou GPS coupé : la carte l'explique déjà et se centre par défaut.
    }
    if (context.mounted) context.go(AppRoutes.home);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.t.onboarding;
    void skip() => context.go(AppRoutes.home);
    return StepPageLayout(
      headerTitle: t.header,
      headerAction: AppButton(
        label: t.skip,
        variant: AppButtonVariant.text,
        size: AppButtonSize.small,
        onPressed: skip,
      ),
      belowHeader: const OnboardingStepper(current: 2),
      illustration: const LocationIllustration(),
      centered: true,
      title: t.location.title,
      subtitle: t.location.subtitle,
      bottom: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        spacing: context.appTheme.spacing.spacing2xs,
        children: [
          AppButton(
            label: t.location.enable,
            onPressed: () => _enable(context, ref),
          ),
          AppButton(
            label: t.location.later,
            variant: AppButtonVariant.text,
            onPressed: skip,
          ),
        ],
      ),
      children: const [],
    );
  }
}
