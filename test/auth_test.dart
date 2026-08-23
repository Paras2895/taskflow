import 'package:assignment/core/services/app_preferences.dart';
import 'package:assignment/core/services/auth_service.dart';
import 'package:assignment/data/datasources/mock_data_source.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Auth Service Tests', () {
    late AuthService authService;
    late MockDataSource dataSource;

    setUp(() async {
      await AppPreferences.init();
      dataSource = MockDataSource();
      await dataSource.loadMockData();
      authService = AuthService();
    });

    test('Login with correct credentials should succeed', () async {
      final response = await authService.login(
        'ava.admin@nimbusdigital.test',
        'Password123!',
      );
      expect(response.accessToken, 'mock.access.token.short_lived');
      expect(response.refreshToken, 'mock.refresh.token.long_lived');
      expect(response.accessTokenExpiresIn, 900);
    });

    test('Login with incorrect password should throw error', () async {
      expect(
            () => authService.login(
          'ava.admin@nimbusdigital.test',
          'WrongPassword',
        ),
        throwsException,
      );
    });

    test('Login with invalid email should throw error', () async {
      expect(
            () => authService.login(
          'invalid@email.com',
          'Password123!',
        ),
        throwsException,
      );
    });

    test('Logout should clear session', () async {
      await authService.logout();
      final token = await authService.getAccessToken();
      expect(token, null);
    });
  });
}