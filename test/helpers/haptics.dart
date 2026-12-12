import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

List<String?> recordHaptics(WidgetTester tester) {
  final messenger = tester.binding.defaultBinaryMessenger;
  final calls = <String?>[];
  messenger.setMockMethodCallHandler(SystemChannels.platform, (call) async {
    if (call.method == 'HapticFeedback.vibrate') {
      calls.add(call.arguments as String?);
    }
    return null;
  });
  addTearDown(
    () => messenger.setMockMethodCallHandler(SystemChannels.platform, null),
  );
  return calls;
}
