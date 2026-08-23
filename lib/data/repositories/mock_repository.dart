import 'dart:convert';
import '../../core/services/app_preferences.dart';
import '../datasources/mock_data_source.dart';
import '../models/user.dart';
import '../models/organization.dart';
import '../models/project.dart';
import '../models/task.dart';
import '../models/auth_response.dart';

class MockRepository {
  final MockDataSource _dataSource;

  // In-memory storage
  List<Project> _projects = [];
  List<Task> _tasks = [];

  String _currentUserId = '';
  bool _isInitialized = false;

  MockRepository(this._dataSource);

  Future<void> initialize({String? userId}) async {
    if (_isInitialized) return;

    await _dataSource.loadMockData();
    _currentUserId = userId ?? await AppPreferences.getUserId();

    // ✅ Load from cache first
    await _loadFromCache();

    // ✅ If no cached data, force load from mock
    if (_projects.isEmpty && _tasks.isEmpty) {
      print('🔄 No cache found, loading from mock data...');
      _projects = _dataSource.getProjects();
      _tasks = _dataSource.getTasks();
      await _saveToCache();
    }

    _isInitialized = true;
  }

  // ✅ FORCE RELOAD FROM MOCK
  Future<void> forceReloadFromMock() async {
    print('🔄 Force reloading from mock data...');
    _projects = _dataSource.getProjects();
    _tasks = _dataSource.getTasks();
    await _saveToCache();
    print('✅ Force reloaded: ${_projects.length} projects, ${_tasks.length} tasks');
  }

  // ✅ SAVE TO CACHE - SharedPreferences
  Future<void> _saveToCache() async {
    try {
      final projectsJson = json.encode(_projects.map((p) => p.toJson()).toList());
      await AppPreferences.setCachedProjects(projectsJson);

      final tasksJson = json.encode(_tasks.map((t) => t.toJson()).toList());
      await AppPreferences.setCachedTasks(tasksJson);

      print('✅ Cache saved: ${_projects.length} projects, ${_tasks.length} tasks');
    } catch (e) {
      print('❌ Cache save error: $e');
    }
  }

  // ✅ LOAD FROM CACHE - SharedPreferences
  Future<void> _loadFromCache() async {
    try {
      final projectsJson = await AppPreferences.getCachedProjects();
      if (projectsJson.isNotEmpty) {
        try {
          final List<dynamic> decoded = json.decode(projectsJson);
          _projects = decoded.map((p) => Project.fromJson(p as Map<String, dynamic>)).toList();
          print('✅ Cache loaded: ${_projects.length} projects');
        } catch (e) {
          print('❌ Projects cache corrupted: $e');
          await AppPreferences.setCachedProjects('');
          _projects = [];
        }
      }

      final tasksJson = await AppPreferences.getCachedTasks();
      if (tasksJson.isNotEmpty) {
        try {
          final List<dynamic> decoded = json.decode(tasksJson);
          _tasks = decoded.map((t) => Task.fromJson(t as Map<String, dynamic>)).toList();
          print('✅ Cache loaded: ${_tasks.length} tasks');
        } catch (e) {
          print('❌ Tasks cache corrupted: $e');
          await AppPreferences.setCachedTasks('');
          _tasks = [];
        }
      }
    } catch (e) {
      print('❌ Cache load error: $e');
      await AppPreferences.setCachedProjects('');
      await AppPreferences.setCachedTasks('');
    }
  }

  // ✅ Clear user data on logout (BUT keep cache)
  Future<void> clearUserData() async {
    _projects = [];
    _tasks = [];
    _currentUserId = '';
    _isInitialized = false;
    // ❌ DON'T clear cache on logout
  }

  // ✅ CLEAR EVERYTHING (for testing)
  Future<void> clearAllData() async {
    _projects = [];
    _tasks = [];
    _currentUserId = '';
    _isInitialized = false;
    await AppPreferences.clearAll();
  }

  // ============= PROJECT METHODS =============
  List<Project> getProjectsForOrg(String orgId) {
    return _projects
        .where((project) => project.orgId == orgId)
        .toList();
  }

