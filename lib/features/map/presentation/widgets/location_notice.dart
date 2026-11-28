import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:spotshare/core/error/failure.dart';
import 'package:spotshare/core/error/failure_message.dart';
import 'package:spotshare/core/theme/app_theme.dart';
import 'package:spotshare/features/map/presentation/providers/map_providers.dart';
import 'package:spotshare/i18n/strings.g.dart';

// Bandeau affiché quand la position est refusée ou introuvable : la carte reste utilisable sur le centre de repli.
class LocationNotice extends ConsumerWidget {
  const LocationNotice({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final error = ref.watch(userPositionProvider.select((p) => p.error));
    if (error == null) return const SizedBox.shrink();
    final t = context.t;
    final theme = context.appTheme;
    final failure = error is Failure ? error : const UnknownFailure();
    return Padding(
      padding: EdgeInsets.only(bottom: theme.spacing.spacingS),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: theme.colors.surfaceMuted,
          borderRadius: BorderRadius.circular(theme.radius.rM),
        ),
        child: Padding(
          padding: EdgeInsets.all(theme.spacing.spacingS),
          child: Row(
            spacing: theme.spacing.spacingS,
            children: [
              Icon(Icons.location_off, color: theme.colors.foreground),
              Expanded(
                child: Text(
                  '${failure.message(t)} ${t.map.defaultCenter}',
                  style: theme.textStyles.b2,
                ),
              ),
              TextButton(
                onPressed: () => ref.invalidate(userPositionProvider),
                child: Text(t.errors.retry),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
