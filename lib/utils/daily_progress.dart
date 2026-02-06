import 'package:aquatrack/models/daily_total.dart';
import 'package:aquatrack/models/item.dart';

/// Pure helpers for the numbers on the home and history screens.
class DailyProgress {
  const DailyProgress._();

  /// Share of the goal reached, as a whole percentage from 0 to 100.
  static int percent(num current, num target) {
    if (target <= 0 || current <= 0) return 0;
    final value = (current / target * 100).floor();
    return value.clamp(0, 100);
  }

  /// Millilitres still to drink today, never below zero.
  static int remaining(num current, num target) {
    final left = (target - current).round();
    return left < 0 ? 0 : left;
  }

  static double total(Iterable<Item> items) =>
      items.fold(0.0, (sum, item) => sum + item.ml);

  static DateTime startOfDay(DateTime time) =>
      DateTime(time.year, time.month, time.day);

  static bool isSameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  /// Groups drinks by calendar day for the last [days] days, oldest first.
  /// Days with nothing logged are included with a total of 0, so a chart
  /// always has one bar per day.
  static List<DailyTotal> groupByDay(Iterable<Item> items,
      {required DateTime now, int days = 7}) {
    final today = startOfDay(now);
    final result = <DailyTotal>[];
    for (var offset = days - 1; offset >= 0; offset--) {
      final day = DateTime(today.year, today.month, today.day - offset);
      final dayItems = items.where(
          (item) => item.loggedAt != null && isSameDay(item.loggedAt!, day));
      result.add(DailyTotal(
        day: day,
        totalMl: total(dayItems),
        drinkCount: dayItems.length,
      ));
    }
    return result;
  }

  /// Number of consecutive days, ending today or yesterday, on which the
  /// goal was reached.
  static int streak(List<DailyTotal> totals, double target) {
    if (totals.isEmpty || target <= 0) return 0;
    var count = 0;
    var index = totals.length - 1;
    // Today still counts as "in progress", so skip it if the goal isn't met.
    if (totals[index].totalMl < target) index--;
    for (; index >= 0; index--) {
      if (totals[index].totalMl >= target) {
        count++;
      } else {
        break;
      }
    }
    return count;
  }
}
