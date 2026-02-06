/// A user's saved profile, read from their `users/{uid}` document.
///
/// Firestore can hand back numbers as either `int` or `double` (and older
/// versions of the app saved some of them as text), so every field is parsed
/// defensively here instead of being cast in the widgets.
class UserProfile {
  final String name;
  final String email;
  final int? age;
  final String gender;
  final double? heightCm;
  final double? weightKg;
  final int? activityMinutes;
  final double recommendedIntake;
  final double targetIntake;
  final String wakeUpTime;
  final String bedtime;
  final bool profileSetupComplete;

  const UserProfile({
    this.name = '',
    this.email = '',
    this.age,
    this.gender = 'Not set',
    this.heightCm,
    this.weightKg,
    this.activityMinutes,
    this.recommendedIntake = 0,
    this.targetIntake = defaultTargetMl,
    this.wakeUpTime = defaultWakeUpTime,
    this.bedtime = defaultBedtime,
    this.profileSetupComplete = false,
  });

  static const double defaultTargetMl = 2000;
  static const String defaultWakeUpTime = '06:30';
  static const String defaultBedtime = '22:00';

  factory UserProfile.fromMap(Map<String, dynamic> data) {
    final target = toDouble(data['targetIntake']);
    return UserProfile(
      name: (data['Name'] as String?) ?? '',
      email: (data['Email'] as String?) ?? '',
      age: toInt(data['Age']),
      gender: (data['Gender'] as String?) ?? 'Not set',
      heightCm: toDouble(data['Height']),
      weightKg: toDouble(data['Weight']),
      activityMinutes: toInt(data['Activity']),
      recommendedIntake: toDouble(data['Recommended Water Intake']) ?? 0,
      targetIntake: (target == null || target <= 0) ? defaultTargetMl : target,
      // Older builds wrote the wake-up time under 'WakeupTime' from Settings.
      wakeUpTime: (data['Wake-up Time'] as String?) ??
          (data['WakeupTime'] as String?) ??
          defaultWakeUpTime,
      bedtime: (data['Bedtime'] as String?) ?? defaultBedtime,
      profileSetupComplete: (data['profileSetupComplete'] as bool?) ?? false,
    );
  }

  static double? toDouble(Object? value) {
    if (value is num) return value.toDouble();
    if (value is String) return double.tryParse(value.trim());
    return null;
  }

  static int? toInt(Object? value) {
    if (value is num) return value.round();
    if (value is String) {
      final v = value.trim();
      return int.tryParse(v) ?? double.tryParse(v)?.round();
    }
    return null;
  }
}
