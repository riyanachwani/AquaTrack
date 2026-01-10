/// Works out a personal daily water goal (in ml) from the profile a user
/// fills in during setup.
///
/// The rules are the ones AquaTrack has always used:
/// 1. Start from body weight in kg x 30 ml.
/// 2. Add 300 ml for taller users (above 175 cm for men, 165 cm for women
///    and everyone else).
/// 3. Increase the amount by 20% for men.
/// 4. Add 300 ml for 30-60 minutes of daily activity, or 500 ml for more
///    than 60 minutes.
///
/// The result is rounded to the nearest 10 ml so it reads cleanly on screen.
class HydrationCalculator {
  const HydrationCalculator._();

  static const double mlPerKg = 30;
  static const double tallBonusMl = 300;
  static const double maleMultiplier = 1.2;
  static const double moderateActivityBonusMl = 300;
  static const double highActivityBonusMl = 500;

  /// Smallest and largest goals the app will suggest or accept.
  static const double minGoalMl = 500;
  static const double maxGoalMl = 6000;

  static double recommendedIntake({
    required double weightKg,
    required double heightCm,
    required String gender,
    required int activityMinutes,
  }) {
    if (weightKg <= 0) return 0;

    double intake = weightKg * mlPerKg;

    final isMale = gender == 'Male';
    final tallThreshold = isMale ? 175 : 165;
    if (heightCm > tallThreshold) {
      intake += tallBonusMl;
    }

    if (isMale) {
      intake *= maleMultiplier;
    }

    if (activityMinutes > 60) {
      intake += highActivityBonusMl;
    } else if (activityMinutes >= 30) {
      intake += moderateActivityBonusMl;
    }

    final clamped = intake.clamp(minGoalMl, maxGoalMl).toDouble();
    return (clamped / 10).roundToDouble() * 10;
  }
}
