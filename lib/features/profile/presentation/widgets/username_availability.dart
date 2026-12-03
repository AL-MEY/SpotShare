import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:spotshare/core/theme/app_theme.dart';
import 'package:spotshare/features/profile/domain/usecases/check_username.dart';
import 'package:spotshare/features/profile/presentation/providers/profile_providers.dart';
import 'package:spotshare/i18n/strings.g.dart';

// « Disponible » / « Déjà pris » sous le champ ; rien tant que le nom est mal formé (le validateur s'en charge).
class UsernameAvailability extends ConsumerWidget {
  const UsernameAvailability({required this.username, super.key});

  final String username;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = context.appTheme;
    final colors = theme.colors;
    final t = context.t.profile;
    if (username.isEmpty) return const SizedBox.shrink();
    final (icon, label, color) = switch (ref.watch(
      usernameAvailabilityProvider(username),
    )) {
      AsyncData(value: UsernameStatus.available) => (
        Icons.check,
        t.usernameAvailable,
        colors.success,
      ),
      AsyncData(value: UsernameStatus.taken) => (
        Icons.close,
        t.usernameTaken,
        colors.error,
      ),
      AsyncLoading() => (null, t.usernameChecking, colors.foregroundMuted),
      _ => (null, null, colors.foregroundMuted),
    };
    if (label == null) return const SizedBox.shrink();
    return Semantics(
      liveRegion: true,
      child: Row(
        spacing: theme.spacing.spacingXs,
        children: [
          if (icon != null)
            Icon(icon, size: theme.spacing.spacingM, color: color),
          Text(
            label,
            style: theme.textStyles.b3.copyWith(
              fontWeight: FontWeight.w600,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}
