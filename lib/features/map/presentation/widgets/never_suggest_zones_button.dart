import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:spotshare/core/widgets/app_button.dart';
import 'package:spotshare/features/settings/domain/entities/app_preferences.dart';
import 'package:spotshare/features/settings/presentation/providers/settings_providers.dart';
import 'package:spotshare/i18n/strings.g.dart';

class NeverSuggestZonesButton extends ConsumerWidget {
  const NeverSuggestZonesButton({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final suggests = ref.watch(
      appPreferencesProvider.select(
        (p) => p.mapDownload == MapDownloadPreference.suggest,
      ),
    );
    if (!suggests) return const SizedBox.shrink();
    return AppButton(
      label: context.t.map.zones.neverSuggest,
      variant: AppButtonVariant.text,
      onPressed: () {
        ref
            .read(appPreferencesProvider.notifier)
            .setMapDownload(MapDownloadPreference.never);
        Navigator.pop(context, false);
      },
    );
  }
}
