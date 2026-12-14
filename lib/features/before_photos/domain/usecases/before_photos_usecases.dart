import 'dart:io';
import '../entities/before_photos_data.dart';
import '../repositories/before_photos_repository.dart';

class GetBeforePhotosDataUseCase {
  final BeforePhotosRepository repository;

  const GetBeforePhotosDataUseCase({required this.repository});

  Future<BeforePhotosData> execute(String orderId) {
    return repository.getBeforePhotosData(orderId);
  }
}

class SaveBeforePhotoUseCase {
  final BeforePhotosRepository repository;

  const SaveBeforePhotoUseCase({required this.repository});

  Future<BeforePhotosData> execute(String orderId, PhotoAreaType areaType, File? file) {
    return repository.updatePhoto(orderId, areaType, file);
  }
}
