import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:gif_make3/lang/lang.dart';
import 'package:gif_make3/main.dart';

void main() {
  testWidgets('App launches main shell', (WidgetTester tester) async {
    await tester.pumpWidget(
      const GifMakeApp(
        showOnboarding: false,
        initialThemeMode: ThemeMode.system,
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text(Lang.tabHome), findsOneWidget);
  });
}
