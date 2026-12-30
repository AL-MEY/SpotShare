import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:spotshare/core/theme/app_theme_impl.dart';
import 'package:spotshare/features/spot/domain/entities/spot_category.dart';
import 'package:spotshare/features/spot_editor/presentation/widgets/category_tile.dart';
import 'package:spotshare/i18n/strings.g.dart';

import '../../../../helpers/haptics.dart';

void main() {
  testWidgets('choisir une catégorie vibre comme les autres choix', (
    tester,
  ) async {
    final haptics = recordHaptics(tester);
    var taps = 0;
    await tester.pumpWidget(
      TranslationProvider(
        child: MaterialApp(
          theme: lightTheme,
          home: Scaffold(
            body: CategoryTile(
              category: SpotCategory.cafe,
              selected: false,
              onTap: () => taps++,
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.byType(CategoryTile));

    expect(taps, 1);
    expect(haptics, ['HapticFeedbackType.selectionClick']);
  });
}
