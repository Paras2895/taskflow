import 'package:assignment/data/models/task.dart';

abstract class TaskEvent {}

class TaskLoad extends TaskEvent {
  final String projectId;
  TaskLoad(this.projectId);
}

class TaskRefresh extends TaskEvent {
  final String projectId;
  TaskRefresh(this.projectId);
}

class TaskCreate extends TaskEvent {
  final Task task;
  final String projectId;
  TaskCreate(this.task, this.projectId);
}

class TaskUpdate extends TaskEvent {
  final Task task;
  final String projectId;
  TaskUpdate(this.task, this.projectId);
}

class TaskDelete extends TaskEvent {
  final String taskId;
  final String projectId;
  TaskDelete(this.taskId, this.projectId);
}

class TaskAssign extends TaskEvent {
  final String taskId;
  final String? userId;
  final String projectId;
  TaskAssign(this.taskId, this.userId, this.projectId);
}

class TaskUpdateStatus extends TaskEvent {
  final String taskId;
  final String status;
  final String projectId;
  TaskUpdateStatus(this.taskId, this.status, this.projectId);
}

class TaskUpdatePriority extends TaskEvent {
  final String taskId;
  final String priority;
  final String projectId;
  TaskUpdatePriority(this.taskId, this.priority, this.projectId);
}
