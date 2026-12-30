import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:spotshare/core/theme/app_theme_impl.dart';
import 'package:spotshare/core/widgets/confirm_dialog.dart';

import '../../helpers/haptics.dart';

void main() {
  for (final (button, expected) in [('Annuler', false), ('Supprimer', true)]) {
    testWidgets('« $button » vibre et répond $expected', (tester) async {
      final haptics = recordHaptics(tester);
      bool? answer;
      await tester.pumpWidget(
        MaterialApp(
          theme: lightTheme,
          home: Builder(
            builder: (context) => TextButton(
              onPressed: () async => answer = await showConfirmDialog(
                context,
                title: 'Titre',
                message: 'Message',
                cancelLabel: 'Annuler',
                confirmLabel: 'Supprimer',
              ),
              child: const Text('open'),
            ),
          ),
        ),
      );
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();

      await tester.tap(find.text(button));
      await tester.pumpAndSettle();

      expect(answer, expected);
      expect(haptics, ['HapticFeedbackType.lightImpact']);
    });
  }
}
