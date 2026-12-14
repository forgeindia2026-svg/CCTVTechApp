import '../../core/di/injection_container.dart';
import 'data/repositories/notifications_repository_impl.dart';
import 'data/services/local_notification_service_impl.dart';
import 'domain/repositories/notifications_repository.dart';
import 'domain/services/notification_service.dart';
import 'domain/usecases/notifications_usecases.dart';
import 'presentation/bloc/notifications_bloc.dart';

void initNotificationsDependencies() {
  // Repositories & Services
  sl.registerLazySingleton<NotificationsRepository>(
    () => NotificationsRepositoryImpl(),
  );

  sl.registerLazySingleton<NotificationService>(
    () => LocalNotificationServiceImpl(
      repository: sl<NotificationsRepository>(),
    ),
  );

  // Use Cases
  sl.registerLazySingleton<GetNotificationsUseCase>(
    () => GetNotificationsUseCase(
      repository: sl<NotificationsRepository>(),
    ),
  );

  sl.registerLazySingleton<MarkNotificationAsReadUseCase>(
    () => MarkNotificationAsReadUseCase(
      repository: sl<NotificationsRepository>(),
    ),
  );

  sl.registerLazySingleton<MarkAllNotificationsAsReadUseCase>(
    () => MarkAllNotificationsAsReadUseCase(
      repository: sl<NotificationsRepository>(),
    ),
  );

  sl.registerLazySingleton<DeleteNotificationUseCase>(
    () => DeleteNotificationUseCase(
      repository: sl<NotificationsRepository>(),
    ),
  );

  sl.registerLazySingleton<AddNotificationUseCase>(
    () => AddNotificationUseCase(
      repository: sl<NotificationsRepository>(),
    ),
  );

  // BLoC
  sl.registerFactory<NotificationsBloc>(
    () => NotificationsBloc(
      getNotificationsUseCase: sl<GetNotificationsUseCase>(),
      markNotificationAsReadUseCase: sl<MarkNotificationAsReadUseCase>(),
      markAllNotificationsAsReadUseCase: sl<MarkAllNotificationsAsReadUseCase>(),
      deleteNotificationUseCase: sl<DeleteNotificationUseCase>(),
      addNotificationUseCase: sl<AddNotificationUseCase>(),
    ),
  );
}
