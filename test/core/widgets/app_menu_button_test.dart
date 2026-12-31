import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:spotshare/core/theme/app_theme_impl.dart';
import 'package:spotshare/core/widgets/app_menu_button.dart';
import 'package:spotshare/core/widgets/app_menu_option.dart';

import '../../helpers/haptics.dart';

void main() {
  testWidgets('coche le choix en cours, vibre, ignore une option désactivée', (
    tester,
  ) async {
    final haptics = recordHaptics(tester);
    final chosen = <String>[];
    await tester.pumpWidget(
      MaterialApp(
        theme: lightTheme,
        home: Scaffold(
          body: AppMenuButton<String>(
            tooltip: 'Menu',
            icon: const Icon(Icons.more_vert),
            selected: 'a',
            onSelected: chosen.add,
            options: const [
              AppMenuOption(value: 'a', label: 'Un'),
              AppMenuOption(value: 'b', label: 'Deux'),
              AppMenuOption(value: 'c', label: 'Trois', enabled: false),
            ],
          ),
        ),
      ),
    );

    await tester.tap(find.byTooltip('Menu'));
    await tester.pumpAndSettle();
    expect(find.byIcon(Icons.check_rounded), findsOneWidget);

    await tester.tap(find.text('Trois'));
    await tester.pumpAndSettle();
    expect(chosen, isEmpty);

    await tester.tap(find.text('Deux'));
    await tester.pumpAndSettle();
    expect(chosen, ['b']);
    expect(find.text('Deux'), findsNothing);
    expect(haptics, [
      'HapticFeedbackType.lightImpact',
      'HapticFeedbackType.selectionClick',
    ]);
  });
}
