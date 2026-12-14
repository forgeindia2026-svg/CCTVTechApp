import '../entities/after_photos_data.dart';

abstract class AfterPhotosRepository {
  Future<AfterPhotosData> getAfterPhotosData(String orderId);
  Future<AfterPhotosData> saveAfterPhotosData(AfterPhotosData data);
  Future<void> resetSession(String orderId);
}