  Project? getProject(String projectId) {
    try {
      return _projects.firstWhere((project) => project.id == projectId);
    } catch (e) {
      return null;
    }
  }

  Future<void> createProject(Project project) async {
    await _dataSource.simulateDelay();
    _projects.add(project);
    await _saveToCache();
    print('✅ Project created: ${project.name}');
  }

  Future<void> updateProject(Project project) async {
    await _dataSource.simulateDelay();
    final index = _projects.indexWhere((p) => p.id == project.id);
    if (index != -1) {
      _projects[index] = project;
      await _saveToCache();
      print('✅ Project updated: ${project.name}');
    } else {
      throw Exception('Project not found');
    }
  }

  Future<void> deleteProject(String projectId) async {
    await _dataSource.simulateDelay();
    final project = _projects.firstWhere((p) => p.id == projectId);
    _projects.removeWhere((project) => project.id == projectId);
    await _saveToCache();
    print('✅ Project deleted: ${project.name}');
  }

  // ============= TASK METHODS =============
  List<Task> getTasksForProject(String projectId) {
    return _tasks.where((task) => task.projectId == projectId).toList();
  }

  List<Task> getAllTasks() {
    return _tasks;
  }

  Task? getTask(String taskId) {
    try {
      return _tasks.firstWhere((task) => task.id == taskId);
    } catch (e) {
      return null;
    }
  }

  Future<void> createTask(Task task) async {
    await _dataSource.simulateDelay();
    _tasks.add(task);
    await _saveToCache();
    print('✅ Task created: ${task.title}');
  }

  Future<void> updateTask(Task task) async {
    await _dataSource.simulateDelay();
    final index = _tasks.indexWhere((t) => t.id == task.id);
    if (index != -1) {
      _tasks[index] = task;
      await _saveToCache();
      print('✅ Task updated: ${task.title}');
    } else {
      throw Exception('Task not found');
    }
  }

  Future<void> deleteTask(String taskId) async {
    await _dataSource.simulateDelay();
    final task = _tasks.firstWhere((t) => t.id == taskId);
    _tasks.removeWhere((task) => task.id == taskId);
    await _saveToCache();
    print('✅ Task deleted: ${task.title}');
  }

  Future<void> assignTask(String taskId, String? userId) async {
    await _dataSource.simulateDelay();
    final task = getTask(taskId);
    if (task != null) {
      final updatedTask = Task(
        id: task.id,
        projectId: task.projectId,
        title: task.title,
        description: task.description,
        status: task.status,
        priority: task.priority,
        assigneeId: userId,
        dueDate: task.dueDate,
        createdAt: task.createdAt,
      );
      await updateTask(updatedTask);
    } else {
      throw Exception('Task not found');
    }
  }

  // ============= USER METHODS =============
  List<User> getUsers() {
    return _dataSource.getUsers();
  }

  List<User> getUsersByOrg(String orgId) {
    final allUsers = _dataSource.getUsers();
    final orgMembers = _dataSource.getOrgMembers();
    final userIds = orgMembers
        .where((member) => member['org_id'] == orgId)
        .map((member) => member['user_id'])
        .toSet();
    return allUsers.where((user) => userIds.contains(user.id)).toList();
  }

  List<Organization> getOrganizations() {
    return _dataSource.getOrganizations();
  }

  Organization? getOrganization(String orgId) {
    return _dataSource.getOrganizations()
        .firstWhere((org) => org.id == orgId);
  }

  User? getUserById(String userId) {
    try {
      return _dataSource.getUsers().firstWhere((user) => user.id == userId);
    } catch (e) {
      return null;
    }
  }

  bool isUserAdmin(String userId, String orgId) {
    if (userId.isEmpty) return false;
    final orgMembers = _dataSource.getOrgMembers();
    final member = orgMembers.firstWhere(
          (m) => m['org_id'] == orgId && m['user_id'] == userId,
      orElse: () => {},
    );
    return member['role'] == 'org_admin';
  }

  void simulateError(String errorType) {
    _dataSource.simulateError(errorType);
  }
}