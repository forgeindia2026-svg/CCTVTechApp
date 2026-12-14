import 'package:get_it/get_it.dart';
import '../../core/network/api_client.dart';
import '../../core/services/secure_storage_service.dart';
import 'data/datasources/jobs_remote_datasource.dart';
import 'data/repositories/jobs_repository_impl.dart';
import 'presentation/bloc/jobs_bloc.dart';

void initJobsModule(GetIt sl) {
  // Data Source
  sl.registerLazySingleton<JobsRemoteDataSource>(
    () => JobsRemoteDataSourceImpl(
      apiClient: sl<ApiClient>(),
      secureStorageService: sl<SecureStorageService>(),
    ),
  );

  // Repository
  sl.registerLazySingleton<JobsRepository>(
    () => JobsRepositoryImpl(remoteDataSource: sl<JobsRemoteDataSource>()),
  );

  // Bloc
  sl.registerFactory<JobsBloc>(
    () => JobsBloc(repository: sl<JobsRepository>()),
  );
}
