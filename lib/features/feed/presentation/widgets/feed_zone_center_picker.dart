import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:spotshare/core/theme/app_theme.dart';
import 'package:spotshare/core/widgets/location_picker.dart';
import 'package:spotshare/features/feed/domain/entities/feed_zone.dart';
import 'package:spotshare/features/feed/presentation/providers/feed_providers.dart';
import 'package:spotshare/i18n/strings.g.dart';

// Petite carte pour placer le centre de la zone : le pin reste au milieu, on fait glisser la carte.
class FeedZoneCenterPicker extends ConsumerStatefulWidget {
  const FeedZoneCenterPicker({super.key, required this.locationPicker});

  static const height = 220.0;

  final LocationPickerBuilder locationPicker;

  @override
  ConsumerState<FeedZoneCenterPicker> createState() =>
      _FeedZoneCenterPickerState();
}

class _FeedZoneCenterPickerState extends ConsumerState<FeedZoneCenterPicker> {
  // Contrôleur de la carte (déplacement programmé), propre à ce widget.
  final _controller = LocationPickerController();

  @override
  Widget build(BuildContext context) {
    final theme = context.appTheme;
    // Lu une fois : la carte garde ensuite sa propre caméra, que l'utilisateur déplace.
    final start = switch (ref.read(feedZoneProvider).center) {
      ChosenPlace(:final position) => position,
      AroundMe() => null,
    };
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: theme.spacing.spacingXs,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(theme.radius.rM),
          child: SizedBox(
            height: FeedZoneCenterPicker.height,
            child: widget.locationPicker(
              context,
              initialCenter: start,
              controller: _controller,
              onMoved: ref.read(feedZoneProvider.notifier).choosePlace,
            ),
          ),
        ),
        Text(
          context.t.feed.zone.pickHint,
          style: theme.textStyles.b3.copyWith(
            color: theme.colors.foregroundMuted,
          ),
        ),
      ],
    );
  }
}
