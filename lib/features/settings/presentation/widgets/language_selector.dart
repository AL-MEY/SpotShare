import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:spotshare/features/settings/domain/entities/app_preferences.dart';
import 'package:spotshare/features/settings/presentation/providers/settings_providers.dart';
import 'package:spotshare/i18n/strings.g.dart';

// Système / Français / English : tous les textes changent tout de suite.
class LanguageSelector extends ConsumerWidget {
  const LanguageSelector({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.t.settings;
    final language = ref.watch(
      appPreferencesProvider.select((p) => p.language),
    );
    return SegmentedButton<LanguagePreference>(
      showSelectedIcon: false,
      segments: [
        ButtonSegment(
          value: LanguagePreference.system,
          label: Text(t.languageSystem),
        ),
        ButtonSegment(
          value: LanguagePreference.french,
          label: Text(t.languageFrench),
        ),
        ButtonSegment(
          value: LanguagePreference.english,
          label: Text(t.languageEnglish),
        ),
      ],
      selected: {language},
      onSelectionChanged: (selection) {
        HapticFeedback.selectionClick();
        ref.read(appPreferencesProvider.notifier).setLanguage(selection.single);
      },
    );
  }
}
