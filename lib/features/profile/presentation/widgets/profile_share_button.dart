import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:spotshare/core/router/app_router.dart';
import 'package:spotshare/core/widgets/share_link_button.dart';
import 'package:spotshare/features/profile/presentation/providers/profile_providers.dart';
import 'package:spotshare/i18n/strings.g.dart';

class ProfileShareButton extends ConsumerWidget {
  const ProfileShareButton({required this.userId, super.key});

  final String userId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.t.share;
    final name = ref.watch(
      userProfileProvider(userId).select((s) => s.value?.displayName.trim()),
    );
    return ShareLinkButton(
      path: AppRoutes.userProfile(userId),
      message: (url) => name == null || name.isEmpty
          ? t.profileUnnamed(url: url)
          : t.profile(name: name, url: url),
    );
  }
}
