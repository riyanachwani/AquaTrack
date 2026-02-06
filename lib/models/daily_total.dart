/// How much water was logged on one calendar day.
class DailyTotal {
  final DateTime day;
  final double totalMl;
  final int drinkCount;

  const DailyTotal({
    required this.day,
    required this.totalMl,
    required this.drinkCount,
  });
}
