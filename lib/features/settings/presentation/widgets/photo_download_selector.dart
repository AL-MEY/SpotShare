import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:spotshare/core/widgets/app_segmented_control.dart';
import 'package:spotshare/features/settings/domain/entities/app_preferences.dart';
import 'package:spotshare/features/settings/presentation/providers/settings_providers.dart';
import 'package:spotshare/i18n/strings.g.dart';

// Wi-Fi seulement / Toujours / Jamais : lu par spotCoversPreloadProvider.
class PhotoDownloadSelector extends ConsumerWidget {
  const PhotoDownloadSelector({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.t.settings;
    return AppSegmentedControl(
      segments: [
        ButtonSegment(
          value: PhotoDownloadPreference.wifiOnly,
          label: Text(t.photoDownloadWifi),
        ),
        ButtonSegment(
          value: PhotoDownloadPreference.always,
          label: Text(t.photoDownloadAlways),
        ),
        ButtonSegment(
          value: PhotoDownloadPreference.never,
          label: Text(t.photoDownloadNever),
        ),
      ],
      selected: ref.watch(
        appPreferencesProvider.select((p) => p.photoDownload),
      ),
      onChanged: (value) =>
          ref.read(appPreferencesProvider.notifier).setPhotoDownload(value),
    );
  }
}
