import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:spotshare/core/theme/app_theme.dart';
import 'package:spotshare/core/widgets/app_button.dart';
import 'package:spotshare/core/widgets/app_top_bar.dart';
import 'package:spotshare/features/auth/presentation/providers/auth_providers.dart';
import 'package:spotshare/features/settings/presentation/providers/settings_providers.dart';
import 'package:spotshare/features/settings/presentation/widgets/crash_test_button.dart';
import 'package:spotshare/features/settings/presentation/widgets/language_selector.dart';
import 'package:spotshare/features/settings/presentation/widgets/map_download_selector.dart';
import 'package:spotshare/features/settings/presentation/widgets/photo_download_selector.dart';
import 'package:spotshare/features/settings/presentation/widgets/settings_section.dart';
import 'package:spotshare/features/settings/presentation/widgets/theme_selector.dart';
import 'package:spotshare/i18n/strings.g.dart';

// Thème, langue, téléchargements et déconnexion. Les choix sont gardés sur le téléphone.
class SettingsPage extends ConsumerWidget {
  const SettingsPage({this.mapZones, super.key});

  // Zones de carte téléchargées : elles viennent de la feature map, par le routeur.
  final Widget? mapZones;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.t;
    final spacing = context.appTheme.spacing;
    return Scaffold(
      appBar: AppTopBar(title: t.settings.title),
      body: SafeArea(
        child: ListView(
          padding: EdgeInsets.all(spacing.spacingL),
          children: [
            SettingsSection(
              title: t.settings.theme,
              child: const ThemeSelector(),
            ),
            SettingsSection(
              title: t.settings.language,
              child: const LanguageSelector(),
            ),
            SettingsSection(
              title: t.settings.photoDownload,
              hint: t.settings.photoDownloadHint,
              child: const PhotoDownloadSelector(),
            ),
            SettingsSection(
              title: t.settings.mapDownload,
              hint: t.settings.mapDownloadHint,
              child: const MapDownloadSelector(),
            ),
            if (mapZones case final mapZones?)
              SettingsSection(title: t.settings.mapZones, child: mapZones),
            SettingsSection(
              title: t.settings.account,
              child: AppButton(
                label: t.profile.signOut,
                variant: AppButtonVariant.outlined,
                // Le routeur renvoie à l'accueil une fois déconnecté.
                onPressed: () => ref.read(signOutProvider)(),
              ),
            ),
            if (ref.watch(showDebugToolsProvider))
              SettingsSection(
                title: t.settings.debug,
                child: const CrashTestButton(),
              ),
          ],
        ),
      ),
    );
  }
}
