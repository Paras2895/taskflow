import 'package:assignment/data/models/task.dart';
import 'package:assignment/data/models/user.dart';

enum TaskStatus { initial, loading, success, empty, error }

class TaskState {
  final TaskStatus status;
  final List<Task> tasks;
  final String? errorMessage;
  final bool isAdmin;
  final Map<String, User>? users;

  TaskState({
    required this.status,
    this.tasks = const [],
    this.errorMessage,
    this.isAdmin = false,
    this.users,
  });

  factory TaskState.initial() {
    return TaskState(status: TaskStatus.initial);
  }

  TaskState copyWith({
    TaskStatus? status,
    List<Task>? tasks,
    String? errorMessage,
    bool? isAdmin,
    Map<String, User>? users,
  }) {
    return TaskState(
      status: status ?? this.status,
      tasks: tasks ?? this.tasks,
      errorMessage: errorMessage ?? this.errorMessage,
      isAdmin: isAdmin ?? this.isAdmin,
      users: users ?? this.users,
    );
  }
}