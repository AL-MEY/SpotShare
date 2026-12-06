import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:spotshare/features/settings/domain/entities/app_preferences.dart';
import 'package:spotshare/features/settings/presentation/providers/settings_providers.dart';
import 'package:spotshare/i18n/strings.g.dart';

// Système / Clair / Sombre : l'app change de thème tout de suite.
class ThemeSelector extends ConsumerWidget {
  const ThemeSelector({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.t.settings;
    final theme = ref.watch(appPreferencesProvider.select((p) => p.theme));
    return SegmentedButton<ThemePreference>(
      showSelectedIcon: false,
      segments: [
        ButtonSegment(
          value: ThemePreference.system,
          label: Text(t.themeSystem),
          icon: const Icon(Icons.brightness_auto_outlined),
        ),
        ButtonSegment(
          value: ThemePreference.light,
          label: Text(t.themeLight),
          icon: const Icon(Icons.light_mode_outlined),
        ),
        ButtonSegment(
          value: ThemePreference.dark,
          label: Text(t.themeDark),
          icon: const Icon(Icons.dark_mode_outlined),
        ),
      ],
      selected: {theme},
      onSelectionChanged: (selection) {
        HapticFeedback.selectionClick();
        ref.read(appPreferencesProvider.notifier).setTheme(selection.single);
      },
    );
  }
}
