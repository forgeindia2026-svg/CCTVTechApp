import '../../domain/entities/notification_item.dart';
import '../../domain/entities/notification_type.dart';
import '../../domain/repositories/notifications_repository.dart';
import '../../domain/services/notification_service.dart';

class LocalNotificationServiceImpl implements NotificationService {
  final NotificationsRepository repository;

  LocalNotificationServiceImpl({required this.repository});

  @override
  Future<NotificationItem> notifyJobAssigned({
    required String orderId,
    required String title,
    required String message,
  }) {
    return dispatchNotification(
      title: title,
      message: message,
      type: NotificationType.jobAssignment,
      relatedOrderId: orderId,
      targetRoute: '/order-details',
    );
  }

  @override
  Future<NotificationItem> notifyDailyReportSubmitted({
    required String reportId,
    required String title,
    required String message,
  }) {
    return dispatchNotification(
      title: title,
      message: message,
      type: NotificationType.dailyReport,
      targetRoute: '/reports',
    );
  }

  @override
  Future<NotificationItem> notifyCompletionSubmitted({
    required String orderId,
    required String title,
    required String message,
  }) {
    return dispatchNotification(
      title: title,
      message: message,
      type: NotificationType.verificationUpdate,
      relatedOrderId: orderId,
      targetRoute: '/completion',
    );
  }

  @override
  Future<NotificationItem> notifyAdminVerificationUpdated({
    required String orderId,
    required String title,
    required String message,
  }) {
    return dispatchNotification(
      title: title,
      message: message,
      type: NotificationType.verificationUpdate,
      relatedOrderId: orderId,
      targetRoute: '/completion',
    );
  }

  @override
  Future<NotificationItem> dispatchNotification({
    required String title,
    required String message,
    required NotificationType type,
    String? relatedOrderId,
    String? targetRoute,
  }) async {
    final item = NotificationItem(
      id: 'notif_${DateTime.now().millisecondsSinceEpoch}',
      title: title,
      message: message,
      timestamp: DateTime.now(),
      type: type,
      isRead: false,
      relatedOrderId: relatedOrderId,
      targetRoute: targetRoute,
    );

    return repository.addNotification(item);
  }
}
