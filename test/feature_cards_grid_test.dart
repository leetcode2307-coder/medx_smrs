import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:medx/widgets/feature_cards_grid.dart';

class _GridHarness extends StatefulWidget {
  const _GridHarness();

  @override
  State<_GridHarness> createState() => _GridHarnessState();
}

class _GridHarnessState extends State<_GridHarness>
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
  const viewports = <({String label, Size size, double textScale})>[
    (label: 'tiny phone 320px', size: Size(320, 640), textScale: 1.0),
    (label: 'tiny phone 320px large text', size: Size(320, 640), textScale: 1.3),
    (label: 'compact phone 360px', size: Size(360, 740), textScale: 1.0),
    (label: 'standard phone 390px', size: Size(390, 844), textScale: 1.0),
    (label: 'tablet 768px', size: Size(768, 1024), textScale: 1.0),
    (label: 'desktop 1280px', size: Size(1280, 800), textScale: 1.0),
  ];

  for (final vp in viewports) {
    testWidgets('FeatureCardsGrid renders 2x2 without overflow on ${vp.label}',
        (tester) async {
      tester.view.physicalSize = vp.size;
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        MaterialApp(
          home: MediaQuery(
            data: MediaQueryData(
              size: vp.size,
              textScaler: TextScaler.linear(vp.textScale),
            ),
            child: const _GridHarness(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);

      // All 4 titles and full descriptions are present without hiding text
      expect(find.text('Smart Alerts'), findsOneWidget);
      expect(find.text('Track Pills'), findsOneWidget);
      expect(find.text('Health Insights'), findsOneWidget);
      expect(find.text('Stay Healthy'), findsOneWidget);
      expect(find.text('Manage pill times'), findsOneWidget);

      // Preserve 2x2 layout: cards 0 & 1 share a row, cards 2 & 3 share a row
      final c0 = tester.getRect(find.ancestor(
        of: find.text('Smart Alerts'),
        matching: find.byType(Container),
      ).first);
      final c1 = tester.getRect(find.ancestor(
        of: find.text('Track Pills'),
        matching: find.byType(Container),
      ).first);
      final c2 = tester.getRect(find.ancestor(
        of: find.text('Health Insights'),
        matching: find.byType(Container),
      ).first);
      final c3 = tester.getRect(find.ancestor(
        of: find.text('Stay Healthy'),
        matching: find.byType(Container),
      ).first);

      expect(c0.top, closeTo(c1.top, 0.5));
      expect(c0.height, closeTo(c1.height, 0.5));
      expect(c1.left, greaterThan(c0.right));

      expect(c2.top, closeTo(c3.top, 0.5));
      expect(c2.height, closeTo(c3.height, 0.5));
      expect(c3.left, greaterThan(c2.right));
      expect(c2.top, greaterThan(c0.bottom));
    });
  }
}
