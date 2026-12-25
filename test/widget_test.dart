import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:medx/main.dart';
import 'package:medx/theme/app_theme.dart';

void main() {
  testWidgets('SplashScreen displays loading indicator in light and dark themes',
      (WidgetTester tester) async {
    for (final mode in [ThemeMode.light, ThemeMode.dark]) {
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light(useGoogleFonts: false),
          darkTheme: AppTheme.dark(useGoogleFonts: false),
          themeMode: mode,
          home: const SplashScreen(),
        ),
      );

      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      expect(tester.takeException(), isNull);
    }
  });
}
