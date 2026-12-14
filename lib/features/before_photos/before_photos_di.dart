import '../../core/di/injection_container.dart';
import '../../core/network/api_client.dart';
import '../../core/services/flutter_image_picker_service_impl.dart';
import '../../core/services/image_picker_service.dart';
import '../../core/services/job_photo_upload_service.dart';
import '../../core/services/secure_storage_service.dart';
import 'data/repositories/before_photos_repository_impl.dart';
import 'domain/repositories/before_photos_repository.dart';
import 'domain/usecases/before_photos_usecases.dart';
import 'presentation/bloc/before_photos_bloc.dart';

void initBeforePhotosDependencies() {
  // Core Image Picker Service
  if (!sl.isRegistered<ImagePickerService>()) {
    sl.registerLazySingleton<ImagePickerService>(
      () => FlutterImagePickerServiceImpl(),
    );
  }

  // Job Photo Upload Service (AWS S3 + MongoDB)
  if (!sl.isRegistered<JobPhotoUploadService>()) {
    sl.registerLazySingleton<JobPhotoUploadService>(
      () => JobPhotoUploadService(
        apiClient: sl<ApiClient>(),
        secureStorageService: sl<SecureStorageService>(),
      ),
    );
  }

  // Repositories
  sl.registerLazySingleton<BeforePhotosRepository>(
    () => BeforePhotosRepositoryImpl(),
  );

  // Use Cases
  sl.registerLazySingleton<GetBeforePhotosDataUseCase>(
    () => GetBeforePhotosDataUseCase(
      repository: sl<BeforePhotosRepository>(),
    ),
  );
  sl.registerLazySingleton<SaveBeforePhotoUseCase>(
    () => SaveBeforePhotoUseCase(
      repository: sl<BeforePhotosRepository>(),
    ),
  );

  // BLoC
  sl.registerFactory<BeforePhotosBloc>(
    () => BeforePhotosBloc(
      getBeforePhotosDataUseCase: sl<GetBeforePhotosDataUseCase>(),
      saveBeforePhotoUseCase: sl<SaveBeforePhotoUseCase>(),
      imagePickerService: sl<ImagePickerService>(),
      photoUploadService: sl<JobPhotoUploadService>(),
    ),
  );
}
