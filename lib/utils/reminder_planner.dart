/// One planned drink in the day.
class PlannedSip {
  /// Minutes after midnight. May be above 1440 when bedtime is after
  /// midnight; use [hour] and [minute] for display.
  final int minuteOfDay;
  final int ml;

  const PlannedSip(this.minuteOfDay, this.ml);

  int get hour => (minuteOfDay ~/ 60) % 24;
  int get minute => minuteOfDay % 60;

  String get label {
    final h12 = hour % 12 == 0 ? 12 : hour % 12;
    final suffix = hour < 12 ? 'AM' : 'PM';
    return '$h12:${minute.toString().padLeft(2, '0')} $suffix';
  }
}

/// Spreads the daily goal across the waking day, from wake-up time until an
/// hour before bedtime.
class ReminderPlanner {
  const ReminderPlanner._();

  static const intervals = [60, 90, 120, 180];

  /// Parses "HH:mm" into minutes after midnight, or `null` if invalid.
  static int? parseTime(String value) {
    final parts = value.split(':');
    if (parts.length != 2) return null;
    final h = int.tryParse(parts[0]);
    final m = int.tryParse(parts[1]);
    if (h == null || m == null || h < 0 || h > 23 || m < 0 || m > 59) {
      return null;
    }
    return h * 60 + m;
  }

  static List<PlannedSip> plan({
    required String wakeUpTime,
    required String bedtime,
    required int intervalMinutes,
    required double targetMl,
  }) {
    final wake = parseTime(wakeUpTime);
    var bed = parseTime(bedtime);
    if (wake == null || bed == null || intervalMinutes <= 0 || targetMl <= 0) {
      return const [];
    }
    if (bed <= wake) bed += 24 * 60; // Bedtime after midnight
    // Stop an hour before bed so the last drink isn't right at lights out.
    final lastSlot = bed - 60;
    final times = <int>[];
    for (var t = wake; t <= lastSlot; t += intervalMinutes) {
      times.add(t);
    }
    if (times.isEmpty) times.add(wake);

    final perSip = ((targetMl / times.length) / 10).round() * 10;
    return [for (final t in times) PlannedSip(t, perSip)];
  }

  /// The next planned drink after [now], or `null` if the day's plan is done.
  static PlannedSip? next(List<PlannedSip> plan, DateTime now) {
    final current = now.hour * 60 + now.minute;
    for (final sip in plan) {
      if (sip.minuteOfDay > current) return sip;
    }
    return null;
  }

  /// How much the plan expects to have been drunk by [now]: the planned
  /// drinks whose time has come.
  static int expectedBy(List<PlannedSip> plan, DateTime now) {
    final current = now.hour * 60 + now.minute;
    var total = 0;
    for (final sip in plan) {
      if (sip.minuteOfDay <= current) total += sip.ml;
    }
    return total;
  }
}
