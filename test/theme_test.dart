import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:medx/auth/ui/login_screen.dart';
import 'package:medx/auth/ui/signup_screen.dart';
import 'package:medx/onboarding/onboarding_screen.dart';
import 'package:medx/screens/about_screen.dart';
import 'package:medx/theme/app_theme.dart';
import 'package:medx/theme/theme_controller.dart';
import 'package:medx/widgets/appearance_sheet.dart';
import 'package:medx/widgets/feature_cards_grid.dart';
import 'package:shared_preferences/shared_preferences.dart';

double _contrastRatio(Color a, Color b) {
  final la = a.computeLuminance();
  final lb = b.computeLuminance();
  final lighter = math.max(la, lb);
  final darker = math.min(la, lb);
  return (lighter + 0.05) / (darker + 0.05);
}

class _DarkGridHarness extends StatefulWidget {
  const _DarkGridHarness();

  @override
  State<_DarkGridHarness> createState() => _DarkGridHarnessState();
}

class _DarkGridHarnessState extends State<_DarkGridHarness>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 100),
    value: 1.0,
  );

  static const _cards = [
    FeatureCardItem(
      icon: Icons.alarm,
      title: 'Smart Alerts',
      desc: 'Never miss a dose',
      color: Colors.blue,
    ),
    FeatureCardItem(
      icon: Icons.medication,
      title: 'Track Pills',
      desc: 'Manage pill times',
      color: Colors.orange,
    ),
    FeatureCardItem(
      icon: Icons.insights,
      title: 'Health Insights',
      desc: 'See daily progress',
      color: Colors.green,
    ),
    FeatureCardItem(
      icon: Icons.favorite,
      title: 'Stay Healthy',
      desc: 'Build daily habits',
      color: Colors.purple,
    ),
  ];

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('MedX')),
      body: SingleChildScrollView(
        child: FeatureCardsGrid(
          cards: _cards,
          animationController: _controller,
        ),
      ),
    );
  }
}

void main() {
  test('AppTheme.dark meets WCAG AA 4.5:1 contrast ratios', () {
    final dark = AppTheme.dark(useGoogleFonts: false);
    final scheme = dark.colorScheme;

    expect(dark.brightness, Brightness.dark);
    expect(_contrastRatio(scheme.onSurface, scheme.surface), greaterThanOrEqualTo(4.5));
    expect(_contrastRatio(scheme.onSurface, scheme.surfaceContainer), greaterThanOrEqualTo(4.5));
    expect(_contrastRatio(scheme.onSurfaceVariant, scheme.surface), greaterThanOrEqualTo(4.5));
    expect(_contrastRatio(scheme.onSurfaceVariant, scheme.surfaceContainer), greaterThanOrEqualTo(4.5));
    expect(_contrastRatio(AppTheme.darkHintText, AppTheme.darkInput), greaterThanOrEqualTo(4.5));
    expect(_contrastRatio(scheme.primary, scheme.surface), greaterThanOrEqualTo(4.5));
    expect(_contrastRatio(Colors.white, AppTheme.darkButtonFill), greaterThanOrEqualTo(4.5));
    expect(_contrastRatio(scheme.onPrimaryContainer, scheme.primaryContainer), greaterThanOrEqualTo(4.5));
  });

  test('ThemeController loads and persists light, dark, and system modes',
      () async {
    SharedPreferences.setMockInitialValues({});
    final controller = ThemeController();

    await controller.load();
    expect(controller.value, ThemeMode.system);

    await controller.setThemeMode(ThemeMode.dark);
    expect(controller.value, ThemeMode.dark);

    final reloadedDark = ThemeController();
    await reloadedDark.load();
    expect(reloadedDark.value, ThemeMode.dark);

    await reloadedDark.setThemeMode(ThemeMode.light);
    expect(reloadedDark.value, ThemeMode.light);

    final reloadedLight = ThemeController();
    await reloadedLight.load();
    expect(reloadedLight.value, ThemeMode.light);

    await reloadedLight.setThemeMode(ThemeMode.system);
    final reloadedSystem = ThemeController();
    await reloadedSystem.load();
    expect(reloadedSystem.value, ThemeMode.system);
  });

  testWidgets('AppearanceSheet switches between Dark, Light, and System',
      (tester) async {
    SharedPreferences.setMockInitialValues({});
    final controller = ThemeController(initialMode: ThemeMode.light);

    tester.view.physicalSize = const Size(360, 740);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      ValueListenableBuilder<ThemeMode>(
        valueListenable: controller,
        builder: (_, mode, __) => MaterialApp(
          theme: AppTheme.light(useGoogleFonts: false),
          darkTheme: AppTheme.dark(useGoogleFonts: false),
          themeMode: mode,
          home: Scaffold(body: AppearanceSheet(controller: controller)),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Appearance'), findsOneWidget);
    expect(find.text('Dark mode'), findsOneWidget);
    expect(find.text('Always uses dark mode.'), findsOneWidget);
    expect(find.text('Light mode'), findsOneWidget);
    expect(find.text('Always uses light mode.'), findsOneWidget);
    expect(find.text('System'), findsOneWidget);
    expect(find.text("Uses your device's settings."), findsOneWidget);
    expect(find.byIcon(Icons.check_circle_outline_rounded), findsOneWidget);
    expect(tester.takeException(), isNull);

    await tester.tap(find.text('Dark mode'));
    await tester.pumpAndSettle();
    expect(controller.value, ThemeMode.dark);
    expect(tester.takeException(), isNull);

    await tester.tap(find.text('System'));
    await tester.pumpAndSettle();
    expect(controller.value, ThemeMode.system);
    expect(tester.takeException(), isNull);
  });

  final screens = <String, Widget>{
    'FeatureCardsGrid': const _DarkGridHarness(),
    'LoginScreen': const LoginScreen(),
    'SignupScreen': const SignupScreen(),
    'OnboardingScreen': const OnboardingScreen(),
    'AboutScreen': const AboutScreen(),
  };

  for (final entry in screens.entries) {
    testWidgets('${entry.key} renders cleanly in dark theme on 360x740',
        (tester) async {
      tester.view.physicalSize = const Size(360, 740);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light(useGoogleFonts: false),
          darkTheme: AppTheme.dark(useGoogleFonts: false),
          themeMode: ThemeMode.dark,
          home: entry.value,
        ),
      );
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
    });
  }
}
