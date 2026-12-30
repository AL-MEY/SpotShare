import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:spotshare/core/theme/app_theme_impl.dart';
import 'package:spotshare/core/widgets/notice_pill.dart';

import '../../helpers/haptics.dart';

Future<void> _pump(
  WidgetTester tester,
  ThemeData theme, {
  VoidCallback? onTap,
}) {
  return tester.pumpWidget(
    MaterialApp(
      theme: theme,
      home: Scaffold(
        body: NoticePill(
          icon: Icons.wifi_off,
          label: 'Hors ligne',
          onTap: onTap,
        ),
      ),
    ),
  );
}

void main() {
  for (final (name, theme) in [('clair', lightTheme), ('sombre', darkTheme)]) {
    testWidgets('se détache du fond de la page en thème $name', (tester) async {
      await _pump(tester, theme);

      final pill = tester.widget<Material>(
        find.descendant(
          of: find.byType(NoticePill),
          matching: find.byType(Material),
        ),
      );
      expect(pill.color, isNot(theme.scaffoldBackgroundColor));
    });
  }

  testWidgets('vibre au toucher seulement si elle a une action', (
    tester,
  ) async {
    final haptics = recordHaptics(tester);
    await _pump(tester, lightTheme);
    await tester.tap(find.byType(NoticePill));
    expect(haptics, isEmpty);

    var taps = 0;
    await _pump(tester, lightTheme, onTap: () => taps++);
    await tester.tap(find.byType(NoticePill));
    expect(taps, 1);
    expect(haptics, ['HapticFeedbackType.lightImpact']);
  });
}
