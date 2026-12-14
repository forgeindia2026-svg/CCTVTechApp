import '../../core/di/injection_container.dart';

import 'data/datasources/work_progress_remote_datasource_impl.dart';
import 'data/datasources/work_progress_remote_datasource.dart';
import 'data/repositories/work_progress_repository_impl.dart';
import 'domain/repositories/work_progress_repository.dart';
import 'domain/usecases/work_progress_usecases.dart';
import 'presentation/bloc/work_progress_bloc.dart';

void initWorkProgressDependencies() {
  // Data Sources
  sl.registerLazySingleton<WorkProgressRemoteDataSource>(
    () => WorkProgressRemoteDataSourceImpl(
      apiClient: sl(),
      secureStorageService: sl(),
    ),
  );

  // Repositories
  sl.registerLazySingleton<WorkProgressRepository>(
    () => WorkProgressRepositoryImpl(
      remoteDataSource: sl<WorkProgressRemoteDataSource>(),
    ),
  );

  // Use Cases
  sl.registerLazySingleton<GetWorkProgressUseCase>(
    () => GetWorkProgressUseCase(
      repository: sl<WorkProgressRepository>(),
    ),
  );
  sl.registerLazySingleton<UpdateWorkStatusUseCase>(
    () => UpdateWorkStatusUseCase(
      repository: sl<WorkProgressRepository>(),
    ),
  );
  sl.registerLazySingleton<SaveTechnicianNoteUseCase>(
    () => SaveTechnicianNoteUseCase(
      repository: sl<WorkProgressRepository>(),
    ),
  );

  // BLoC
  sl.registerFactory<WorkProgressBloc>(
    () => WorkProgressBloc(
      getWorkProgressUseCase: sl<GetWorkProgressUseCase>(),
      updateWorkStatusUseCase: sl<UpdateWorkStatusUseCase>(),
      saveTechnicianNoteUseCase: sl<SaveTechnicianNoteUseCase>(),
    ),
  );
}
