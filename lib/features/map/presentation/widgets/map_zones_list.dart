import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:spotshare/core/error/failure.dart';
import 'package:spotshare/core/error/failure_message.dart';
import 'package:spotshare/core/network/connectivity_provider.dart';
import 'package:spotshare/core/theme/app_theme.dart';
import 'package:spotshare/core/widgets/app_button.dart';
import 'package:spotshare/features/map/domain/entities/map_zone.dart';
import 'package:spotshare/features/map/presentation/providers/map_zone_providers.dart';
import 'package:spotshare/features/map/presentation/widgets/download_zone_sheet.dart';
import 'package:spotshare/features/map/presentation/widgets/map_zone_download_pill.dart';
import 'package:spotshare/features/map/presentation/widgets/map_zone_tile.dart';
import 'package:spotshare/i18n/strings.g.dart';

// Dans les Réglages : les zones téléchargées, et un bouton pour ajouter celle que montre la carte.
class MapZonesList extends ConsumerWidget {
  const MapZonesList({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.t;
    final theme = context.appTheme;
    final zones = ref.watch(mapZonesProvider);
    final idle = ref.watch(
      mapZoneDownloadProvider.select((download) => download is MapZoneIdle),
    );
    final canDownload =
        idle &&
        ref.watch(isOnlineNowProvider) &&
        ref.watch(viewedMapCenterProvider.select((center) => center != null));
    final message = switch (zones) {
      AsyncValue(:final error?) => asFailure(error).message(t),
      AsyncValue(value: []) => t.map.zones.empty,
      _ => null,
    };
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: theme.spacing.spacingS,
      children: [
        if (message != null)
          Text(
            message,
            style: theme.textStyles.b3.copyWith(
              color: theme.colors.foregroundMuted,
            ),
          ),
        for (final zone in zones.value ?? const <MapZone>[])
          MapZoneTile(key: ValueKey(zone.id), zone: zone),
        if (!idle)
          const Align(
            alignment: AlignmentDirectional.centerStart,
            child: MapZoneDownloadPill(),
          ),
        AppButton(
          label: t.map.zones.downloadViewed,
          icon: Icons.download,
          variant: AppButtonVariant.outlined,
          onPressed: canDownload ? () => showDownloadZoneSheet(context) : null,
        ),
      ],
    );
  }
}
