import 'dart:io';
import '../../domain/entities/before_photos_data.dart';
import '../../domain/repositories/before_photos_repository.dart';

class BeforePhotosRepositoryImpl implements BeforePhotosRepository {
  final Map<String, Map<PhotoAreaType, File?>> _store = {};

  @override
  Future<BeforePhotosData> getBeforePhotosData(String orderId) async {
    final orderStore = _store.putIfAbsent(orderId, () => {});

    final items = [
      PhotoCaptureItem(
        areaType: PhotoAreaType.siteOverview,
        label: 'Site Overview',
        isRequired: true,
        file: orderStore[PhotoAreaType.siteOverview],
      ),
      PhotoCaptureItem(
        areaType: PhotoAreaType.installationArea,
        label: 'Installation Area',
        isRequired: true,
        file: orderStore[PhotoAreaType.installationArea],
      ),
      PhotoCaptureItem(
        areaType: PhotoAreaType.existingEquipment,
        label: 'Existing Equipment',
        isRequired: false,
        file: orderStore[PhotoAreaType.existingEquipment],
      ),
      PhotoCaptureItem(
        areaType: PhotoAreaType.wiringConnection,
        label: 'Wiring / Connection Area',
        isRequired: false,
        file: orderStore[PhotoAreaType.wiringConnection],
      ),
    ];

    return BeforePhotosData(
      orderId: orderId,
      items: items,
    );
  }

  @override
  Future<BeforePhotosData> updatePhoto(String orderId, PhotoAreaType areaType, File? file) async {
    final orderStore = _store.putIfAbsent(orderId, () => {});
    if (file == null) {
      orderStore.remove(areaType);
    } else {
      orderStore[areaType] = file;
    }

    return getBeforePhotosData(orderId);
  }

  @override
  Future<void> resetSession(String orderId) async {
    _store.remove(orderId);
  }
}
