import 'dart:convert';
import 'package:assignment/data/models/notification.dart';
import 'package:flutter/services.dart';
import '../models/user.dart';
import '../models/organization.dart';
import '../models/project.dart';
import '../models/task.dart';
import '../models/auth_response.dart';

class MockDataSource {
  static const String _mockDataPath = 'assets/mock_data.json';

  // ✅ Singleton Pattern
  static final MockDataSource _instance = MockDataSource._internal();
  factory MockDataSource() => _instance;
  MockDataSource._internal();

  Map<String, dynamic>? _cachedData;
  bool _isLoaded = false;

  Future<void> loadMockData() async {
    // ✅ Only load once
    if (_isLoaded) {
      print("📢 Mock data already loaded, skipping...");
      return;
    }

    try {
      print("📢 Loading mock data from asset...");
      final String jsonString = await rootBundle.loadString(_mockDataPath);
      _cachedData = json.decode(jsonString);
      _isLoaded = true;

      print("📢 Mock data loaded. Keys: ${_cachedData?.keys}");

      // ✅ Check notifications specifically
      if (_cachedData?.containsKey('notifications') == true) {
        final notifications = _cachedData?['notifications'];
        if (notifications is List) {
          print("📢 Notifications found in JSON: ${notifications.length}");
        } else {
          print("❌ 'notifications' is not a List: ${notifications.runtimeType}");
        }
      } else {
        print("❌ 'notifications' key NOT found in mock data!");
      }
    } catch (e) {
      print("❌ Failed to load mock data: $e");
      throw Exception('Failed to load mock data: $e');
    }
  }

  List<User> getUsers() {
    final List<dynamic> usersJson = _cachedData?['users'] ?? [];
    return usersJson.map((json) => User.fromJson(json)).toList();
  }

  List<Organization> getOrganizations() {
    final List<dynamic> orgsJson = _cachedData?['organizations'] ?? [];
    return orgsJson.map((json) => Organization.fromJson(json)).toList();
  }

  List<Project> getProjects() {
    final List<dynamic> projectsJson = _cachedData?['projects'] ?? [];
    return projectsJson.map((json) => Project.fromJson(json)).toList();
  }

  List<Task> getTasks() {
    final List<dynamic> tasksJson = _cachedData?['tasks'] ?? [];
    return tasksJson.map((json) => Task.fromJson(json)).toList();
  }

  List<Map<String, dynamic>> getOrgMembers() {
    return List<Map<String, dynamic>>.from(_cachedData?['org_members'] ?? []);
  }

  AuthResponse getMockAuthResponse() {
    final authMock = _cachedData?['auth_mock'];
    final response = authMock?['mock_login_response'] ?? {};
    return AuthResponse.fromJson(response);
  }

  List<Map<String, dynamic>> getTestCredentials() {
    final authMock = _cachedData?['auth_mock'];
    return List<Map<String, dynamic>>.from(authMock?['test_credentials'] ?? []);
  }

  // ✅ FIXED: getNotifications method
  List<TaskNotification> getNotifications() {
    // ✅ Ensure data is loaded
    if (!_isLoaded) {
      print("⚠️ Mock data not loaded, loading now...");
      loadMockData();
    }

    // ✅ Get notifications from cached data
    final notificationsData = _cachedData?['notifications'];

    if (notificationsData == null) {
      print("❌ 'notifications' key is null or missing!");
      return [];
    }

    if (notificationsData is! List) {
      print("❌ 'notifications' is not a List: ${notificationsData.runtimeType}");
      return [];
    }

    final List<dynamic> notificationsJson = notificationsData;
    print("📢 Raw notifications from JSON: ${notificationsJson.length}");

    if (notificationsJson.isEmpty) {
      return [];
    }

    try {
      final notifications = notificationsJson
          .map((json) => TaskNotification.fromJson(json as Map<String, dynamic>))
          .toList();

      print("📢 Parsed notifications: ${notifications.length}");
      for (var n in notifications) {
        print("  - ${n.userId}: ${n.message}");
      }

      return notifications;
    } catch (e) {
      print("❌ Error parsing notifications: $e");
      return [];
    }
  }

  // Simulate network delay
  Future<void> simulateDelay({int milliseconds = 500}) async {
    await Future.delayed(Duration(milliseconds: milliseconds));
  }

  // Simulate errors
  void simulateError(String errorType) {
    switch (errorType) {
      case '404':
        throw Exception('Simulated 404: Resource not found');
      case 'timeout':
        throw Exception('Simulated network timeout');
      case 'validation':
        throw Exception('Simulated validation error');
      default:
        throw Exception('Unknown error');
    }
  }
}