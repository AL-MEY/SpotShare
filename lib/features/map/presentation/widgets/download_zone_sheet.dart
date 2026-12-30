import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:spotshare/core/format/distance_label.dart';
import 'package:spotshare/core/network/connectivity_provider.dart';
import 'package:spotshare/core/theme/app_theme.dart';
import 'package:spotshare/core/widgets/app_button.dart';
import 'package:spotshare/core/widgets/app_text_field.dart';
import 'package:spotshare/core/widgets/radius_slider.dart';
import 'package:spotshare/features/map/domain/entities/map_zone_radius.dart';
import 'package:spotshare/features/map/presentation/providers/map_zone_providers.dart';
import 'package:spotshare/features/settings/domain/entities/app_preferences.dart';
import 'package:spotshare/features/settings/presentation/providers/settings_providers.dart';
import 'package:spotshare/i18n/strings.g.dart';

// Vrai si l'utilisateur a lancé le téléchargement.
Future<bool> showDownloadZoneSheet(BuildContext context) async =>
    await showModalBottomSheet<bool>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (_) => const DownloadZoneSheet(),
    ) ??
    false;

// Demande l'accord avant de télécharger la zone affichée, avec un rayon et un nom pour la retrouver.
class DownloadZoneSheet extends ConsumerStatefulWidget {
  const DownloadZoneSheet({super.key});

  @override
  ConsumerState<DownloadZoneSheet> createState() => _DownloadZoneSheetState();
}

class _DownloadZoneSheetState extends ConsumerState<DownloadZoneSheet> {
  static const _maxNameLength = 40;

  final _name = TextEditingController();
  var _radius = MapZoneRadius.initial;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  void _download(String defaultName) {
    final center = ref.read(viewedMapCenterProvider);
    if (center == null) return;
    final name = _name.text.trim();
    ref
        .read(mapZoneDownloadProvider.notifier)
        .start(
          name: name.isEmpty ? defaultName : name,
          center: center,
          radiusInMeters: _radius.meters,
        );
    Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    final t = context.t.map.zones;
    final theme = context.appTheme;
    final muted = theme.textStyles.b2.copyWith(
      color: theme.colors.foregroundMuted,
    );
    final onWifi = ref.watch(isOnWifiProvider).value ?? false;
    final count = ref.watch(mapZonesProvider).value?.length ?? 0;
    final radius = distanceLabel(context.t, _radius.meters);
    final defaultName = t.defaultName(n: count + 1);
    return SafeArea(
      child: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(
          theme.spacing.spacingL,
          0,
          theme.spacing.spacingL,
          theme.spacing.spacingL + MediaQuery.viewInsetsOf(context).bottom,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: theme.spacing.spacingM,
          children: [
            Text(t.sheetTitle, style: theme.textStyles.h3),
            Text(
              t.sheetHint(radius: radius, size: _radius.bigCityMegabytes),
              style: muted,
            ),
            if (!onWifi) Text(t.mobileData, style: theme.textStyles.b2),
            Text(t.radius(radius: radius), style: theme.textStyles.l1),
            RadiusSlider(
              radiiInMeters: [for (final r in MapZoneRadius.values) r.meters],
              index: _radius.index,
              onChanged: (index) =>
                  setState(() => _radius = MapZoneRadius.values[index]),
            ),
            AppTextField(
              label: t.name,
              controller: _name,
              hint: defaultName,
              maxLength: _maxNameLength,
              textCapitalization: TextCapitalization.sentences,
            ),
            AppButton(
              label: t.download,
              icon: Icons.download,
              onPressed: () => _download(defaultName),
            ),
            const _NeverSuggestButton(),
          ],
        ),
      ),
    );
  }
}

class _NeverSuggestButton extends ConsumerWidget {
  const _NeverSuggestButton();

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
