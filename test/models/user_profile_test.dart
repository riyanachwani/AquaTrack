import 'package:aquatrack/models/item.dart';
import 'package:aquatrack/models/user_profile.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('UserProfile.fromMap', () {
    test('reads numbers stored as int, double or text', () {
      final profile = UserProfile.fromMap({
        'Name': 'Riya',
        'Age': '24',
        'Weight': 58,
        'Height': '162.5',
        'targetIntake': 2340,
        'Activity': 45.0,
      });
      expect(profile.name, 'Riya');
      expect(profile.age, 24);
      expect(profile.weightKg, 58.0);
      expect(profile.heightCm, 162.5);
      expect(profile.targetIntake, 2340.0);
      expect(profile.activityMinutes, 45);
    });

    test('falls back to defaults for a new or empty document', () {
      final profile = UserProfile.fromMap({});
      expect(profile.targetIntake, UserProfile.defaultTargetMl);
      expect(profile.wakeUpTime, UserProfile.defaultWakeUpTime);
      expect(profile.bedtime, UserProfile.defaultBedtime);
      expect(profile.profileSetupComplete, isFalse);
      expect(profile.age, isNull);
    });

    test('reads the wake-up time saved under the old key', () {
      expect(UserProfile.fromMap({'WakeupTime': '07:15'}).wakeUpTime, '07:15');
      expect(
        UserProfile.fromMap({'WakeupTime': '07:15', 'Wake-up Time': '06:00'})
            .wakeUpTime,
        '06:00',
      );
    });

    test('ignores a zero or missing goal', () {
      expect(UserProfile.fromMap({'targetIntake': 0}).targetIntake,
          UserProfile.defaultTargetMl);
    });
  });

  group('Item', () {
    test('round-trips through a map', () {
      const item =
          Item(time: '8:05 AM', image: 'assets/images/cup.png', ml: 250);
      final copy = Item.fromMap(item.toMap(), id: 'abc');
      expect(copy.id, 'abc');
      expect(copy.time, '8:05 AM');
      expect(copy.ml, 250.0);
    });

    test('reads a DateTime timestamp and int amounts', () {
      final at = DateTime(2026, 12, 13, 9, 30);
      final item = Item.fromMap({'ml': 500, 'timestamp': at});
      expect(item.ml, 500.0);
      expect(item.loggedAt, at);
    });
  });
}
