class TaskNotification {
  final String id;
  final String userId;
  final String type;
  final String taskId;
  final String message;
  final bool read;
  final String createdAt;

  TaskNotification({
    required this.id,
    required this.userId,
    required this.type,
    required this.taskId,
    required this.message,
    required this.read,
    required this.createdAt,
  });

  factory TaskNotification.fromJson(Map<String, dynamic> json) {
    print("📢 Parsing notification: $json");
    return TaskNotification(
      id: json['id']?.toString() ?? '',
      userId: json['user_id']?.toString() ?? '',
      type: json['type']?.toString() ?? '',
      taskId: json['task_id']?.toString() ?? '',
      message: json['message']?.toString() ?? '',
      read: json['read'] ?? false,
      createdAt: json['created_at']?.toString() ?? DateTime.now().toIso8601String(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user_id': userId,
      'type': type,
      'task_id': taskId,
      'message': message,
      'read': read,
      'created_at': createdAt,
    };
  }
}