import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:spotshare/features/settings/presentation/pages/settings_page.dart';
import 'package:spotshare/features/settings/presentation/providers/settings_providers.dart';
import 'package:spotshare/features/settings/presentation/widgets/crash_test_button.dart';

import '../../../../helpers/pump_app.dart';

void main() {
  Future<void> openSettings(WidgetTester tester, {bool? debugTools}) async {
    await pumpApp(
      tester,
      overrides: [
        if (debugTools != null)
          showDebugToolsProvider.overrideWithValue(debugTools),
      ],
    );
    await tester.pumpAndSettle();
    final navigator = tester.state<NavigatorState>(
      find.byType(Navigator).first,
    );
    navigator.push(
      MaterialPageRoute<void>(builder: (_) => const SettingsPage()),
    );
    await tester.pumpAndSettle();
  }

  testWidgets("cache le bouton d'erreur de test par défaut", (tester) async {
    await openSettings(tester);

    expect(find.byType(SettingsPage), findsOneWidget);
    expect(find.byType(CrashTestButton), findsNothing);
  });

  testWidgets("lève une erreur et prévient l'utilisateur", (tester) async {
    await openSettings(tester, debugTools: true);

    await tester.scrollUntilVisible(find.byType(CrashTestButton), 100);
    await tester.tap(find.byType(CrashTestButton));
    await tester.pump();

    expect(tester.takeException(), isA<StateError>());
    expect(find.byType(SnackBar), findsOneWidget);
  });
}
