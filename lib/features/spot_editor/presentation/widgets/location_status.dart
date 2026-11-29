import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:spotshare/core/theme/app_theme.dart';
import 'package:spotshare/features/spot_editor/presentation/providers/spot_editor_providers.dart';
import 'package:spotshare/i18n/strings.g.dart';

// Dit si le spot est placé sur la carte : c'est la position, pas le texte de l'adresse, qui le situe.
class LocationStatus extends ConsumerWidget {
  const LocationStatus({required this.spotId, super.key});

  static const _decimals = 4;

  final String? spotId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.t.spotEditor.location;
    final theme = context.appTheme;
    final location = ref.watch(
      spotDraftProvider(spotId).select((draft) => draft.location),
    );
    final color = location == null
        ? theme.colors.foregroundMuted
        : theme.colors.foreground;
    return Row(
      spacing: theme.spacing.spacingXs,
      children: [
        Icon(
          location == null ? Icons.location_off_outlined : Icons.location_on,
          size: theme.spacing.spacingM,
          color: color,
        ),
        Expanded(
          child: Text(
            location == null
                ? t.notPositioned
                : t.positioned(
                    latitude: location.latitude.toStringAsFixed(_decimals),
                    longitude: location.longitude.toStringAsFixed(_decimals),
                  ),
            style: theme.textStyles.b3.copyWith(color: color),
          ),
        ),
      ],
    );
  }
}
