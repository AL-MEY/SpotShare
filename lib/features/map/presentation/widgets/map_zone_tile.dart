import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:spotshare/core/error/failure.dart';
import 'package:spotshare/core/error/failure_message.dart';
import 'package:spotshare/core/feedback/app_haptics.dart';
import 'package:spotshare/core/format/distance_label.dart';
import 'package:spotshare/core/theme/app_theme.dart';
import 'package:spotshare/core/widgets/confirm_dialog.dart';
import 'package:spotshare/features/map/domain/entities/map_zone.dart';
import 'package:spotshare/features/map/presentation/providers/map_zone_providers.dart';
import 'package:spotshare/i18n/strings.g.dart';

class MapZoneTile extends ConsumerWidget {
  const MapZoneTile({required this.zone, super.key});

  final MapZone zone;

  Future<void> _delete(BuildContext context, WidgetRef ref) async {
    final t = context.t;
    final messenger = ScaffoldMessenger.of(context);
    final deletion = ref.read(mapZoneDeletionProvider.notifier);
    final confirmed = await showConfirmDialog(
      context,
      title: t.map.zones.deleteTitle,
      message: t.map.zones.deleteMessage,
      cancelLabel: t.map.zones.cancel,
      confirmLabel: t.map.zones.confirmDelete,
    );
    if (!confirmed) return;
    try {
      await deletion.delete(zone.id);
    } on Failure catch (failure) {
      AppHaptics.error();
      messenger.showSnackBar(SnackBar(content: Text(failure.message(t))));
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.t;
    final deleting = ref.watch(
      mapZoneDeletionProvider.select((ids) => ids.contains(zone.id)),
    );
    final date = DateFormat.yMMMd(t.$meta.locale.languageCode)
        .format(zone.downloadedAt);
    final megabytes = (zone.sizeInBytes / 1000000).ceil();
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Icon(
        Icons.map_outlined,
        color: context.appTheme.colors.foregroundMuted,
      ),
      title: Text(zone.name, maxLines: 1, overflow: TextOverflow.ellipsis),
      subtitle: Text(
        t.map.zones.details(
          radius: distanceLabel(t, zone.radiusInMeters),
          size: megabytes,
          date: date,
        ),
      ),
      trailing: IconButton(
        icon: deleting
            ? SizedBox.square(
                dimension: context.appTheme.spacing.spacingL,
                child: const CircularProgressIndicator(),
              )
            : const Icon(Icons.delete_outline),
        tooltip: t.map.zones.delete(name: zone.name),
        onPressed: AppHaptics.withTap(
          deleting ? null : () => _delete(context, ref),
        ),
      ),
    );
  }
}
