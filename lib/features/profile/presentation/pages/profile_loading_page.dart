import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:spotshare/core/error/failure.dart';
import 'package:spotshare/core/theme/app_theme.dart';
import 'package:spotshare/core/widgets/status_bar_style.dart';
import 'package:spotshare/features/profile/presentation/providers/profile_providers.dart';
import 'package:spotshare/features/profile/presentation/widgets/profile_load_error.dart';

class ProfileLoadingPage extends ConsumerWidget {
  const ProfileLoadingPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return StatusBarStyle.forBackground(
      context.appTheme.colors.background,
      child: Scaffold(
        body: SafeArea(
          child: Center(
            child: AnimatedSwitcher(
              duration: kThemeAnimationDuration,
              child: switch (ref.watch(currentProfileProvider)) {
                AsyncError(:final Failure error) => ProfileLoadError(
                  failure: error,
                ),
                _ => const CircularProgressIndicator(),
              },
            ),
          ),
        ),
      ),
    );
  }
}
