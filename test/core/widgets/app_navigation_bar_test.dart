import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:spotshare/core/theme/app_theme_impl.dart';
import 'package:spotshare/core/widgets/app_navigation_bar.dart';
import 'package:spotshare/core/widgets/app_navigation_destination.dart';

import '../../helpers/haptics.dart';

void main() {
  testWidgets('toucher une destination la transmet avec un retour haptique', (
    tester,
  ) async {
    final haptics = recordHaptics(tester);
    final selected = <int>[];
    await tester.pumpWidget(
      MaterialApp(
        theme: lightTheme,
        home: Scaffold(
          body: AppNavigationBar(
            selectedIndex: 0,
            destinations: const [
              AppNavigationDestination(
                icon: Icons.map_outlined,
                label: 'Carte',
              ),
              AppNavigationDestination(
                icon: Icons.add,
                label: 'Ajouter',
                isPrimary: true,
              ),
            ],
            onSelected: selected.add,
          ),
        ),
      ),
    );

    await tester.tap(find.byTooltip('Ajouter'));

    expect(selected, [1]);
    expect(haptics, ['HapticFeedbackType.selectionClick']);
  });

  testWidgets('cinq destinations tiennent dans un écran de 320 px', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(320, 640));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(
      MaterialApp(
        theme: lightTheme,
        home: Scaffold(
          body: Center(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: AppNavigationBar(
                selectedIndex: 3,
                destinations: const [
                  AppNavigationDestination(
                    icon: Icons.map_outlined,
                    label: 'Carte',
                  ),
                  AppNavigationDestination(
                    icon: Icons.smart_display_outlined,
                    label: 'Flux',
                  ),
                  AppNavigationDestination(
                    icon: Icons.add,
                    label: 'Ajouter',
                    isPrimary: true,
                  ),
                  AppNavigationDestination(
                    icon: Icons.favorite_outline_rounded,
                    label: 'Favoris',
                  ),
                  AppNavigationDestination(
                    icon: Icons.person_outline,
                    label: 'Profil',
                  ),
                ],
                onSelected: (_) {},
              ),
            ),
          ),
        ),
      ),
    );

    expect(tester.takeException(), isNull);
    expect(find.text('Favoris'), findsOneWidget);
  });
}
