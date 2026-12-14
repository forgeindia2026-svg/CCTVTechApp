import '../../core/di/injection_container.dart';
import '../../core/network/api_client.dart';
import 'data/repositories/installation_repository_impl.dart';
import 'domain/repositories/installation_repository.dart';
import 'domain/usecases/installation_usecases.dart';
import 'presentation/bloc/installation_bloc.dart';

void initInstallationDependencies() {
  // Repositories
  sl.registerLazySingleton<InstallationRepository>(
    () => InstallationRepositoryImpl(apiClient: sl<ApiClient>()),
  );

  // Use Cases
  sl.registerLazySingleton<GetInstallationDataUseCase>(
    () => GetInstallationDataUseCase(
      repository: sl<InstallationRepository>(),
    ),
  );

  sl.registerLazySingleton<SaveInstallationDataUseCase>(
    () => SaveInstallationDataUseCase(
      repository: sl<InstallationRepository>(),
    ),
  );

  // BLoC
  sl.registerFactory<InstallationBloc>(
    () => InstallationBloc(
      getInstallationDataUseCase: sl<GetInstallationDataUseCase>(),
      saveInstallationDataUseCase: sl<SaveInstallationDataUseCase>(),
    ),
  );
}
