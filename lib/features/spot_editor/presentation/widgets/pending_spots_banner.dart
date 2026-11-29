import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:spotshare/core/theme/app_theme.dart';
import 'package:spotshare/features/spot_editor/domain/entities/pending_spot.dart';
import 'package:spotshare/features/spot_editor/presentation/providers/pending_spot_providers.dart';
import 'package:spotshare/features/spot_editor/presentation/widgets/pending_spots_sheet.dart';
import 'package:spotshare/i18n/strings.g.dart';

// Pastille posée sur la carte tant que des spots créés hors ligne attendent d'être publiés.
class PendingSpotsBanner extends ConsumerWidget {
  const PendingSpotsBanner({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = context.appTheme;
    final spots = ref.watch(pendingSpotsProvider).value ?? const [];
    if (spots.isEmpty) return const SizedBox.shrink();
    final hasFailure = spots.any((s) => s.status == PendingSpotStatus.failed);
    // Une adresse à confirmer demande un geste de l'utilisateur : l'icône le signale.
    final needsAction = spots.any(
      (s) => s.status == PendingSpotStatus.needsLocation,
    );
    final color = hasFailure ? theme.colors.error : theme.colors.foreground;
    final icon = switch ((hasFailure, needsAction)) {
      (true, _) => Icons.error_outline,
      (false, true) => Icons.edit_location_alt_outlined,
      (false, false) => Icons.cloud_upload_outlined,
    };
    return Material(
      color: theme.colors.background,
      shape: const StadiumBorder(),
      shadowColor: theme.colors.scrim,
      elevation: theme.spacing.spacing3xs,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => showModalBottomSheet<void>(
          context: context,
          showDragHandle: true,
          builder: (_) => const PendingSpotsSheet(),
        ),
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: theme.spacing.spacingM,
            vertical: theme.spacing.spacingS,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            spacing: theme.spacing.spacingXs,
            children: [
              Icon(icon, size: theme.spacing.spacingL, color: color),
              Flexible(
                child: Text(
                  context.t.spotEditor.offline.banner(n: spots.length),
                  style: theme.textStyles.l1.copyWith(color: color),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
