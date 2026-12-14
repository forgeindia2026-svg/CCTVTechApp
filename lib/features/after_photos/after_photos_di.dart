import '../../core/di/injection_container.dart';
import '../../core/services/image_picker_service.dart';
import '../../core/services/job_photo_upload_service.dart';
import 'data/repositories/after_photos_repository_impl.dart';
import 'domain/repositories/after_photos_repository.dart';
import 'domain/usecases/after_photos_usecases.dart';
import 'presentation/bloc/after_photos_bloc.dart';

void initAfterPhotosDependencies() {
  // Repositories
  sl.registerLazySingleton<AfterPhotosRepository>(
    () => AfterPhotosRepositoryImpl(),
  );

  // Use Cases
  sl.registerLazySingleton<GetAfterPhotosDataUseCase>(
    () => GetAfterPhotosDataUseCase(
      repository: sl<AfterPhotosRepository>(),
    ),
  );

  sl.registerLazySingleton<SaveAfterPhotosDataUseCase>(
    () => SaveAfterPhotosDataUseCase(
      repository: sl<AfterPhotosRepository>(),
    ),
  );

  // BLoC
  sl.registerFactory<AfterPhotosBloc>(
    () => AfterPhotosBloc(
      getAfterPhotosDataUseCase: sl<GetAfterPhotosDataUseCase>(),
      saveAfterPhotosDataUseCase: sl<SaveAfterPhotosDataUseCase>(),
      imagePickerService: sl<ImagePickerService>(),
      photoUploadService: sl<JobPhotoUploadService>(),
    ),
  );
}
