import 'package:flutter_test/flutter_test.dart';
import 'package:spotshare/core/feedback/app_haptics.dart';

import '../../helpers/haptics.dart';

void main() {
  testWidgets('withTap et withSelection vibrent puis lancent l\'action', (
    tester,
  ) async {
    final haptics = recordHaptics(tester);
    var calls = 0;

    AppHaptics.withTap(() => calls++)!();
    AppHaptics.withSelection(() => calls++)!();

    expect(calls, 2);
    expect(haptics, [
      'HapticFeedbackType.lightImpact',
      'HapticFeedbackType.selectionClick',
    ]);
  });

  test('une action nulle reste nulle : le bouton est désactivé', () {
    expect(AppHaptics.withTap(null), isNull);
    expect(AppHaptics.withSelection(null), isNull);
  });
}
