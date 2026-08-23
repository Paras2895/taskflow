import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../../data/datasources/mock_data_source.dart';
import '../../data/repositories/mock_repository.dart';
import '../../data/models/auth_response.dart';
import '../../data/models/user.dart';
import 'app_preferences.dart';

class AuthService {
  final MockDataSource _dataSource = MockDataSource();
  final FlutterSecureStorage _secureStorage = const FlutterSecureStorage();
  // final MockRepository _repository = MockRepository();

  static const String _accessTokenKey = 'access_token';
  static const String _refreshTokenKey = 'refresh_token';

  AuthService() {
    _dataSource.loadMockData();
  }

  Future<AuthResponse> login(String email, String password) async {
    // Check credentials
    final users = _dataSource.getUsers();
    final user = users.firstWhere(
          (u) => u.email == email,
      orElse: () => throw Exception('User not found'),
    );

    // Get credentials from mock data
    final credentials = _dataSource.getTestCredentials();
    final matched = credentials.firstWhere(
          (cred) => cred['email'] == email && cred['password'] == password,
      orElse: () => {},
    );

    if (matched.isEmpty) {
      throw Exception('Invalid email or password');
    }

    // Get org_id and role
    final orgMembers = _dataSource.getOrgMembers();
    final member = orgMembers.firstWhere(
          (m) => m['user_id'] == user.id,
      orElse: () => {},
    );

    final orgId = member['org_id'] ?? '';
    final role = member['role'] ?? 'member';

    // Get tokens
    final authResponse = _dataSource.getMockAuthResponse();

    // Store in SecureStorage
    await _secureStorage.write(key: _accessTokenKey, value: authResponse.accessToken);
    await _secureStorage.write(key: _refreshTokenKey, value: authResponse.refreshToken);

    // Store in SharedPreferences
    await AppPreferences.setUserId(user.id);
    await AppPreferences.setUserName(user.name);
    await AppPreferences.setUserEmail(user.email);
    await AppPreferences.setOrgId(orgId);

    return authResponse;
  }

  Future<void> logout() async {
    await _secureStorage.deleteAll();
    await AppPreferences.clearAuthData();
  }

  Future<String?> getAccessToken() async {
    return await _secureStorage.read(key: _accessTokenKey);
  }

  Future<String?> getRefreshToken() async {
    return await _secureStorage.read(key: _refreshTokenKey);
  }

  Future<bool> isLoggedIn() async {
    final token = await getAccessToken();
    return token != null && token!.isNotEmpty;
  }

  Future<AuthResponse> refreshToken() async {
    final response = _dataSource.getMockAuthResponse();
    await _secureStorage.write(key: _accessTokenKey, value: response.accessToken);
    return response;
  }
}