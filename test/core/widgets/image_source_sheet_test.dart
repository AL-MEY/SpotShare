import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image_picker/image_picker.dart';
import 'package:spotshare/core/theme/app_theme_impl.dart';
import 'package:spotshare/core/widgets/image_source_sheet.dart';
import 'package:spotshare/i18n/strings.g.dart';

import '../../helpers/haptics.dart';

void main() {
  testWidgets('renvoie la source choisie, avec une vibration', (tester) async {
    final haptics = recordHaptics(tester);
    ImageSource? source;
    await tester.pumpWidget(
      TranslationProvider(
        child: MaterialApp(
          theme: lightTheme,
          home: Builder(
            builder: (context) => TextButton(
              onPressed: () async =>
                  source = await showImageSourceSheet(context),
              child: const Text('open'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    expect(
      tester.widget<BottomSheet>(find.byType(BottomSheet)).showDragHandle,
      isTrue,
    );

    await tester.tap(find.byIcon(Icons.photo_library_outlined));
    await tester.pumpAndSettle();

    expect(source, ImageSource.gallery);
    expect(haptics, ['HapticFeedbackType.selectionClick']);
  });
}
