import 'package:aquatrack/models/item.dart';
import 'package:aquatrack/models/user_profile.dart';
import 'package:aquatrack/services/hydration_repository.dart';

/// In-memory [HydrationRepository] for widget tests and screenshots.
class FakeHydrationRepository implements HydrationRepository {
  FakeHydrationRepository({
    UserProfile? profile,
    List<Item>? today,
    List<Item>? recent,
    this.failWrites = false,
  })  : profile = profile ?? sampleProfile,
        today = today ?? [],
        recent = recent ?? [];

  UserProfile profile;
  final List<Item> today;
  final List<Item> recent;
  final bool failWrites;

  final Map<String, Object> updates = {};
  double? completedTarget;
  int _nextId = 1;

  static const sampleProfile = UserProfile(
    name: 'Riya',
    email: 'riya@example.com',
    age: 24,
    gender: 'Female',
    heightCm: 162,
    weightKg: 55,
    activityMinutes: 45,
    recommendedIntake: 1990,
    targetIntake: 2000,
    wakeUpTime: '07:00',
    bedtime: '23:00',
    profileSetupComplete: true,
  );

  void _maybeFail() {
    if (failWrites) throw Exception('offline');
  }

  @override
  Future<UserProfile> loadProfile() async => profile;

  @override
  Future<void> savePersonalInfo({
    required int age,
    required String gender,
    required double heightCm,
    required double weightKg,
    required int activityMinutes,
    required double recommendedIntake,
  }) async {
    _maybeFail();
    updates.addAll({
      'Age': age,
      'Gender': gender,
      'Height': heightCm,
      'Weight': weightKg,
      'Activity': activityMinutes,
      'Recommended Water Intake': recommendedIntake,
    });
  }

  @override
  Future<void> saveSleepSchedule(
      {required String wakeUpTime, required String bedtime}) async {
    _maybeFail();
    updates.addAll({'Wake-up Time': wakeUpTime, 'Bedtime': bedtime});
  }

  @override
  Future<void> completeSetup(double targetIntake) async {
    _maybeFail();
    completedTarget = targetIntake;
  }

  @override
  Future<void> updateProfile(Map<String, Object> fields) async {
    _maybeFail();
    updates.addAll(fields);
  }

  @override
  Future<List<Item>> loadToday() async => List.of(today);

  @override
  Future<Item> addDrink(Item item,
      {required double newTotal, required double target}) async {
    _maybeFail();
    final saved = item.copyWith(id: 'drink-${_nextId++}');
    today.insert(0, saved);
    return saved;
  }

  @override
  Future<void> deleteDrink(Item item,
      {required double newTotal, required double target}) async {
    _maybeFail();
    today.removeWhere((d) => d.id == item.id);
  }

  @override
  Future<List<Item>> loadRecent({int days = 7}) async =>
      [...today, ...recent];
}
