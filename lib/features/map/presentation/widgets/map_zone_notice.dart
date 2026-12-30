import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:spotshare/core/feedback/app_haptics.dart';
import 'package:spotshare/core/widgets/notice_pill.dart';
import 'package:spotshare/features/map/presentation/providers/map_zone_providers.dart';
import 'package:spotshare/features/map/presentation/widgets/download_zone_sheet.dart';
import 'package:spotshare/features/map/presentation/widgets/map_zone_download_pill.dart';
import 'package:spotshare/i18n/strings.g.dart';

// Sur la carte : propose de télécharger la zone affichée, puis suit le téléchargement.
class MapZoneNotice extends ConsumerWidget {
  const MapZoneNotice({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.t.map.zones;
    ref.listen(mapZoneDownloadProvider, (previous, next) {
      if (previous is! MapZoneDownloading) return;
      if (next is MapZoneFailed) AppHaptics.error();
      if (next is! MapZoneIdle) return;
      AppHaptics.success();
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(t.done)));
    });
    final idle = ref.watch(
      mapZoneDownloadProvider.select((download) => download is MapZoneIdle),
    );
    if (!idle) return const MapZoneDownloadPill();
    if (!ref.watch(suggestsMapZoneProvider)) return const SizedBox.shrink();
    return NoticePill(
      icon: Icons.download_for_offline_outlined,
      label: t.suggest,
      onTap: () async {
        final started = await showDownloadZoneSheet(context);
        if (!started && context.mounted) {
          ref.read(mapZoneSuggestionHiddenProvider.notifier).hide();
        }
      },
    );
  }
}
