import 'dart:io';
import '../entities/before_photos_data.dart';

abstract class BeforePhotosRepository {
  Future<BeforePhotosData> getBeforePhotosData(String orderId);
  Future<BeforePhotosData> updatePhoto(String orderId, PhotoAreaType areaType, File? file);
  Future<void> resetSession(String orderId);
}
