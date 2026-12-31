import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:spotshare/core/router/app_router.dart';
import 'package:spotshare/core/theme/app_theme_impl.dart';
import 'package:spotshare/features/map/presentation/widgets/app_splash.dart';
import 'package:spotshare/features/settings/presentation/apply_language.dart';
import 'package:spotshare/features/settings/presentation/providers/settings_providers.dart';
import 'package:spotshare/features/spot/presentation/providers/spot_covers_preload_provider.dart';
import 'package:spotshare/features/spot_editor/presentation/providers/pending_spot_providers.dart';
import 'package:spotshare/i18n/strings.g.dart';

class SpotShareApp extends ConsumerWidget {
  const SpotShareApp({this.showSplash = true, super.key});

  final bool showSplash;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Garde la synchronisation en vie tant que l'app tourne : les spots créés hors ligne partent au retour du réseau.
    ref.listen(pendingSpotsSyncProvider, (_, _) {});
    // De même pour les photos des spots, téléchargées à l'avance selon les Réglages.
    ref.listen(spotCoversPreloadProvider, (_, _) {});
    return MaterialApp.router(
      routerConfig: ref.watch(routerProvider),
      onGenerateTitle: (context) => context.t.app.title,
      debugShowCheckedModeBanner: false,
      builder: showSplash ? (_, child) => AppSplash(child: child!) : null,
      actions: {
        ...WidgetsApp.defaultActions,
        // Toucher hors d'un champ ferme le clavier, partout : par défaut Flutter ne le fait pas sur mobile.
        // Un GestureDetector à la racine ne verrait pas les touches prises par la carte ou un bouton.
        EditableTextTapOutsideIntent:
            CallbackAction<EditableTextTapOutsideIntent>(
              onInvoke: (intent) => intent.focusNode.unfocus(),
            ),
      },
      locale: TranslationProvider.of(context).flutterLocale,
      supportedLocales: AppLocaleUtils.supportedLocales,
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      theme: lightTheme,
      darkTheme: darkTheme,
      themeMode: ref
          .watch(appPreferencesProvider.select((p) => p.theme))
          .themeMode,
    );
  }
}
