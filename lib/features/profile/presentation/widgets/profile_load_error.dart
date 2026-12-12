import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:spotshare/core/error/failure.dart';
import 'package:spotshare/core/error/failure_message.dart';
import 'package:spotshare/core/widgets/app_button.dart';
import 'package:spotshare/core/widgets/app_message.dart';
import 'package:spotshare/features/auth/presentation/providers/auth_providers.dart';
import 'package:spotshare/features/profile/presentation/providers/profile_providers.dart';
import 'package:spotshare/i18n/strings.g.dart';

class ProfileLoadError extends ConsumerWidget {
  const ProfileLoadError({super.key, required this.failure});

  final Failure failure;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.t;
    return AppMessage(
      title: failure.title(t),
      message: failure.message(t),
      actions: [
        AppButton(
          label: t.errors.retry,
          onPressed: () => ref.invalidate(currentProfileProvider),
        ),
        AppButton(
          label: t.profile.signOut,
          variant: AppButtonVariant.text,
          onPressed: () => ref.read(signOutProvider)(),
        ),
      ],
    );
  }
}
