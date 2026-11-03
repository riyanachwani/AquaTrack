import 'package:aquatrack/utils/reminder_planner.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('ReminderPlanner', () {
    test('parses valid times only', () {
      expect(ReminderPlanner.parseTime('06:30'), 390);
      expect(ReminderPlanner.parseTime('24:00'), isNull);
      expect(ReminderPlanner.parseTime('Not set'), isNull);
    });

    test('spreads the goal from wake-up until an hour before bed', () {
      final plan = ReminderPlanner.plan(
          wakeUpTime: '07:00',
          bedtime: '22:00',
          intervalMinutes: 120,
          targetMl: 2000);
      expect(plan.map((s) => s.label), [
        '7:00 AM',
        '9:00 AM',
        '11:00 AM',
        '1:00 PM',
        '3:00 PM',
        '5:00 PM',
        '7:00 PM',
        '9:00 PM'
      ]);
      expect(plan.first.ml, 250);
    });

    test('handles a bedtime after midnight', () {
      final plan = ReminderPlanner.plan(
          wakeUpTime: '10:00',
          bedtime: '01:00',
          intervalMinutes: 180,
          targetMl: 1800);
      expect(plan.last.label, '10:00 PM');
      expect(plan.length, 5);
    });

    test('returns nothing for invalid input', () {
      expect(
          ReminderPlanner.plan(
              wakeUpTime: 'x',
              bedtime: '22:00',
              intervalMinutes: 60,
              targetMl: 2000),
          isEmpty);
    });

    test('next finds the upcoming drink', () {
      final plan = ReminderPlanner.plan(
          wakeUpTime: '07:00',
          bedtime: '22:00',
          intervalMinutes: 120,
          targetMl: 2000);
      expect(ReminderPlanner.next(plan, DateTime(2026, 12, 13, 10, 15))?.label,
          '11:00 AM');
      expect(
          ReminderPlanner.next(plan, DateTime(2026, 12, 13, 21, 30)), isNull);
    });

    test('expectedBy adds up the drinks whose time has come', () {
      final plan = ReminderPlanner.plan(
          wakeUpTime: '07:00',
          bedtime: '22:00',
          intervalMinutes: 120,
          targetMl: 2000);
      final perSip = plan.first.ml;
      expect(ReminderPlanner.expectedBy(plan, DateTime(2026, 12, 13, 6, 0)), 0);
      // 7:00, 9:00 and 11:00 have passed.
      expect(ReminderPlanner.expectedBy(plan, DateTime(2026, 12, 13, 11, 0)),
          perSip * 3);
    });
  });
}
