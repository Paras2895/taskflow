import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import '../../data/models/project.dart';
import '../../data/models/task.dart';

class OfflineService {
  static const String _projectsKey = 'offline_projects';
  static const String _tasksKey = 'offline_tasks';
  static const String _isOfflineKey = 'is_offline';
  static const String _pendingOperationsKey = 'pending_operations';

  final SharedPreferences _prefs;

  OfflineService(this._prefs);

  // ============= OFFLINE MODE TOGGLE =============
  Future<void> setOfflineMode(bool isOffline) async {
    await _prefs.setBool(_isOfflineKey, isOffline);
  }

  bool isOffline() {
    return _prefs.getBool(_isOfflineKey) ?? false;
  }

  // ============= SAVE DATA =============
  Future<void> saveProjects(List<Project> projects) async {
    final projectsJson = projects.map((p) => p.toJson()).toList();
    await _prefs.setString(_projectsKey, json.encode(projectsJson));
  }

  Future<List<Project>> getProjects() async {
    final jsonString = _prefs.getString(_projectsKey);
    if (jsonString == null) return [];
    final List<dynamic> projectsJson = json.decode(jsonString);
    return projectsJson.map((p) => Project.fromJson(p)).toList();
  }

  Future<void> saveTasks(List<Task> tasks) async {
    final tasksJson = tasks.map((t) => t.toJson()).toList();
    await _prefs.setString(_tasksKey, json.encode(tasksJson));
  }

  Future<List<Task>> getTasks() async {
    final jsonString = _prefs.getString(_tasksKey);
    if (jsonString == null) return [];
    final List<dynamic> tasksJson = json.decode(jsonString);
    return tasksJson.map((t) => Task.fromJson(t)).toList();
  }

  // ============= PENDING OPERATIONS (Offline-First) =============
  Future<void> addPendingOperation(Map<String, dynamic> operation) async {
    final String jsonString = _prefs.getString(_pendingOperationsKey) ?? '[]';
    List<dynamic> operations = json.decode(jsonString);
    operations.add(operation);
    await _prefs.setString(_pendingOperationsKey, json.encode(operations));
  }

  Future<List<Map<String, dynamic>>> getPendingOperations() async {
    final String jsonString = _prefs.getString(_pendingOperationsKey) ?? '[]';
    List<dynamic> operations = json.decode(jsonString);
    return operations.map((op) => Map<String, dynamic>.from(op)).toList();
  }

  Future<void> clearPendingOperations() async {
    await _prefs.remove(_pendingOperationsKey);
  }

  Future<void> removePendingOperation(int index) async {
    final operations = await getPendingOperations();
    operations.removeAt(index);
    await _prefs.setString(_pendingOperationsKey, json.encode(operations));
  }

  // ============= CLEAR ALL OFFLINE DATA =============
  Future<void> clearAllOfflineData() async {
    await _prefs.remove(_projectsKey);
    await _prefs.remove(_tasksKey);
    await _prefs.remove(_pendingOperationsKey);
  }
}