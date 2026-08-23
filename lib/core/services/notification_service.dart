import '../../data/datasources/mock_data_source.dart';
import '../../data/models/notification.dart';

class NotificationService {
  // ✅ Use singleton
  final MockDataSource _dataSource = MockDataSource();

  List<TaskNotification> getNotificationsForUser(String userId) {
    print("🔍 Getting notifications for user: $userId");

    // ✅ Ensure data is loaded
    _dataSource.loadMockData();

    // ✅ Get all notifications
    final allNotifications = _dataSource.getNotifications();
    print("📢 Total notifications in mock: ${allNotifications.length}");

    // ✅ Filter by userId
    final userNotifications = allNotifications
        .where((n) => n.userId == userId)
        .toList();

    print("📢 Notifications for $userId: ${userNotifications.length}");
    for (var n in userNotifications) {
      print("  - ${n.message} (read: ${n.read})");
    }

    return userNotifications
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
  }

  List<TaskNotification> getUnreadNotifications(String userId) {
    return getNotificationsForUser(userId).where((n) => !n.read).toList();
  }

  TaskNotification? markAsRead(String notificationId) {
    // ✅ Ensure data is loaded
    _dataSource.loadMockData();

    final allNotifications = _dataSource.getNotifications();
    final notification = allNotifications.firstWhere(
          (n) => n.id == notificationId,
      orElse: () => throw Exception('Notification not found'),
    );
    return TaskNotification(
      id: notification.id,
      userId: notification.userId,
      type: notification.type,
      taskId: notification.taskId,
      message: notification.message,
      read: true,
      createdAt: notification.createdAt,
    );
  }

  int getUnreadCount(String userId) {
    return getUnreadNotifications(userId).length;
  }
}