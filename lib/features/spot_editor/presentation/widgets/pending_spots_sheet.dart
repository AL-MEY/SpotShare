import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:spotshare/core/theme/app_theme.dart';
import 'package:spotshare/features/spot_editor/presentation/providers/pending_spot_providers.dart';
import 'package:spotshare/features/spot_editor/presentation/widgets/pending_spot_tile.dart';
import 'package:spotshare/i18n/strings.g.dart';

// La liste des spots en attente, avec pour chacun : réessayer (s'il a été refusé) ou le retirer.
class PendingSpotsSheet extends ConsumerWidget {
  const PendingSpotsSheet({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.t.spotEditor.offline;
    final theme = context.appTheme;
    final spots = ref.watch(pendingSpotsProvider).value ?? const [];
    return SafeArea(
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: theme.spacing.spacingL),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: theme.spacing.spacingXs,
          children: [
            Text(t.sheetTitle, style: theme.textStyles.h3),
            Text(
              t.sheetHint,
              style: theme.textStyles.b3.copyWith(
                color: theme.colors.foregroundMuted,
              ),
            ),
            Flexible(
              child: ListView.builder(
                shrinkWrap: true,
                itemCount: spots.length,
                itemBuilder: (context, index) => PendingSpotTile(
                  key: ValueKey(spots[index].spotId),
                  spot: spots[index],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
