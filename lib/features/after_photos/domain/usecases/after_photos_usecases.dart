import '../entities/after_photos_data.dart';
import '../repositories/after_photos_repository.dart';

class GetAfterPhotosDataUseCase {
  final AfterPhotosRepository repository;

  const GetAfterPhotosDataUseCase({required this.repository});

  Future<AfterPhotosData> execute(String orderId) async {
    return await repository.getAfterPhotosData(orderId);
  }
}

class SaveAfterPhotosDataUseCase {
  final AfterPhotosRepository repository;

  const SaveAfterPhotosDataUseCase({required this.repository});

  Future<AfterPhotosData> execute(AfterPhotosData data) async {
    return await repository.saveAfterPhotosData(data);
  }
}
