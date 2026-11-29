import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:spotshare/core/theme/app_theme.dart';
import 'package:spotshare/features/auth/presentation/providers/auth_providers.dart';
import 'package:spotshare/features/profile/presentation/providers/profile_providers.dart';
import 'package:spotshare/i18n/strings.g.dart';

// Initiale du profil ; ouvre un menu avec la déconnexion.
class MapProfileButton extends ConsumerWidget {
  const MapProfileButton({super.key});

  static const _size = 44.0;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.t;
    final theme = context.appTheme;
    final initial = ref.watch(
      currentProfileProvider.select(
        (profile) => profile.value?.displayName.characters.firstOrNull,
      ),
    );
    return PopupMenuButton<void>(
      tooltip: t.map.profile,
      itemBuilder: (context) => [
        PopupMenuItem<void>(
          onTap: () => ref.read(signOutProvider)(),
          child: Text(t.profile.signOut),
        ),
      ],
      child: SizedBox.square(
        dimension: _size,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: theme.colors.surfaceMuted,
            shape: BoxShape.circle,
          ),
          child: Center(
            child: initial == null
                ? Icon(Icons.person, color: theme.colors.foreground)
                : Text(initial.toUpperCase(), style: theme.textStyles.h3),
          ),
        ),
      ),
    );
  }
}
