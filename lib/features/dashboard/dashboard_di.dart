import '../../core/di/injection_container.dart';
import 'data/datasources/dashboard_remote_datasource.dart';
import 'data/datasources/dashboard_remote_datasource_impl.dart';
import 'data/repositories/dashboard_repository_impl.dart';
import 'domain/repositories/dashboard_repository.dart';
import 'domain/usecases/get_dashboard_data_usecase.dart';
import 'presentation/bloc/dashboard_bloc.dart';

void initDashboardDependencies() {
  // Data Sources
  sl.registerLazySingleton<DashboardRemoteDataSource>(
    () => DashboardRemoteDataSourceImpl(
      apiClient: sl(),
      secureStorageService: sl(),
    ),
  );

  // Repositories
  sl.registerLazySingleton<DashboardRepository>(
    () => DashboardRepositoryImpl(
      remoteDataSource: sl<DashboardRemoteDataSource>(),
    ),
  );

  // Use Cases
  sl.registerLazySingleton<GetDashboardDataUseCase>(
    () => GetDashboardDataUseCase(
      repository: sl<DashboardRepository>(),
    ),
  );

  // BLoC
  sl.registerFactory<DashboardBloc>(
    () => DashboardBloc(
      getDashboardDataUseCase: sl<GetDashboardDataUseCase>(),
    ),
  );
}
