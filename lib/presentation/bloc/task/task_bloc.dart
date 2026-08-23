import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../data/datasources/mock_data_source.dart';
import '../../../data/repositories/mock_repository.dart';
import '../../../core/services/app_preferences.dart';
import '../../../data/models/task.dart';
import '../../../data/models/user.dart';
import 'task_event.dart';
import 'task_state.dart';

class TaskBloc extends Bloc<TaskEvent, TaskState> {
  // Simple: Create instances directly
  final MockDataSource _dataSource = MockDataSource();
  late final MockRepository _repository;

  TaskBloc() : super(TaskState.initial()) {
    // Initialize
    _dataSource.loadMockData();
    _repository = MockRepository(_dataSource);
    _repository.initialize();

    on<TaskLoad>(_onLoad);
    on<TaskRefresh>(_onRefresh);
    on<TaskCreate>(_onCreate);
    on<TaskUpdate>(_onUpdate);
    on<TaskDelete>(_onDelete);
    on<TaskAssign>(_onAssign);
    on<TaskUpdateStatus>(_onUpdateStatus);
    on<TaskUpdatePriority>(_onUpdatePriority);
  }

  Future<void> _onLoad(TaskLoad event, Emitter<TaskState> emit) async {
    emit(state.copyWith(status: TaskStatus.loading));

    try {
      final tasks = _repository.getTasksForProject(event.projectId);
      final users = _getUsersForProject(event.projectId);

      // Check if user is admin
      final userId = await AppPreferences.getUserId();
      final orgId = await AppPreferences.getOrgId();
      final isAdmin = userId.isNotEmpty && orgId.isNotEmpty &&
          _repository.isUserAdmin(userId, orgId);

      if (tasks.isEmpty) {
        emit(state.copyWith(
          status: TaskStatus.empty,
          users: users,
          isAdmin: isAdmin,
        ));
      } else {
        emit(state.copyWith(
          status: TaskStatus.success,
          tasks: tasks,
          users: users,
          isAdmin: isAdmin,
        ));
      }
    } catch (e) {
      emit(state.copyWith(
        status: TaskStatus.error,
        errorMessage: 'Failed to load tasks: ${e.toString()}',
      ));
    }
  }

  Map<String, User> _getUsersForProject(String projectId) {
    final project = _repository.getProject(projectId);
    if (project == null) return {};

    final users = _repository.getUsersByOrg(project.orgId);
    return {for (var user in users) user.id: user};
  }

  Future<void> _onRefresh(
      TaskRefresh event,
      Emitter<TaskState> emit,
      ) async {
    add(TaskLoad(event.projectId));
  }

  Future<void> _onCreate(
      TaskCreate event,
      Emitter<TaskState> emit,
      ) async {
    try {
      await _repository.createTask(event.task);
      add(TaskLoad(event.projectId));
    } catch (e) {
      emit(state.copyWith(
        status: TaskStatus.error,
        errorMessage: 'Failed to create task: ${e.toString()}',
      ));
    }
  }

  Future<void> _onUpdate(
      TaskUpdate event,
      Emitter<TaskState> emit,
      ) async {
    try {
      await _repository.updateTask(event.task);
      add(TaskLoad(event.projectId));
    } catch (e) {
      emit(state.copyWith(
        status: TaskStatus.error,
        errorMessage: 'Failed to update task: ${e.toString()}',
      ));
    }
  }

  Future<void> _onDelete(
      TaskDelete event,
      Emitter<TaskState> emit,
      ) async {
    try {
      // Check if user is admin
      final userId = await AppPreferences.getUserId();
      final orgId = await AppPreferences.getOrgId();
      if (userId.isEmpty || orgId.isEmpty ||
          !_repository.isUserAdmin(userId, orgId)) {
        emit(state.copyWith(
          status: TaskStatus.error,
          errorMessage: 'Only admins can delete tasks',
        ));
        return;
      }

      await _repository.deleteTask(event.taskId);
      add(TaskLoad(event.projectId));
    } catch (e) {
      emit(state.copyWith(
        status: TaskStatus.error,
        errorMessage: 'Failed to delete task: ${e.toString()}',
      ));
    }
  }

  Future<void> _onAssign(
      TaskAssign event,
      Emitter<TaskState> emit,
      ) async {
    try {
      await _repository.assignTask(event.taskId, event.userId);
      add(TaskLoad(event.projectId));
    } catch (e) {
      emit(state.copyWith(
        status: TaskStatus.error,
        errorMessage: 'Failed to assign task: ${e.toString()}',
      ));
    }
  }

  Future<void> _onUpdateStatus(
      TaskUpdateStatus event,
      Emitter<TaskState> emit,
      ) async {
    try {
      final task = _repository.getTask(event.taskId);
      if (task != null) {
        final updatedTask = Task(
          id: task.id,
          projectId: task.projectId,
          title: task.title,
          description: task.description,
          status: event.status,
          priority: task.priority,
          assigneeId: task.assigneeId,
          dueDate: task.dueDate,
          createdAt: task.createdAt,
        );
        await _repository.updateTask(updatedTask);
        add(TaskLoad(event.projectId));
      }
    } catch (e) {
      emit(state.copyWith(
        status: TaskStatus.error,
        errorMessage: 'Failed to update status: ${e.toString()}',
      ));
    }
  }

  Future<void> _onUpdatePriority(
      TaskUpdatePriority event,
      Emitter<TaskState> emit,
      ) async {
    try {
      final task = _repository.getTask(event.taskId);
      if (task != null) {
        final updatedTask = Task(
          id: task.id,
          projectId: task.projectId,
          title: task.title,
          description: task.description,
          status: task.status,
          priority: event.priority,
          assigneeId: task.assigneeId,
          dueDate: task.dueDate,
          createdAt: task.createdAt,
        );
        await _repository.updateTask(updatedTask);
        add(TaskLoad(event.projectId));
      }
    } catch (e) {
      emit(state.copyWith(
        status: TaskStatus.error,
        errorMessage: 'Failed to update priority: ${e.toString()}',
      ));
    }
  }
}