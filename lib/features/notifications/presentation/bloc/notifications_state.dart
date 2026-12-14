import '../../domain/entities/notification_item.dart';
import 'notifications_event.dart';

abstract class NotificationsState {
  const NotificationsState();
}

class NotificationsInitialState extends NotificationsState {
  const NotificationsInitialState();
}

class NotificationsLoadingState extends NotificationsState {
  const NotificationsLoadingState();
}

class NotificationsLoadedState extends NotificationsState {
  final List<NotificationItem> notifications;
  final List<NotificationItem> filteredNotifications;
  final int unreadCount;
  final NotificationFilter currentFilter;

  const NotificationsLoadedState({
    required this.notifications,
    required this.filteredNotifications,
    required this.unreadCount,
    this.currentFilter = NotificationFilter.all,
  });
}

class NotificationsEmptyState extends NotificationsState {
  final NotificationFilter currentFilter;

  const NotificationsEmptyState({this.currentFilter = NotificationFilter.all});
}

class NotificationsErrorState extends NotificationsState {
  final String message;

  const NotificationsErrorState(this.message);
}
