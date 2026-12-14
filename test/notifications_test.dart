import 'package:flutter_test/flutter_test.dart';
import 'package:sktechapp/features/notifications/data/repositories/notifications_repository_impl.dart';
import 'package:sktechapp/features/notifications/data/services/local_notification_service_impl.dart';
import 'package:sktechapp/features/notifications/domain/entities/notification_item.dart';
import 'package:sktechapp/features/notifications/domain/entities/notification_type.dart';
import 'package:sktechapp/features/notifications/domain/usecases/notifications_usecases.dart';
import 'package:sktechapp/features/notifications/presentation/bloc/notifications_bloc.dart';
import 'package:sktechapp/features/notifications/presentation/bloc/notifications_event.dart';
import 'package:sktechapp/features/notifications/presentation/bloc/notifications_state.dart';

void main() {
  group('Phase 14 — Notifications Unit Tests', () {
    late NotificationsRepositoryImpl repository;
    late LocalNotificationServiceImpl localNotificationService;
    late GetNotificationsUseCase getUseCase;
    late MarkNotificationAsReadUseCase markAsReadUseCase;
    late MarkAllNotificationsAsReadUseCase markAllAsReadUseCase;
    late DeleteNotificationUseCase deleteUseCase;
    late AddNotificationUseCase addUseCase;
    late NotificationsBloc bloc;

    setUp(() {
      repository = NotificationsRepositoryImpl();
      final now = DateTime.now();
      repository.seedNotifications([
        NotificationItem(
          id: 'notif_1',
          title: 'New Installation Assigned',
          message: 'Assignment',
          timestamp: now.subtract(const Duration(minutes: 15)),
          type: NotificationType.jobAssignment,
          isRead: false,
        ),
        NotificationItem(
          id: 'notif_2',
          title: 'Verification Update Pending',
          message: 'Review',
          timestamp: now.subtract(const Duration(hours: 1)),
          type: NotificationType.verificationUpdate,
          isRead: false,
        ),
        NotificationItem(
          id: 'notif_3',
          title: 'Schedule Change Request',
          message: 'Shift',
          timestamp: now.subtract(const Duration(hours: 3)),
          type: NotificationType.scheduleUpdate,
          isRead: false,
        ),
        NotificationItem(
          id: 'notif_4',
          title: 'Daily Report Submitted',
          message: 'Stored',
          timestamp: now.subtract(const Duration(hours: 18)),
          type: NotificationType.dailyReport,
          isRead: true,
        ),
        NotificationItem(
          id: 'notif_5',
          title: 'Admin Support Message',
          message: 'Message',
          timestamp: now.subtract(const Duration(days: 1)),
          type: NotificationType.adminMessage,
          isRead: true,
        ),
        NotificationItem(
          id: 'notif_6',
          title: 'Job Status Updated',
          message: 'Inspection',
          timestamp: now.subtract(const Duration(days: 1, hours: 4)),
          type: NotificationType.jobUpdate,
          isRead: true,
        ),
        NotificationItem(
          id: 'notif_7',
          title: 'New Service Request Available',
          message: 'Job',
          timestamp: now.subtract(const Duration(days: 2)),
          type: NotificationType.newJob,
          isRead: true,
        ),
        NotificationItem(
          id: 'notif_8',
          title: 'System Firmware Notice',
          message: 'Sync',
          timestamp: now.subtract(const Duration(days: 3)),
          type: NotificationType.systemNotification,
          isRead: true,
        ),
      ]);
      localNotificationService = LocalNotificationServiceImpl(repository: repository);
      getUseCase = GetNotificationsUseCase(repository: repository);
      markAsReadUseCase = MarkNotificationAsReadUseCase(repository: repository);
      markAllAsReadUseCase = MarkAllNotificationsAsReadUseCase(repository: repository);
      deleteUseCase = DeleteNotificationUseCase(repository: repository);
      addUseCase = AddNotificationUseCase(repository: repository);

      bloc = NotificationsBloc(
        getNotificationsUseCase: getUseCase,
        markNotificationAsReadUseCase: markAsReadUseCase,
        markAllNotificationsAsReadUseCase: markAllAsReadUseCase,
        deleteNotificationUseCase: deleteUseCase,
        addNotificationUseCase: addUseCase,
      );
    });

    tearDown(() {
      bloc.close();
    });

    test('Fetch initial notifications dataset', () async {
      final items = await getUseCase.execute();

      expect(items.length, 8);
      final unreadCount = items.where((i) => !i.isRead).length;
      expect(unreadCount, 3);
    });

    test('BLoC loads notifications and calculates unread count correctly', () async {
      bloc.add(const FetchNotificationsEvent());

      await expectLater(
        bloc.stream,
        emitsInOrder([
          isA<NotificationsLoadingState>(),
          isA<NotificationsLoadedState>().having(
            (s) => s.notifications.length,
            'notifications length',
            8,
          ).having(
            (s) => s.unreadCount,
            'unread count',
            3,
          ),
        ]),
      );
    });

    test('Mark single notification as read updates state', () async {
      bloc.add(const FetchNotificationsEvent());
      await bloc.stream.firstWhere((s) => s is NotificationsLoadedState);

      bloc.add(const MarkNotificationAsReadEvent('notif_1'));

      await expectLater(
        bloc.stream,
        emits(isA<NotificationsLoadedState>().having(
          (s) => s.unreadCount,
          'unread count after marking one read',
          2,
        )),
      );
    });

    test('Mark all as read sets unread count to 0', () async {
      bloc.add(const FetchNotificationsEvent());
      await bloc.stream.firstWhere((s) => s is NotificationsLoadedState);

      bloc.add(const MarkAllNotificationsAsReadEvent());

      await expectLater(
        bloc.stream,
        emits(isA<NotificationsLoadedState>().having(
          (s) => s.unreadCount,
          'unread count after mark all read',
          0,
        )),
      );
    });

    test('Delete notification removes item from list', () async {
      bloc.add(const FetchNotificationsEvent());
      await bloc.stream.firstWhere((s) => s is NotificationsLoadedState);

      bloc.add(const DeleteNotificationEvent('notif_1'));

      await expectLater(
        bloc.stream,
        emits(isA<NotificationsLoadedState>().having(
          (s) => s.notifications.any((n) => n.id == 'notif_1'),
          'notif_1 removed',
          isFalse,
        ).having(
          (s) => s.notifications.length,
          'total count',
          7,
        )),
      );
    });

    test('Filtering notifications by unread, jobs, and system', () async {
      bloc.add(const FetchNotificationsEvent());
      await bloc.stream.firstWhere((s) => s is NotificationsLoadedState);

      // Unread filter
      bloc.add(const FilterNotificationsEvent(NotificationFilter.unread));
      var state = await bloc.stream.firstWhere((s) => s is NotificationsLoadedState) as NotificationsLoadedState;
      expect(state.filteredNotifications.length, 3);
      expect(state.filteredNotifications.every((n) => !n.isRead), isTrue);

      // Jobs filter
      bloc.add(const FilterNotificationsEvent(NotificationFilter.jobs));
      state = await bloc.stream.firstWhere((s) => s is NotificationsLoadedState) as NotificationsLoadedState;
      expect(state.filteredNotifications.length, 5);

      // System filter
      bloc.add(const FilterNotificationsEvent(NotificationFilter.system));
      state = await bloc.stream.firstWhere((s) => s is NotificationsLoadedState) as NotificationsLoadedState;
      expect(state.filteredNotifications.length, 3);
    });

    test('LocalNotificationService dispatches job status change notifications', () async {
      final notification = await localNotificationService.notifyJobAssigned(
        orderId: '#ORD-99999',
        title: 'New installation assigned',
        message: 'Order #ORD-99999 assigned to technician.',
      );

      expect(notification.type, NotificationType.jobAssignment);
      expect(notification.relatedOrderId, '#ORD-99999');
      expect(notification.isRead, isFalse);

      final reportNotification = await localNotificationService.notifyDailyReportSubmitted(
        reportId: 'REP-101',
        title: 'Daily report submitted successfully',
        message: 'Your end-of-day summary is confirmed.',
      );

      expect(reportNotification.type, NotificationType.dailyReport);

      final completionNotification = await localNotificationService.notifyCompletionSubmitted(
        orderId: '#ORD-99999',
        title: 'Installation submitted for verification',
        message: 'Admin verification pending.',
      );

      expect(completionNotification.type, NotificationType.verificationUpdate);

      final adminNotif = await localNotificationService.notifyAdminVerificationUpdated(
        orderId: '#ORD-99999',
        title: 'Installation verification updated',
        message: 'Verification status approved by Admin.',
      );

      expect(adminNotif.type, NotificationType.verificationUpdate);
    });
  });
}
