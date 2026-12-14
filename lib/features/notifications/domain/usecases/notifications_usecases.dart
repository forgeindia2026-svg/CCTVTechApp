import '../entities/notification_item.dart';
import '../repositories/notifications_repository.dart';

class GetNotificationsUseCase {
  final NotificationsRepository repository;

  GetNotificationsUseCase({required this.repository});

  Future<List<NotificationItem>> execute() {
    return repository.getNotifications();
  }
}

class MarkNotificationAsReadUseCase {
  final NotificationsRepository repository;

  MarkNotificationAsReadUseCase({required this.repository});

  Future<void> execute(String id) {
    return repository.markAsRead(id);
  }
}

class MarkAllNotificationsAsReadUseCase {
  final NotificationsRepository repository;

  MarkAllNotificationsAsReadUseCase({required this.repository});

  Future<void> execute() {
    return repository.markAllAsRead();
  }
}

class DeleteNotificationUseCase {
  final NotificationsRepository repository;

  DeleteNotificationUseCase({required this.repository});

  Future<void> execute(String id) {
    return repository.deleteNotification(id);
  }
}

class AddNotificationUseCase {
  final NotificationsRepository repository;

  AddNotificationUseCase({required this.repository});

  Future<NotificationItem> execute(NotificationItem notification) {
    return repository.addNotification(notification);
  }
}
