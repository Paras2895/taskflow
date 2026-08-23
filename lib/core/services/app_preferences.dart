import 'package:shared_preferences/shared_preferences.dart';

class AppPreferences {
  static final AppPreferences _instance = AppPreferences._internal();
  factory AppPreferences() => _instance;
  AppPreferences._internal();

  static late SharedPreferences _prefs;

  static Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
  }

  // ============= AUTH TOKENS =============
  static Future<String> getAccessToken() async {
    return _prefs.getString('access_token') ?? '';
  }

  static Future<void> setAccessToken(String token) async {
    await _prefs.setString('access_token', token);
  }

  static Future<String> getRefreshToken() async {
    return _prefs.getString('refresh_token') ?? '';
  }

  static Future<void> setRefreshToken(String token) async {
    await _prefs.setString('refresh_token', token);
  }

  // ============= USER INFO =============
  static Future<String> getUserId() async {
    return _prefs.getString('user_id') ?? '';
  }

  static Future<void> setUserId(String userId) async {
    await _prefs.setString('user_id', userId);
  }

  static Future<String> getUserName() async {
    return _prefs.getString('user_name') ?? '';
  }

  static Future<void> setUserName(String name) async {
    await _prefs.setString('user_name', name);
  }

  static Future<String> getUserEmail() async {
    return _prefs.getString('user_email') ?? '';
  }

  static Future<void> setUserEmail(String email) async {
    await _prefs.setString('user_email', email);
  }

  static Future<String> getOrgId() async {
    return _prefs.getString('org_id') ?? '';
  }

  static Future<void> setOrgId(String orgId) async {
    await _prefs.setString('org_id', orgId);
  }

  // ============= LOGIN TIME =============
  static Future<int> getLoginTime() async {
    return _prefs.getInt('login_time') ?? 0;
  }

  static Future<void> setLoginTime(int time) async {
    await _prefs.setInt('login_time', time);
  }

  // ============= CACHED DATA =============
  static Future<String> getCachedProjects() async {
    return _prefs.getString('cached_projects') ?? '';
  }

  static Future<void> setCachedProjects(String projectsJson) async {
    await _prefs.setString('cached_projects', projectsJson);
  }

  static Future<String> getCachedTasks() async {
    return _prefs.getString('cached_tasks') ?? '';
  }

  static Future<void> setCachedTasks(String tasksJson) async {
    await _prefs.setString('cached_tasks', tasksJson);
  }

  static Future<bool> getOfflineMode() async {
    return _prefs.getBool('offline_mode') ?? false;
  }

  static Future<void> setOfflineMode(bool isOffline) async {
    await _prefs.setBool('offline_mode', isOffline);
  }

  // ============= CLEAR ONLY AUTH DATA =============
  static Future<void> clearAuthData() async {
    await _prefs.remove('access_token');
    await _prefs.remove('refresh_token');
    await _prefs.remove('user_id');
    await _prefs.remove('user_name');
    await _prefs.remove('user_email');
    await _prefs.remove('org_id');
    await _prefs.remove('login_time');
    // ✅ cached_projects and cached_tasks remain
  }

  // ============= CLEAR EVERYTHING =============
  static Future<void> clearAll() async {
    await _prefs.clear();
  }
}