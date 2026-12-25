import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:medx/theme/app_theme.dart';
import 'package:medx/widgets/medicine_card.dart';

void main() {
  group('Schedule helpers', () {
    test('parseScheduleTime handles valid and invalid strings', () {
      expect(parseScheduleTime('9:05'), const TimeOfDay(hour: 9, minute: 5));
      expect(parseScheduleTime('21:30'), const TimeOfDay(hour: 21, minute: 30));
      expect(parseScheduleTime('25:00'), isNull);
      expect(parseScheduleTime('bad'), isNull);
    });

    test('sortedUniqueTimes deduplicates and sorts chronologically', () {
      final result = sortedUniqueTimes(['21:30', '8:00', '9:05', '8:00']);
      expect(result, const [
        TimeOfDay(hour: 8, minute: 0),
        TimeOfDay(hour: 9, minute: 5),
        TimeOfDay(hour: 21, minute: 30),
      ]);
    });

    test('formatScheduleFrequency formats daily, specific days, and interval',
        () {
      expect(formatScheduleFrequency({'frequencyType': 'daily'}), 'Daily');
      expect(
        formatScheduleFrequency({
          'frequencyType': 'specific_days',
          'daysOfWeek': [4, 0, 2],
        }),
        'Mon, Wed, Fri',
      );
      expect(
        formatScheduleFrequency({
          'frequencyType': 'interval',
          'intervalHours': 8,
        }),
        'Every 8 hours',
      );
    });

    test('latestScheduleFromMaps picks newest createdAt timestamp', () {
      final picked = latestScheduleFromMaps([
        {
          'times': ['8:00'],
          'createdAt': Timestamp.fromMillisecondsSinceEpoch(1000),
        },
        {
          'times': ['21:00'],
          'createdAt': Timestamp.fromMillisecondsSinceEpoch(5000),
        },
      ]);
      expect(picked?['times'], ['21:00']);
    });
  });

  testWidgets('MedicineCard opens timings sheet from vertical three dots',
      (tester) async {
    bool edited = false;
    bool deleted = false;

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(useGoogleFonts: false),
        darkTheme: AppTheme.dark(useGoogleFonts: false),
        themeMode: ThemeMode.dark,
        home: Scaffold(
          body: Padding(
            padding: const EdgeInsets.all(16),
            child: MedicineCard(
              medicineId: 'med-1',
              data: const {
                'name': 'citizen',
                'type': 'Tablet',
                'dosage': '1',
              },
              schedulesOverride: [
                {
                  'frequencyType': 'specific_days',
                  'daysOfWeek': [0, 2, 4],
                  'times': ['21:30', '9:00'],
                  'reminderEnabled': true,
                  'createdAt': Timestamp.fromMillisecondsSinceEpoch(2000),
                },
              ],
              onEdit: () => edited = true,
              onDelete: () async => deleted = true,
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('citizen'), findsOneWidget);
    expect(find.text('Tablet'), findsOneWidget);
    expect(find.text('1'), findsOneWidget);
    expect(tester.takeException(), isNull);

    await tester.tap(find.byIcon(Icons.more_vert_rounded));
    await tester.pumpAndSettle();

    expect(find.text('Reminder timings'), findsOneWidget);
    expect(find.text('Mon, Wed, Fri'), findsOneWidget);
    expect(find.text('On'), findsOneWidget);
    expect(find.text('9:00 AM'), findsOneWidget);
    expect(find.text('9:30 PM'), findsOneWidget);
    expect(find.text('Edit medicine'), findsOneWidget);
    expect(find.text('Delete medicine'), findsOneWidget);
    expect(tester.takeException(), isNull);

    await tester.tap(find.text('Edit medicine'));
    await tester.pumpAndSettle();
    expect(edited, isTrue);

    await tester.tap(find.byIcon(Icons.more_vert_rounded));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Delete medicine'));
    await tester.pumpAndSettle();
    expect(deleted, isTrue);
  });
}
