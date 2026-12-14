import '../entities/notification_item.dart';
import '../entities/notification_type.dart';

abstract class NotificationService {
  Future<NotificationItem> notifyJobAssigned({
    required String orderId,
    required String title,
    required String message,
  });

  Future<NotificationItem> notifyDailyReportSubmitted({
    required String reportId,
    required String title,
    required String message,
  });

  Future<NotificationItem> notifyCompletionSubmitted({
    required String orderId,
    required String title,
    required String message,
  });

  Future<NotificationItem> notifyAdminVerificationUpdated({
    required String orderId,
    required String title,
    required String message,
  });

  Future<NotificationItem> dispatchNotification({
    required String title,
    required String message,
    required NotificationType type,
    String? relatedOrderId,
    String? targetRoute,
  });
}
