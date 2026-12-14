import '../../core/di/injection_container.dart';
import 'data/repositories/completion_repository_impl.dart';
import 'domain/repositories/completion_repository.dart';
import 'domain/usecases/completion_usecases.dart';
import 'presentation/bloc/completion_bloc.dart';

void initCompletionDependencies() {
  // Repositories
  sl.registerLazySingleton<CompletionRepository>(
    () => CompletionRepositoryImpl(),
  );

  // Use Cases
  sl.registerLazySingleton<GetCompletionDataUseCase>(
    () => GetCompletionDataUseCase(
      repository: sl<CompletionRepository>(),
    ),
  );

  sl.registerLazySingleton<SubmitCompletionUseCase>(
    () => SubmitCompletionUseCase(
      repository: sl<CompletionRepository>(),
    ),
  );

  // BLoC
  sl.registerFactory<CompletionBloc>(
    () => CompletionBloc(
      getCompletionDataUseCase: sl<GetCompletionDataUseCase>(),
      submitCompletionUseCase: sl<SubmitCompletionUseCase>(),
    ),
  );
}
