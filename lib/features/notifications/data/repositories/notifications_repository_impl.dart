import '../../domain/entities/notification_item.dart';
import '../../domain/repositories/notifications_repository.dart';

class NotificationsRepositoryImpl implements NotificationsRepository {
  final List<NotificationItem> _notifications = [];

  void seedNotifications(List<NotificationItem> items) {
    _notifications.clear();
    _notifications.addAll(items);
  }

  @override
  Future<List<NotificationItem>> getNotifications() async {
    return List.unmodifiable(_notifications);
  }

  @override
  Future<void> markAsRead(String notificationId) async {
    final index = _notifications.indexWhere((n) => n.id == notificationId);
    if (index != -1) {
      _notifications[index] = _notifications[index].copyWith(isRead: true);
    }
  }

  @override
  Future<void> markAllAsRead() async {
    for (int i = 0; i < _notifications.length; i++) {
      _notifications[i] = _notifications[i].copyWith(isRead: true);
    }
  }

  @override
  Future<void> deleteNotification(String notificationId) async {
    _notifications.removeWhere((n) => n.id == notificationId);
  }

  @override
  Future<NotificationItem> addNotification(NotificationItem notification) async {
    _notifications.insert(0, notification);
    return notification;
  }
}
