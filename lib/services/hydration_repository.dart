import 'package:aquatrack/models/item.dart';
import 'package:aquatrack/models/user_profile.dart';
import 'package:aquatrack/utils/daily_progress.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

/// Thrown when there is no signed-in user to read or write data for.
class NotSignedInException implements Exception {
  @override
  String toString() => 'Please log in again.';
}

/// Everything the app reads from or writes to the database. Screens talk to
/// this interface, which keeps them free of Firestore details and lets tests
/// and screenshots use sample data.
abstract class HydrationRepository {
  Future<UserProfile> loadProfile();

  Future<void> savePersonalInfo({
    required int age,
    required String gender,
    required double heightCm,
    required double weightKg,
    required int activityMinutes,
    required double recommendedIntake,
  });

  Future<void> saveSleepSchedule(
      {required String wakeUpTime, required String bedtime});

  /// Saves the chosen goal and marks profile setup as finished.
  Future<void> completeSetup(double targetIntake);

  /// Updates single profile fields from the Settings screen. Values must
  /// already be the right type (int age, double weight and so on).
  Future<void> updateProfile(Map<String, Object> fields);

  /// Today's drinks, newest first.
  Future<List<Item>> loadToday();

  /// Saves a drink and returns it with its new id.
  Future<Item> addDrink(Item item,
      {required double newTotal, required double target});

  Future<void> deleteDrink(Item item,
      {required double newTotal, required double target});

  /// All drinks from the last [days] days, including today.
  Future<List<Item>> loadRecent({int days = 7});
}

class FirestoreHydrationRepository implements HydrationRepository {
  FirestoreHydrationRepository(
      {FirebaseAuth? auth, FirebaseFirestore? firestore})
      : _authOverride = auth,
        _firestoreOverride = firestore;

  final FirebaseAuth? _authOverride;
  final FirebaseFirestore? _firestoreOverride;

  FirebaseAuth get _auth => _authOverride ?? FirebaseAuth.instance;
  FirebaseFirestore get _db => _firestoreOverride ?? FirebaseFirestore.instance;

  DocumentReference<Map<String, dynamic>> get _userDoc {
    final user = _auth.currentUser;
    if (user == null) throw NotSignedInException();
    return _db.collection('users').doc(user.uid);
  }

  CollectionReference<Map<String, dynamic>> get _records =>
      _userDoc.collection('waterRecords');

  @override
  Future<UserProfile> loadProfile() async {
    final snapshot = await _userDoc.get();
    return UserProfile.fromMap(snapshot.data() ?? const {});
  }

  @override
  Future<void> savePersonalInfo({
    required int age,
    required String gender,
    required double heightCm,
    required double weightKg,
    required int activityMinutes,
    required double recommendedIntake,
  }) {
    return _userDoc.set({
      'Age': age,
      'Gender': gender,
      'Height': heightCm,
      'Weight': weightKg,
      'Activity': activityMinutes,
      'Recommended Water Intake': recommendedIntake,
    }, SetOptions(merge: true));
  }

  @override
  Future<void> saveSleepSchedule(
      {required String wakeUpTime, required String bedtime}) {
    return _userDoc.set({
      'Wake-up Time': wakeUpTime,
      'Bedtime': bedtime,
    }, SetOptions(merge: true));
  }

  @override
  Future<void> completeSetup(double targetIntake) {
    return _userDoc.set({
      'targetIntake': targetIntake,
      'profileSetupComplete': true,
      'currentIntake': 0,
      'currentIntakePercentage': 0,
      'lastResetTime': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  @override
  Future<void> updateProfile(Map<String, Object> fields) {
    return _userDoc.set(fields, SetOptions(merge: true));
  }

  Future<List<Item>> _recordsSince(DateTime start) async {
    final snapshot = await _records
        .where('timestamp', isGreaterThanOrEqualTo: Timestamp.fromDate(start))
        .orderBy('timestamp', descending: true)
        .get();
    return snapshot.docs
        .map((doc) => Item.fromMap(doc.data(), id: doc.id))
        .toList();
  }

  @override
  Future<List<Item>> loadToday() async {
    final items = await _recordsSince(DailyProgress.startOfDay(DateTime.now()));
    // Keep the summary fields on the user document in step with the log.
    final profile = await loadProfile();
    final total = DailyProgress.total(items);
    await _writeTotals(total, profile.targetIntake);
    return items;
  }

  Future<void> _writeTotals(double total, double target) {
    return _userDoc.set({
      'currentIntake': total.round(),
      'currentIntakePercentage': DailyProgress.percent(total, target),
      'lastResetTime': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  @override
  Future<Item> addDrink(Item item,
      {required double newTotal, required double target}) async {
    // A drink logged for an earlier time keeps that time, so it lands in
    // the right place in the day and in the right day of the week.
    final at = item.loggedAt;
    final ref = await _records.add({
      ...item.toMap(),
      'timestamp':
          at == null ? FieldValue.serverTimestamp() : Timestamp.fromDate(at),
    });
    await _writeTotals(newTotal, target);
    return item.copyWith(id: ref.id, loggedAt: item.loggedAt ?? DateTime.now());
  }

  @override
  Future<void> deleteDrink(Item item,
      {required double newTotal, required double target}) async {
    if (item.id == null) return;
    await _records.doc(item.id).delete();
    await _writeTotals(newTotal, target);
  }

  @override
  Future<List<Item>> loadRecent({int days = 7}) {
    final today = DailyProgress.startOfDay(DateTime.now());
    return _recordsSince(
        DateTime(today.year, today.month, today.day - (days - 1)));
  }
}
