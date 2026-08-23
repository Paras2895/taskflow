import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Validation Logic Tests', () {
    test('Email validation should pass for valid email', () {
      bool isValidEmail(String email) {
        return email.contains('@') && email.contains('.');
      }
      expect(isValidEmail('test@example.com'), true);
      expect(isValidEmail('invalid'), false);
    });

    test('Password validation should require minimum length', () {
      bool isValidPassword(String password) {
        return password.length >= 6;
      }
      expect(isValidPassword('Password123!'), true);
      expect(isValidPassword('123'), false);
    });

    test('Title validation should not be empty', () {
      bool isValidTitle(String title) {
        return title.isNotEmpty && title.trim().isNotEmpty;
      }
      expect(isValidTitle('Task Title'), true);
      expect(isValidTitle(''), false);
      expect(isValidTitle('   '), false);
    });
  });
}