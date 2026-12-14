import '../../core/di/injection_container.dart';
import 'data/datasources/profile_remote_datasource.dart';
import 'data/datasources/profile_remote_datasource_impl.dart';
import 'data/repositories/profile_repository_impl.dart';
import 'domain/repositories/profile_repository.dart';
import 'domain/usecases/profile_usecases.dart';
import 'presentation/bloc/profile_bloc.dart';

void initProfileDependencies() {
  // Data Sources
  sl.registerLazySingleton<ProfileRemoteDataSource>(
    () => ProfileRemoteDataSourceImpl(
      apiClient: sl(),
      secureStorageService: sl(),
    ),
  );

  // Repositories
  sl.registerLazySingleton<ProfileRepository>(
    () => ProfileRepositoryImpl(remoteDataSource: sl()),
  );

  // Use Cases
  sl.registerLazySingleton<GetProfileDataUseCase>(
    () => GetProfileDataUseCase(
      repository: sl<ProfileRepository>(),
    ),
  );

  sl.registerLazySingleton<UpdateProfileSettingsUseCase>(
    () => UpdateProfileSettingsUseCase(
      repository: sl<ProfileRepository>(),
    ),
  );

  // BLoC
  sl.registerFactory<ProfileBloc>(
    () => ProfileBloc(
      getProfileDataUseCase: sl<GetProfileDataUseCase>(),
      updateProfileSettingsUseCase: sl<UpdateProfileSettingsUseCase>(),
    ),
  );
}
