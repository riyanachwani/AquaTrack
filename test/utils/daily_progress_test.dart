import 'package:aquatrack/models/daily_total.dart';
import 'package:aquatrack/models/item.dart';
import 'package:aquatrack/utils/daily_progress.dart';
import 'package:flutter_test/flutter_test.dart';

Item drink(double ml, DateTime at) =>
    Item(time: '', image: '', ml: ml, loggedAt: at);

void main() {
  group('DailyProgress', () {
    test('percent is clamped and safe with a zero goal', () {
      expect(DailyProgress.percent(1000, 2000), 50);
      expect(DailyProgress.percent(2500, 2000), 100);
      expect(DailyProgress.percent(500, 0), 0);
      expect(DailyProgress.percent(0, 2000), 0);
    });

    test('remaining never goes below zero', () {
      expect(DailyProgress.remaining(1250, 2000), 750);
      expect(DailyProgress.remaining(2500, 2000), 0);
    });

    test('groupByDay fills empty days and keeps order', () {
      final now = DateTime(2026, 12, 13, 18);
      final totals = DailyProgress.groupByDay([
        drink(250, DateTime(2026, 12, 13, 9)),
        drink(500, DateTime(2026, 12, 13, 12)),
        drink(1000, DateTime(2026, 12, 11, 8)),
        drink(300, DateTime(2026, 12, 1, 8)), // outside the window
      ], now: now, days: 3);
      expect(totals.map((t) => t.day.day), [11, 12, 13]);
      expect(totals.map((t) => t.totalMl), [1000, 0, 750]);
      expect(totals.last.drinkCount, 2);
    });

    test('streak counts met days and skips an unfinished today', () {
      DailyTotal day(int d, double ml) =>
          DailyTotal(day: DateTime(2026, 12, d), totalMl: ml, drinkCount: 1);
      expect(
          DailyProgress.streak(
              [day(10, 2000), day(11, 2100), day(12, 2000), day(13, 500)],
              2000),
          3);
      expect(
          DailyProgress.streak(
              [day(11, 500), day(12, 2000), day(13, 2000)], 2000),
          2);
      expect(DailyProgress.streak([day(13, 100)], 2000), 0);
    });
  });
}
