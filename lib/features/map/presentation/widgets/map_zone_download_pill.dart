import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:spotshare/core/widgets/notice_pill.dart';
import 'package:spotshare/features/map/presentation/providers/map_zone_providers.dart';
import 'package:spotshare/i18n/strings.g.dart';

// Avancement ou échec du téléchargement d'une zone ; rien s'il n'y en a pas.
class MapZoneDownloadPill extends ConsumerWidget {
  const MapZoneDownloadPill({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.t.map.zones;
    return switch (ref.watch(mapZoneDownloadProvider)) {
      MapZoneIdle() => const SizedBox.shrink(),
      MapZoneDownloading(:final progress) => NoticePill(
        icon: Icons.downloading,
        label: t.downloading(percent: (progress * 100).floor()),
      ),
      MapZoneFailed() => NoticePill(
        icon: Icons.error_outline,
        label: t.failed,
        isError: true,
        onTap: ref.read(mapZoneDownloadProvider.notifier).dismissFailure,
      ),
    };
  }
}
