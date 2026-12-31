import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:spotshare/core/theme/app_theme_impl.dart';
import 'package:spotshare/core/widgets/app_icon_button.dart';
import 'package:spotshare/core/widgets/app_top_bar.dart';

import '../../helpers/haptics.dart';

void main() {
  testWidgets(
    'le retour ferme la page et vibre ; absent sur la première page',
    (tester) async {
      final haptics = recordHaptics(tester);
      await tester.pumpWidget(
        MaterialApp(
          theme: lightTheme,
          home: const Scaffold(appBar: AppTopBar(title: 'Accueil')),
        ),
      );
      expect(find.byType(AppIconButton), findsNothing);

      tester
          .state<NavigatorState>(find.byType(Navigator))
          .push(
            MaterialPageRoute<void>(
              builder: (_) => const Scaffold(appBar: AppTopBar(title: 'Page')),
            ),
          )
          .ignore();
      await tester.pumpAndSettle();
      await tester.tap(find.byType(AppIconButton));
      await tester.pumpAndSettle();

      expect(find.text('Page'), findsNothing);
      expect(find.text('Accueil'), findsOneWidget);
      expect(haptics, ['HapticFeedbackType.lightImpact']);
    },
  );
}
