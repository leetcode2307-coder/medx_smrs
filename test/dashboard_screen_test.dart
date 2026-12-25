import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:medx/screens/dashboard_screen.dart';
import 'package:medx/theme/app_theme.dart';

void main() {
  for (final size in const [Size(320, 640), Size(390, 844), Size(720, 800)]) {
    testWidgets(
        'DashboardBody renders clean donut legend without overflow at ${size.width.toInt()}x${size.height.toInt()}',
        (tester) async {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light(useGoogleFonts: false),
          darkTheme: AppTheme.dark(useGoogleFonts: false),
          themeMode: ThemeMode.light,
          home: Scaffold(
            body: DashboardBody(
              data: {
                'taken': 89,
                'missed': 2,
                'streak': 1,
                'risk': 'Low',
                'insight': 'Excellent adherence! Keep it up.',
                'heatmap': <DateTime, int>{},
              },
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(find.text('98%'), findsOneWidget);
      expect(find.text('adherence'), findsOneWidget);
      expect(find.text('91 doses'), findsOneWidget);
      expect(find.text('97.8%'), findsOneWidget);
      expect(find.text('2.2%'), findsOneWidget);
      expect(find.text('Risk Level: Low'), findsOneWidget);

      final pie = tester.widget<PieChart>(find.byType(PieChart));
      for (final section in pie.data.sections) {
        expect(section.showTitle, isFalse);
      }
    });
  }

  testWidgets('DashboardBody handles zero logs cleanly in dark mode',
      (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(useGoogleFonts: false),
        darkTheme: AppTheme.dark(useGoogleFonts: false),
        themeMode: ThemeMode.dark,
        home: const Scaffold(
          body: DashboardBody(
            data: {'taken': 0, 'missed': 0, 'streak': 0, 'risk': 'High'},
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.text('—'), findsOneWidget);
    expect(find.text('No logs yet'), findsOneWidget);
  });
}
