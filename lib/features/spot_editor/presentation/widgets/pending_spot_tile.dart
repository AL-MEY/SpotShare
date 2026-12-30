import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:spotshare/core/feedback/app_haptics.dart';
import 'package:spotshare/core/theme/app_theme.dart';
import 'package:spotshare/features/spot_editor/domain/entities/pending_spot.dart';
import 'package:spotshare/features/spot_editor/presentation/providers/pending_spot_providers.dart';
import 'package:spotshare/features/spot_editor/presentation/widgets/confirm_address_sheet.dart';
import 'package:spotshare/i18n/strings.g.dart';

class PendingSpotTile extends ConsumerWidget {
  const PendingSpotTile({required this.spot, super.key});

  final PendingSpot spot;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.t.spotEditor.offline;
    final theme = context.appTheme;
    final title = spot.draft.title;
    // Pour chaque état : son icône, son texte, et l'action qui débloque le spot (aucune s'il attend juste le réseau).
    final (icon, label, action) = switch (spot.status) {
      PendingSpotStatus.waiting => (Icons.schedule, t.waiting, null),
      PendingSpotStatus.needsLocation => (
        Icons.edit_location_alt_outlined,
        t.needsLocation,
        IconButton(
          icon: const Icon(Icons.place_outlined),
          tooltip: t.confirm(title: title),
          onPressed: AppHaptics.withTap(
            () => showModalBottomSheet<void>(
              context: context,
              showDragHandle: true,
              isScrollControlled: true,
              builder: (_) => ConfirmAddressSheet(spot: spot),
            ),
          ),
        ),
      ),
      PendingSpotStatus.failed => (
        Icons.error_outline,
        t.failed,
        IconButton(
          icon: const Icon(Icons.refresh),
          tooltip: t.retry(title: title),
          onPressed: AppHaptics.withTap(
            () =>
                ref.read(pendingSpotsSyncProvider.notifier).retry(spot.spotId),
          ),
        ),
      ),
    };
    final hasFailed = spot.status == PendingSpotStatus.failed;
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Icon(
        icon,
        color: hasFailed ? theme.colors.error : theme.colors.foregroundMuted,
      ),
      title: Text(title, maxLines: 1, overflow: TextOverflow.ellipsis),
      subtitle: Text(label),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          ?action,
          IconButton(
            icon: const Icon(Icons.delete_outline),
            tooltip: t.remove(title: title),
            onPressed: AppHaptics.withTap(
              () => ref.read(pendingSpotRepositoryProvider).remove(spot.spotId),
            ),
          ),
        ],
      ),
    );
  }
}
