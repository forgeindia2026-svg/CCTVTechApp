import '../../domain/entities/notification_item.dart';

enum NotificationFilter { all, unread, jobs, system }

abstract class NotificationsEvent {
  const NotificationsEvent();
}

class FetchNotificationsEvent extends NotificationsEvent {
  const FetchNotificationsEvent();
}

class MarkNotificationAsReadEvent extends NotificationsEvent {
  final String notificationId;

  const MarkNotificationAsReadEvent(this.notificationId);
}

class MarkAllNotificationsAsReadEvent extends NotificationsEvent {
  const MarkAllNotificationsAsReadEvent();
}

class DeleteNotificationEvent extends NotificationsEvent {
  final String notificationId;

  const DeleteNotificationEvent(this.notificationId);
}

class CreateNotificationEvent extends NotificationsEvent {
  final NotificationItem item;

  const CreateNotificationEvent(this.item);
}

class FilterNotificationsEvent extends NotificationsEvent {
  final NotificationFilter filter;

  const FilterNotificationsEvent(this.filter);
}
