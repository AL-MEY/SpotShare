import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:spotshare/core/theme/app_theme.dart';
import 'package:spotshare/core/widgets/app_button.dart';
import 'package:spotshare/core/widgets/location_picker.dart';
import 'package:spotshare/features/feed/domain/entities/feed_zone.dart';
import 'package:spotshare/features/feed/presentation/providers/feed_providers.dart';
import 'package:spotshare/features/feed/presentation/widgets/feed_radius_slider.dart';
import 'package:spotshare/features/feed/presentation/widgets/feed_zone_center_picker.dart';
import 'package:spotshare/features/feed/presentation/widgets/feed_zone_mode_switch.dart';
import 'package:spotshare/i18n/strings.g.dart';

Future<void> showFeedZoneSheet(
  BuildContext context, {
  required LocationPickerBuilder locationPicker,
}) => showModalBottomSheet<void>(
  context: context,
  isScrollControlled: true,
  showDragHandle: true,
  backgroundColor: context.appTheme.colors.surface,
  builder: (_) => FeedZoneSheet(locationPicker: locationPicker),
);

// Réglage de la zone « À proximité » : centre (ma position ou un point de la carte) et rayon.
// Chaque changement s'applique tout de suite au feed, sans brouillon à valider.
class FeedZoneSheet extends ConsumerWidget {
  const FeedZoneSheet({super.key, required this.locationPicker});

  final LocationPickerBuilder locationPicker;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.t.feed.zone;
    final theme = context.appTheme;
    final spacing = theme.spacing;
    final chosen = ref.watch(
      feedZoneProvider.select((zone) => zone.center is ChosenPlace),
    );
    return SafeArea(
      child: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(
          spacing.spacingL,
          0,
          spacing.spacingL,
          spacing.spacingL,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: spacing.spacingM,
          children: [
            Text(t.title, style: theme.textStyles.h2),
            Text(t.center, style: theme.textStyles.l1),
            const FeedZoneModeSwitch(),
            AnimatedSize(
              duration: Durations.medium2,
              curve: Curves.easeOutCubic,
              child: chosen
                  ? FeedZoneCenterPicker(locationPicker: locationPicker)
                  : const SizedBox(width: double.infinity),
            ),
            Text(t.radius, style: theme.textStyles.l1),
            const FeedRadiusSlider(),
            AppButton(
              label: t.done,
              onPressed: () => Navigator.of(context).pop(),
            ),
          ],
        ),
      ),
    );
  }
}
