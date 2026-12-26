import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:spotshare/core/widgets/offline_banner.dart';

import '../../helpers/fake_auth_repository.dart';
import '../../helpers/fake_connectivity.dart';
import '../../helpers/pump_app.dart';

void main() {
  testWidgets('la carte, le feed et le profil préviennent hors ligne', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(400, 900));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final connectivity = FakeConnectivity();
    await pumpApp(
      tester,
      auth: FakeAuthRepository(FakeAuthRepository.user),
      connectivity: connectivity,
    );
    await tester.pumpAndSettle();
    expect(find.byType(OfflineBanner), findsNothing);

    connectivity.setOnline(false);
    await tester.pumpAndSettle();
    expect(find.text('Hors ligne'), findsOneWidget);

    for (final tab in ['Flux', 'Profil']) {
      await tester.tap(find.byTooltip(tab));
      await tester.pumpAndSettle();
      expect(find.text('Hors ligne'), findsOneWidget, reason: tab);
    }

    connectivity.setOnline(true);
    await tester.pumpAndSettle();
    expect(find.byType(OfflineBanner), findsNothing);
  });
}
