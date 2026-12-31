import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:spotshare/core/router/app_router.dart';
import 'package:spotshare/features/map/presentation/widgets/map_search_bar.dart';

import 'helpers/fake_auth_repository.dart';
import 'helpers/fake_spot_map.dart';
import 'helpers/pump_app.dart';

void main() {
  testWidgets('toucher la carte ferme le clavier et garde le texte', (
    tester,
  ) async {
    await pumpApp(tester, auth: FakeAuthRepository(FakeAuthRepository.user));
    await tester.pumpAndSettle();
    final search = find.descendant(
      of: find.byType(MapSearchBar),
      matching: find.byType(TextField),
    );
    await tester.enterText(search, 'café');
    await tester.pumpAndSettle();
    expect(tester.testTextInput.isVisible, isTrue);

    await tester.tapAt(tester.getCenter(find.byType(FakeSpotMap)));
    await tester.pumpAndSettle();

    expect(tester.testTextInput.isVisible, isFalse);
    expect(find.text('café'), findsOneWidget);
  });

  testWidgets('passer d’un champ à l’autre garde le clavier ouvert', (
    tester,
  ) async {
    final container = await pumpApp(
      tester,
      auth: FakeAuthRepository(FakeAuthRepository.user),
    );
    await tester.pumpAndSettle();
    container.read(routerProvider).go(AppRoutes.profileEdit);
    await tester.pumpAndSettle();

    await tester.tap(find.byType(TextField).first);
    await tester.pumpAndSettle();
    await tester.tap(find.byType(TextField).last);
    await tester.pumpAndSettle();

    expect(tester.testTextInput.isVisible, isTrue);
  });
}
