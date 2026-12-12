import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:spotshare/core/error/failure.dart';
import 'package:spotshare/core/error/failure_message.dart';
import 'package:spotshare/core/theme/app_theme.dart';
import 'package:spotshare/core/widgets/app_button.dart';
import 'package:spotshare/features/map/presentation/providers/map_providers.dart';
import 'package:spotshare/i18n/strings.g.dart';

// Position refusée ou introuvable : la carte reste utilisable sur Paris.
class LocationNotice extends ConsumerWidget {
  const LocationNotice({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final error = ref.watch(userPositionProvider.select((p) => p.error));
    if (error == null) return const SizedBox.shrink();
    final t = context.t;
    final theme = context.appTheme;
    final failure = asFailure(error);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: theme.colors.surface,
        borderRadius: BorderRadius.circular(theme.radius.rM),
        boxShadow: theme.shadows.float,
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
            AppButton(
              label: t.errors.retry,
              variant: AppButtonVariant.text,
              size: AppButtonSize.small,
              onPressed: () => ref.invalidate(userPositionProvider),
            ),
          ],
        ),
      ),
    );
  }
}
