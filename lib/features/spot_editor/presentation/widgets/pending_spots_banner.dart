import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:spotshare/core/widgets/notice_pill.dart';
import 'package:spotshare/features/spot_editor/domain/entities/pending_spot.dart';
import 'package:spotshare/features/spot_editor/presentation/providers/pending_spot_providers.dart';
import 'package:spotshare/features/spot_editor/presentation/widgets/pending_spots_sheet.dart';
import 'package:spotshare/i18n/strings.g.dart';

// Pastille posée sur la carte tant que des spots créés hors ligne attendent d'être publiés.
class PendingSpotsBanner extends ConsumerWidget {
  const PendingSpotsBanner({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final spots = ref.watch(pendingSpotsProvider).value ?? const [];
    if (spots.isEmpty) return const SizedBox.shrink();
    final hasFailure = spots.any((s) => s.status == PendingSpotStatus.failed);
    // Une adresse à confirmer demande un geste de l'utilisateur : l'icône le signale.
    final needsAction = spots.any(
      (s) => s.status == PendingSpotStatus.needsLocation,
    );
    final icon = switch ((hasFailure, needsAction)) {
      (true, _) => Icons.error_outline,
      (false, true) => Icons.edit_location_alt_outlined,
      (false, false) => Icons.cloud_upload_outlined,
    };
    return NoticePill(
      icon: icon,
      label: context.t.spotEditor.offline.banner(n: spots.length),
      isError: hasFailure,
      onTap: () => showModalBottomSheet<void>(
        context: context,
        showDragHandle: true,
        builder: (_) => const PendingSpotsSheet(),
      ),
    );
  }
}
