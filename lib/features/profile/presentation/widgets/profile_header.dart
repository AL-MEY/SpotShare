import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:spotshare/core/router/app_router.dart';
import 'package:spotshare/core/theme/app_theme.dart';
import 'package:spotshare/core/widgets/app_button.dart';
import 'package:spotshare/core/widgets/app_icon_button.dart';
import 'package:spotshare/core/widgets/author_avatar.dart';
import 'package:spotshare/features/profile/presentation/providers/profile_providers.dart';
import 'package:spotshare/i18n/strings.g.dart';

// Photo, nom et bio. Sur mon profil : « Modifier le profil » et les réglages.
class ProfileHeader extends ConsumerWidget {
  const ProfileHeader({super.key, required this.userId, required this.isMe});

  static const avatarSize = 96.0;

  final String userId;
  final bool isMe;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = context.appTheme;
    final t = context.t;
    final state = ref.watch(userProfileProvider(userId));
    final profile = state.value;
    final name = profile?.displayName.trim() ?? '';
    final bio = profile?.bio.trim() ?? '';
    return Column(
      spacing: theme.spacing.spacingS,
      children: [
        AuthorAvatar(
          avatarUrl: profile?.avatarUrl,
          size: avatarSize,
          name: name,
        ),
        Text(
          // Pendant le chargement : rien plutôt que « Auteur inconnu ».
          name.isEmpty && (state.hasValue || state.hasError)
              ? t.spot.unknownAuthor
              : name,
          style: theme.textStyles.h2,
          textAlign: TextAlign.center,
        ),
        if (bio.isNotEmpty)
          Text(
            bio,
            style: theme.textStyles.b2.copyWith(
              color: theme.colors.foregroundMuted,
            ),
            textAlign: TextAlign.center,
          ),
        if (isMe)
          Row(
            spacing: theme.spacing.spacingS,
            children: [
              Expanded(
                child: AppButton(
                  label: t.profile.edit,
                  variant: AppButtonVariant.outlined,
                  onPressed: () => context.push(AppRoutes.profileEdit),
                ),
              ),
              AppIconButton(
                icon: Icons.settings_outlined,
                tooltip: t.profile.settings,
                onPressed: () => context.push(AppRoutes.profileSettings),
              ),
            ],
          ),
      ],
    );
  }
}
