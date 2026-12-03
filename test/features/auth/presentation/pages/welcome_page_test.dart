import 'package:flutter_test/flutter_test.dart';
import 'package:spotshare/features/auth/presentation/pages/email_page.dart';

import '../../../../helpers/pump_app.dart';

void main() {
  testWidgets('Commencer ouvre la saisie de l’e-mail', (tester) async {
    await pumpApp(tester);

    await tester.tap(find.text('Commencer'));
    await tester.pumpAndSettle();

    expect(find.byType(EmailPage), findsOneWidget);
  });
}
