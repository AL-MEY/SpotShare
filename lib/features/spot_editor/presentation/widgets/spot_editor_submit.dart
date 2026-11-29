import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:spotshare/core/network/connectivity_provider.dart';
import 'package:spotshare/core/theme/app_theme.dart';
import 'package:spotshare/core/widgets/loading_button.dart';
import 'package:spotshare/features/spot_editor/presentation/providers/pending_spot_providers.dart';
import 'package:spotshare/features/spot_editor/presentation/providers/spot_editor_providers.dart';
import 'package:spotshare/i18n/strings.g.dart';

// Bouton d'envoi du formulaire. Hors ligne : une création se garde sur l'appareil, une édition attend le réseau.
class SpotEditorSubmit extends ConsumerWidget {
  const SpotEditorSubmit({
    required this.isEditing,
    required this.onSubmit,
    super.key,
  });

  final bool isEditing;
  final VoidCallback onSubmit;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.t.spotEditor;
    final theme = context.appTheme;
    // État du réseau inconnu (première image) = en ligne : c'est le cas courant.
    final isOnline = ref.watch(isOnlineProvider).value ?? true;
    final isLoading =
        ref.watch(spotEditorControllerProvider).isLoading ||
        ref.watch(queueSpotControllerProvider).isLoading;
    final label = switch ((isEditing, isOnline)) {
      (true, _) => t.save,
      (false, true) => t.publish,
      (false, false) => t.offline.saveOffline,
    };
    final isBlocked = isEditing && !isOnline;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: theme.spacing.spacingXs,
      children: [
        LoadingButton(
          label: label,
          isLoading: isLoading,
          onPressed: isBlocked ? null : onSubmit,
        ),
        if (isBlocked)
          Text(
            t.offline.editUnavailable,
            textAlign: TextAlign.center,
            style: theme.textStyles.b3.copyWith(
              color: theme.colors.foregroundMuted,
            ),
          ),
      ],
    );
  }
}
