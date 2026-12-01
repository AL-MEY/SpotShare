import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:spotshare/core/theme/app_theme.dart';
import 'package:spotshare/features/spot_editor/presentation/providers/spot_editor_providers.dart';
import 'package:spotshare/i18n/strings.g.dart';

class PinAddressRow extends ConsumerWidget {
  const PinAddressRow({
    required this.spotId,
    required this.addressController,
    super.key,
  });

  static const iconSize = 36.0;
  static const _decimals = 4;

  final String? spotId;
  final TextEditingController addressController;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.t.spotEditor.location;
    final theme = context.appTheme;
    final location = ref.watch(
      spotDraftProvider(spotId).select((draft) => draft.location),
    );
    final muted = theme.textStyles.b3.copyWith(
      color: theme.colors.foregroundMuted,
    );
    return Row(
      spacing: theme.spacing.spacingS,
      children: [
        Container(
          width: iconSize,
          height: iconSize,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: theme.colors.border,
          ),
          child: Icon(
            location == null ? Icons.location_off_outlined : Icons.place,
            size: theme.spacing.spacingL,
          ),
        ),
        Expanded(
          child: location == null
              ? Text(t.notPositioned, style: muted)
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    ValueListenableBuilder(
                      valueListenable: addressController,
                      builder: (context, value, _) => Text(
                        value.text.trim().isEmpty ? t.noAddress : value.text,
                        style: theme.textStyles.l1,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    Text(
                      t.positioned(
                        latitude: location.latitude.toStringAsFixed(_decimals),
                        longitude: location.longitude.toStringAsFixed(
                          _decimals,
                        ),
                      ),
                      style: muted,
                    ),
                  ],
                ),
        ),
      ],
    );
  }
}
