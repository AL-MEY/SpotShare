import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:spotshare/core/widgets/app_segmented_control.dart';
import 'package:spotshare/features/settings/domain/entities/app_preferences.dart';
import 'package:spotshare/features/settings/presentation/providers/settings_providers.dart';
import 'package:spotshare/i18n/strings.g.dart';

// Me proposer / Jamais : lu par la carte avant d'afficher sa proposition.
class MapDownloadSelector extends ConsumerWidget {
  const MapDownloadSelector({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.t.settings;
    return AppSegmentedControl(
      segments: [
        ButtonSegment(
          value: MapDownloadPreference.suggest,
          label: Text(t.mapDownloadSuggest),
        ),
        ButtonSegment(
          value: MapDownloadPreference.never,
          label: Text(t.mapDownloadNever),
        ),
      ],
      selected: ref.watch(appPreferencesProvider.select((p) => p.mapDownload)),
      onChanged: (value) =>
          ref.read(appPreferencesProvider.notifier).setMapDownload(value),
    );
  }
}
