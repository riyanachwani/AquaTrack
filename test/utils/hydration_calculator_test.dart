import 'package:aquatrack/utils/hydration_calculator.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('HydrationCalculator.recommendedIntake', () {
    test('starts from 30 ml per kg', () {
      expect(
        HydrationCalculator.recommendedIntake(
            weightKg: 60, heightCm: 160, gender: 'Female', activityMinutes: 0),
        1800,
      );
    });

    test('adds the tall bonus above 165 cm for women', () {
      expect(
        HydrationCalculator.recommendedIntake(
            weightKg: 60, heightCm: 170, gender: 'Female', activityMinutes: 0),
        2100,
      );
    });

    test('men get the tall bonus above 175 cm and a 20% increase', () {
      // (70 * 30 + 300) * 1.2 = 2880
      expect(
        HydrationCalculator.recommendedIntake(
            weightKg: 70, heightCm: 180, gender: 'Male', activityMinutes: 0),
        2880,
      );
      // 170 cm is not tall for men: 70 * 30 * 1.2 = 2520
      expect(
        HydrationCalculator.recommendedIntake(
            weightKg: 70, heightCm: 170, gender: 'Male', activityMinutes: 0),
        2520,
      );
    });

    test('adds activity bonuses', () {
      double goal(int minutes) => HydrationCalculator.recommendedIntake(
          weightKg: 50,
          heightCm: 150,
          gender: 'Female',
          activityMinutes: minutes);
      expect(goal(29), 1500);
      expect(goal(30), 1800);
      expect(goal(60), 1800);
      expect(goal(61), 2000);
    });

    test('returns 0 for an invalid weight', () {
      expect(
        HydrationCalculator.recommendedIntake(
            weightKg: 0, heightCm: 160, gender: 'Female', activityMinutes: 0),
        0,
      );
    });

    test('keeps the goal inside the supported range', () {
      expect(
        HydrationCalculator.recommendedIntake(
            weightKg: 10, heightCm: 100, gender: 'Female', activityMinutes: 0),
        HydrationCalculator.minGoalMl,
      );
      expect(
        HydrationCalculator.recommendedIntake(
            weightKg: 250, heightCm: 200, gender: 'Male', activityMinutes: 120),
        HydrationCalculator.maxGoalMl,
      );
    });
  });
}
