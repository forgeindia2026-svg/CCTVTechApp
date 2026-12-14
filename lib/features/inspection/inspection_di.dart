import '../../core/di/injection_container.dart';
import '../../core/services/flutter_image_picker_service_impl.dart';
import '../../core/services/image_picker_service.dart';
import 'data/repositories/inspection_repository_impl.dart';
import 'domain/repositories/inspection_repository.dart';
import 'domain/usecases/inspection_usecases.dart';
import 'presentation/bloc/inspection_bloc.dart';

void initInspectionDependencies() {
  if (!sl.isRegistered<ImagePickerService>()) {
    sl.registerLazySingleton<ImagePickerService>(
      () => FlutterImagePickerServiceImpl(),
    );
  }

  sl.registerLazySingleton<InspectionRepository>(
    () => InspectionRepositoryImpl(),
  );

  sl.registerLazySingleton<GetInspectionDataUseCase>(
    () => GetInspectionDataUseCase(
      repository: sl<InspectionRepository>(),
    ),
  );

  sl.registerLazySingleton<SaveInspectionDataUseCase>(
    () => SaveInspectionDataUseCase(
      repository: sl<InspectionRepository>(),
    ),
  );

  sl.registerFactory<InspectionBloc>(
    () => InspectionBloc(
      getInspectionDataUseCase: sl<GetInspectionDataUseCase>(),
      saveInspectionDataUseCase: sl<SaveInspectionDataUseCase>(),
      imagePickerService: sl<ImagePickerService>(),
    ),
  );
}
