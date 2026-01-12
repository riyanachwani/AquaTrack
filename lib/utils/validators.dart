/// Form field validators shared by the sign-up, login, profile setup and
/// settings screens. Each returns `null` when the value is valid, or a short
/// message to show under the field.
class Validators {
  const Validators._();

  static final RegExp _emailPattern =
      RegExp(r'^[\w.+-]+@[A-Za-z0-9-]+(\.[A-Za-z0-9-]+)*\.[A-Za-z]{2,}$');

  static String? name(String? value) {
    final v = value?.trim() ?? '';
    if (v.isEmpty) return 'Please enter your name';
    if (v.length < 2) return 'Name should be at least 2 characters';
    if (v.length > 50) return 'Name should be under 50 characters';
    return null;
  }

  static String? email(String? value) {
    final v = value?.trim() ?? '';
    if (v.isEmpty) return 'Please enter your email';
    if (!_emailPattern.hasMatch(v)) return 'Please enter a valid email';
    return null;
  }

  /// Login only needs a non-empty password; the account decides the rest.
  static String? loginPassword(String? value) {
    if (value == null || value.isEmpty) return 'Please enter your password';
    return null;
  }

  /// New accounts need at least 8 characters with a letter and a number.
  static String? newPassword(String? value) {
    final v = value ?? '';
    if (v.isEmpty) return 'Please enter a password';
    if (v.length < 8) return 'Use at least 8 characters';
    if (!RegExp(r'[A-Za-z]').hasMatch(v) || !RegExp(r'\d').hasMatch(v)) {
      return 'Use at least one letter and one number';
    }
    return null;
  }

  static String? age(String? value) =>
      _wholeNumberInRange(value, 'age', 5, 110, unit: 'years');

  static String? weight(String? value) =>
      _numberInRange(value, 'weight', 20, 300, unit: 'kg');

  static String? height(String? value) =>
      _numberInRange(value, 'height', 80, 250, unit: 'cm');

  static String? activityMinutes(String? value) =>
      _wholeNumberInRange(value, 'daily activity', 0, 720, unit: 'minutes');

  static String? dailyGoal(String? value) =>
      _wholeNumberInRange(value, 'daily goal', 500, 6000, unit: 'ml');

  static String? _numberInRange(String? value, String label, num min, num max,
      {required String unit}) {
    final v = value?.trim() ?? '';
    if (v.isEmpty) return 'Please enter your $label';
    final parsed = double.tryParse(v);
    if (parsed == null) return 'Enter your $label as a number';
    if (parsed < min || parsed > max) {
      return 'Enter a $label between $min and $max $unit';
    }
    return null;
  }

  static String? _wholeNumberInRange(
      String? value, String label, int min, int max,
      {required String unit}) {
    final v = value?.trim() ?? '';
    if (v.isEmpty) return 'Please enter your $label';
    final parsed = int.tryParse(v);
    if (parsed == null) return 'Enter your $label as a whole number';
    if (parsed < min || parsed > max) {
      return 'Enter a $label between $min and $max $unit';
    }
    return null;
  }
}
