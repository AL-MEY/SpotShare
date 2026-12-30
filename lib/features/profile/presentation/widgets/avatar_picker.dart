import 'dart:io';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:spotshare/core/feedback/app_haptics.dart';
import 'package:spotshare/core/theme/app_theme.dart';
import 'package:spotshare/core/widgets/image_source_sheet.dart';
import 'package:spotshare/features/profile/presentation/providers/profile_providers.dart';
import 'package:spotshare/i18n/strings.g.dart';

class AvatarPicker extends ConsumerWidget {
  const AvatarPicker({super.key, this.currentUrl});

  // Photo actuelle (modification du profil), remplacée à l'écran par la photo choisie.
  final String? currentUrl;

  static const _size = 112.0;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = context.appTheme;
    final colors = theme.colors;
    final t = context.t.profile;
    final picked = ref.watch(pickedAvatarProvider);
    final currentUrl = this.currentUrl;
    final ImageProvider? image = picked != null
        ? FileImage(File(picked))
        : currentUrl != null
        ? CachedNetworkImageProvider(currentUrl)
        : null;
    return Center(
      child: Semantics(
        button: true,
        label: t.changeAvatar,
        child: InkResponse(
          onTap: AppHaptics.withTap(() => _showSources(context, ref)),
          radius: _size / 2,
          child: Container(
            width: _size,
            height: _size,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: colors.surface,
              border: Border.all(
                color: colors.foregroundMuted,
                width: theme.stroke.strokeS,
              ),
              image: image == null
                  ? null
                  : DecorationImage(image: image, fit: BoxFit.cover),
            ),
            child: image != null
                ? null
                : ExcludeSemantics(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      spacing: theme.spacing.spacing2xs,
                      children: [
                        Icon(
                          Icons.add_a_photo_outlined,
                          color: colors.foreground,
                        ),
                        Text(
                          t.addAvatar,
                          style: theme.textStyles.b3.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
          ),
        ),
      ),
    );
  }

  Future<void> _showSources(BuildContext context, WidgetRef ref) async {
    final source = await showModalBottomSheet<ImageSource>(
      context: context,
      showDragHandle: true,
      builder: (_) => const ImageSourceSheet(),
    );
    if (source == null || !context.mounted) return;
    await ref.read(pickedAvatarProvider.notifier).pick(source);
  }
}
