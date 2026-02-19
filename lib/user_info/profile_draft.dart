import 'package:aquatrack/utils/hydration_calculator.dart';
import 'package:flutter/widgets.dart';

/// Answers collected across the three profile setup steps. It is owned by
/// the setup screen, so nothing leaks between users or sign-ins the way the
/// old top-level controllers did.
class ProfileDraft {
  final ageController = TextEditingController();
  final weightController = TextEditingController();
  final heightController = TextEditingController();
  final activityController = TextEditingController();

  String gender = 'Female';
  int wakeUpHour = 6;
  int wakeUpMinute = 30;
  int bedtimeHour = 22;
  int bedtimeMinute = 0;

  /// The goal the user settles on in the last step. `null` until the
  /// recommendation has been worked out.
  double? targetIntake;

  int get age => int.parse(ageController.text.trim());
  double get weightKg => double.parse(weightController.text.trim());
  double get heightCm => double.parse(heightController.text.trim());
  int get activityMinutes => int.parse(activityController.text.trim());

  double get recommendedIntake => HydrationCalculator.recommendedIntake(
        weightKg: weightKg,
        heightCm: heightCm,
        gender: gender,
        activityMinutes: activityMinutes,
      );

  static String formatTime(int hour, int minute) =>
      '${hour.toString().padLeft(2, '0')}:${minute.toString().padLeft(2, '0')}';

  String get wakeUpTime => formatTime(wakeUpHour, wakeUpMinute);
  String get bedtime => formatTime(bedtimeHour, bedtimeMinute);

  void dispose() {
    ageController.dispose();
    weightController.dispose();
    heightController.dispose();
    activityController.dispose();
  }
}
