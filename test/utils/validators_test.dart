import 'package:aquatrack/utils/validators.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Validators', () {
    test('name', () {
      expect(Validators.name(''), isNotNull);
      expect(Validators.name(' a '), isNotNull);
      expect(Validators.name('Riya'), isNull);
    });

    test('email', () {
      expect(Validators.email(null), isNotNull);
      expect(Validators.email('riya@'), isNotNull);
      expect(Validators.email('riya@mail'), isNotNull);
      expect(Validators.email(' riya.n+1@mail.co.in '), isNull);
    });

    test('passwords', () {
      expect(Validators.loginPassword(''), isNotNull);
      expect(Validators.loginPassword('x'), isNull);
      expect(Validators.newPassword('abc123'), isNotNull);
      expect(Validators.newPassword('abcdefgh'), isNotNull);
      expect(Validators.newPassword('12345678'), isNotNull);
      expect(Validators.newPassword('water2go'), isNull);
    });

    test('age only accepts whole numbers in range', () {
      expect(Validators.age(''), isNotNull);
      expect(Validators.age('24.5'), isNotNull);
      expect(Validators.age('2'), isNotNull);
      expect(Validators.age('130'), isNotNull);
      expect(Validators.age('24'), isNull);
    });

    test('weight and height accept decimals in range', () {
      expect(Validators.weight('58.5'), isNull);
      expect(Validators.weight('abc'), isNotNull);
      expect(Validators.weight('5'), isNotNull);
      expect(Validators.height('162.5'), isNull);
      expect(Validators.height('400'), isNotNull);
    });

    test('activity minutes and daily goal', () {
      expect(Validators.activityMinutes('0'), isNull);
      expect(Validators.activityMinutes('-5'), isNotNull);
      expect(Validators.dailyGoal('2500'), isNull);
      expect(Validators.dailyGoal('100'), isNotNull);
      expect(Validators.dailyGoal('9000'), isNotNull);
    });
  });
}
