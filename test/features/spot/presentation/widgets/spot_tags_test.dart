import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:spotshare/core/theme/app_theme_impl.dart';
import 'package:spotshare/features/spot/presentation/widgets/spot_tags.dart';

void main() {
  testWidgets('deux tags courts tiennent sur la même ligne', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: lightTheme,
        home: const Scaffold(body: SpotTags(tags: ['bio', 'marché'])),
      ),
    );

    expect(
      tester.getCenter(find.text('#bio')).dy,
      tester.getCenter(find.text('#marché')).dy,
    );
  });
}
