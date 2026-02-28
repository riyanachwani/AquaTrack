import 'package:shared_preferences/shared_preferences.dart';

/// Stores how often the user wants to drink, on this device.
class ReminderSettings {
  const ReminderSettings._();

  static const _key = 'reminderIntervalMinutes';
  static const defaultInterval = 90;

  static Future<int> loadInterval() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt(_key) ?? defaultInterval;
  }

  static Future<void> saveInterval(int minutes) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_key, minutes);
  }
}
