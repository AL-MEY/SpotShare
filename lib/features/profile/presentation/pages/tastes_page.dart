import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:spotshare/core/error/failure.dart';
import 'package:spotshare/core/router/app_router.dart';
import 'package:spotshare/core/widgets/app_button.dart';
import 'package:spotshare/core/widgets/error_bottom_sheet.dart';
import 'package:spotshare/core/widgets/onboarding_stepper.dart';
import 'package:spotshare/core/widgets/step_page_layout.dart';
import 'package:spotshare/features/profile/domain/entities/user_profile.dart';
import 'package:spotshare/features/profile/presentation/providers/profile_providers.dart';
import 'package:spotshare/features/profile/presentation/widgets/tastes_grid.dart';
import 'package:spotshare/i18n/strings.g.dart';

// Étape 2 de l'onboarding, facultative : les catégories préférées sont enregistrées sur le profil.
class TastesPage extends ConsumerWidget {
  const TastesPage({super.key});

  void _save(WidgetRef ref) {
    final profile = ref.read(currentProfileProvider).value;
    if (profile == null) return;
    final saveProfile = ref.read(saveProfileProvider);
    final tastes = ref.read(selectedTastesProvider);
    ref
        .read(tastesControllerProvider.notifier)
        .submit(
          () => saveProfile(profile.copyWith(favoriteCategories: tastes)),
        );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.t.onboarding;
    void next() => context.go(AppRoutes.onboardingLocation);
    ref.listen(tastesControllerProvider, (previous, next_) {
      switch (next_) {
        case AsyncError(:final Failure error):
          showErrorBottomSheet(context, error, onRetry: () => _save(ref));
        case AsyncData() when previous?.isLoading ?? false:
          next();
        default:
      }
    });
    final count = ref.watch(selectedTastesProvider).length;
    final isLoading = ref.watch(tastesControllerProvider).isLoading;
    return StepPageLayout(
      headerTitle: t.header,
      headerAction: AppButton(
        label: t.skip,
        variant: AppButtonVariant.text,
        size: AppButtonSize.small,
        onPressed: isLoading ? null : next,
      ),
      belowHeader: const OnboardingStepper(current: 1),
      title: t.tastes.title,
      subtitle: t.tastes.subtitle(min: UserProfile.minFavoriteCategories),
      bottom: AppButton(
        label: t.tastes.submit(n: count),
        isLoading: isLoading,
        onPressed: count < UserProfile.minFavoriteCategories
            ? null
            : () => _save(ref),
      ),
      children: const [TastesGrid()],
    );
  }
}
