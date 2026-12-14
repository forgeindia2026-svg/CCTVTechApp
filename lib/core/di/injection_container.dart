import 'package:get_it/get_it.dart';
import '../../features/after_photos/after_photos_di.dart';
import '../../features/attendance/attendance_di.dart';

import '../../features/auth/auth_di.dart';
import '../../features/before_photos/before_photos_di.dart';
import '../../features/dashboard/dashboard_di.dart';
import '../../features/inspection/inspection_di.dart';
import '../../features/installation/installation_di.dart';
import '../../features/completion/completion_di.dart';
import '../../features/notifications/notifications_di.dart';
import '../../features/jobs/jobs_di.dart';
import '../../features/profile/profile_di.dart';
import '../../features/work_progress/work_progress_di.dart';
import '../../features/expenses/expenses_di.dart';
import '../network/api_client.dart';
import '../network/auth_interceptor.dart';
import '../network/dio_api_client.dart';
import '../services/flutter_secure_storage_service.dart';
import '../services/secure_storage_service.dart';
import '../services/location_service.dart';
import '../services/image_picker_service.dart';
import '../services/flutter_image_picker_service_impl.dart';

final GetIt sl = GetIt.instance;

Future<void> initDependencyInjection() async {
  // Core Services
  sl.registerLazySingleton<SecureStorageService>(
    () => FlutterSecureStorageServiceImpl(),
  );

  if (!sl.isRegistered<LocationService>()) {
    sl.registerLazySingleton<LocationService>(() => LocationServiceImpl());
  }

  if (!sl.isRegistered<ImagePickerService>()) {
    sl.registerLazySingleton<ImagePickerService>(() => FlutterImagePickerServiceImpl());
  }

  // Interceptors & Network Clients
  sl.registerLazySingleton<AuthInterceptor>(
    () => AuthInterceptor(sl<SecureStorageService>()),
  );

  sl.registerLazySingleton<ApiClient>(
    () => DioApiClient(sl<AuthInterceptor>()),
  );

  // Initialize Feature Modules
  initAuthDependencies();
  initDashboardDependencies();
  initJobsModule(sl);
  initWorkProgressDependencies();
  initBeforePhotosDependencies();
  initInspectionDependencies();
  initInstallationDependencies();
  initAfterPhotosDependencies();
  initCompletionDependencies();
  initNotificationsDependencies();
  initProfileDependencies();
  initAttendanceDependencies();
  initExpensesDependencies();
}



