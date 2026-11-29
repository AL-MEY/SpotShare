import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:spotshare/core/theme/app_theme.dart';
import 'package:spotshare/features/spot_editor/domain/entities/pending_spot.dart';
import 'package:spotshare/features/spot_editor/presentation/providers/pending_spot_providers.dart';
import 'package:spotshare/i18n/strings.g.dart';

class PendingSpotTile extends ConsumerWidget {
  const PendingSpotTile({required this.spot, super.key});

  final PendingSpot spot;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.t.spotEditor.offline;
    final theme = context.appTheme;
    final title = spot.draft.title;
    final hasFailed = spot.status == PendingSpotStatus.failed;
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Icon(
        hasFailed ? Icons.error_outline : Icons.schedule,
        color: hasFailed ? theme.colors.error : theme.colors.foregroundMuted,
      ),
      title: Text(title, maxLines: 1, overflow: TextOverflow.ellipsis),
      subtitle: Text(hasFailed ? t.failed : t.waiting),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (hasFailed)
            IconButton(
              icon: const Icon(Icons.refresh),
              tooltip: t.retry(title: title),
              onPressed: () => ref
                  .read(pendingSpotsSyncProvider.notifier)
                  .retry(spot.spotId),
            ),
          IconButton(
            icon: const Icon(Icons.delete_outline),
            tooltip: t.remove(title: title),
            onPressed: () =>
                ref.read(pendingSpotRepositoryProvider).remove(spot.spotId),
          ),
        ],
      ),
    );
  }
}
