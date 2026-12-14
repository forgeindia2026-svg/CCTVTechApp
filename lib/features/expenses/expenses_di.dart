import 'package:get_it/get_it.dart';
import '../../core/network/api_client.dart';
import '../../core/services/secure_storage_service.dart';
import 'data/datasources/expenses_remote_datasource.dart';
import 'data/repositories/expenses_repository_impl.dart';
import 'domain/repositories/expenses_repository.dart';
import 'domain/usecases/expense_usecases.dart';
import 'presentation/bloc/expenses_bloc.dart';

final sl = GetIt.instance;

void initExpensesDependencies() {
  // Data Sources
  if (!sl.isRegistered<ExpensesRemoteDataSource>()) {
    sl.registerLazySingleton<ExpensesRemoteDataSource>(
      () => ExpensesRemoteDataSourceImpl(
        apiClient: sl<ApiClient>(),
        secureStorage: sl<SecureStorageService>(),
      ),
    );
  }

  // Repositories
  if (!sl.isRegistered<ExpensesRepository>()) {
    sl.registerLazySingleton<ExpensesRepository>(
      () => ExpensesRepositoryImpl(remoteDataSource: sl()),
    );
  }

  // Use Cases
  if (!sl.isRegistered<GetMyExpensesUseCase>()) {
    sl.registerLazySingleton(() => GetMyExpensesUseCase(sl()));
  }
  if (!sl.isRegistered<ClaimExpenseUseCase>()) {
    sl.registerLazySingleton(() => ClaimExpenseUseCase(sl()));
  }

  // BLoC
  sl.registerFactory(
    () => ExpensesBloc(
      getMyExpensesUseCase: sl(),
      claimExpenseUseCase: sl(),
    ),
  );
}
