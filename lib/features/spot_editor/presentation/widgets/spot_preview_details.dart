import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:spotshare/core/format/one_decimal.dart';
import 'package:spotshare/core/geo/geo_distance.dart';
import 'package:spotshare/core/theme/app_theme.dart';
import 'package:spotshare/core/widgets/spot_category_ui.dart';
import 'package:spotshare/features/spot/domain/entities/geo_position.dart';
import 'package:spotshare/features/spot_editor/presentation/providers/location_providers.dart';
import 'package:spotshare/features/spot_editor/presentation/providers/spot_editor_providers.dart';
import 'package:spotshare/i18n/strings.g.dart';

class SpotPreviewDetails extends ConsumerWidget {
  const SpotPreviewDetails({
    required this.spotId,
    required this.titleController,
    super.key,
  });

  final String? spotId;
  final TextEditingController titleController;

  String? _distance(Translations t, GeoPosition? from, GeoPosition? to) {
    if (from == null || to == null) return null;
    final meters = distanceInMeters(
      from.latitude,
      from.longitude,
      to.latitude,
      to.longitude,
    );
    return meters < 1000
        ? t.map.meters(n: (meters / 10).round() * 10)
        : t.map.kilometers(n: formatOneDecimal(t, meters / 1000));
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.t;
    final theme = context.appTheme;
    final muted = theme.colors.foregroundMuted;
    final draft = ref.watch(spotDraftProvider(spotId));
    final user = ref.watch(previewUserPositionProvider).value;
    final category = draft.category?.label(t);
    final distance = _distance(t, user, draft.location);
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: theme.spacing.spacing2xs,
      children: [
        if (category != null)
          Text(
            distance == null ? category : '$category · $distance',
            style: theme.textStyles.b3.copyWith(color: muted),
          ),
        ValueListenableBuilder(
          valueListenable: titleController,
          builder: (context, value, _) => Text(
            value.text.trim(),
            style: theme.textStyles.h3,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
        if (draft.tags.isNotEmpty)
          Text(
            draft.tags.map((tag) => '#$tag').join(' · '),
            style: theme.textStyles.b2.copyWith(color: muted),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
      ],
    );
  }
}
