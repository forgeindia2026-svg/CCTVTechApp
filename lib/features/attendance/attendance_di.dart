import 'package:get_it/get_it.dart';
import '../../core/network/api_client.dart';
import '../../core/services/secure_storage_service.dart';
import 'data/datasources/attendance_remote_datasource.dart';
import 'data/repositories/attendance_repository_impl.dart';
import 'domain/repositories/attendance_repository.dart';
import 'domain/usecases/attendance_usecases.dart';
import 'presentation/bloc/attendance_bloc.dart';

final sl = GetIt.instance;

void initAttendanceDependencies() {
  // Data sources
  sl.registerLazySingleton<AttendanceRemoteDataSource>(
    () => AttendanceRemoteDataSourceImpl(
      apiClient: sl<ApiClient>(),
      secureStorage: sl<SecureStorageService>(),
    ),
  );

  // Repositories
  sl.registerLazySingleton<AttendanceRepository>(
    () => AttendanceRepositoryImpl(remoteDataSource: sl()),
  );

  // Use cases
  sl.registerLazySingleton(() => GetTodayAttendanceUseCase(sl()));
  sl.registerLazySingleton(() => PunchInUseCase(sl()));
  sl.registerLazySingleton(() => PunchOutUseCase(sl()));
  sl.registerLazySingleton(() => GetAttendanceHistoryUseCase(sl()));
  // Bloc
  sl.registerFactory(
    () => AttendanceBloc(
      getTodayAttendanceUseCase: sl(),
      punchInUseCase: sl(),
      punchOutUseCase: sl(),
      getAttendanceHistoryUseCase: sl(),
    ),
  );
}
