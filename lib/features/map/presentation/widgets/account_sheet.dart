import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:spotshare/core/theme/app_theme.dart';
import 'package:spotshare/core/widgets/app_button.dart';
import 'package:spotshare/features/auth/presentation/providers/auth_providers.dart';
import 'package:spotshare/features/profile/presentation/providers/profile_providers.dart';
import 'package:spotshare/i18n/strings.g.dart';

Future<void> showAccountSheet(BuildContext context) =>
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      backgroundColor: context.appTheme.colors.surface,
      builder: (_) => const AccountSheet(),
    );

class AccountSheet extends ConsumerWidget {
  const AccountSheet({super.key});

  static const _avatarSize = 56.0;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.t;
    final theme = context.appTheme;
    final name = ref.watch(
      currentProfileProvider.select((profile) => profile.value?.displayName),
    );
    final initial = name?.characters.firstOrNull;
    return SafeArea(
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          theme.spacing.spacingL,
          0,
          theme.spacing.spacingL,
          theme.spacing.spacingL,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          spacing: theme.spacing.spacingL,
          children: [
            Row(
              spacing: theme.spacing.spacingS,
              children: [
                SizedBox.square(
                  dimension: _avatarSize,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: theme.colors.surfaceMuted,
                      shape: BoxShape.circle,
                    ),
                    child: Center(
                      child: initial == null
                          ? Icon(Icons.person, color: theme.colors.foreground)
                          : Text(
                              initial.toUpperCase(),
                              style: theme.textStyles.h2,
                            ),
                    ),
                  ),
                ),
                Expanded(
                  child: Text(
                    name ?? t.map.profile,
                    style: theme.textStyles.h3,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
            AppButton(
              label: t.profile.signOut,
              variant: AppButtonVariant.outlined,
              onPressed: () {
                Navigator.of(context).pop();
                ref.read(signOutProvider)();
              },
            ),
          ],
        ),
      ),
    );
  }
}
