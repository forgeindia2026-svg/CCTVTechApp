import '../../domain/entities/after_photos_data.dart';
import '../../domain/repositories/after_photos_repository.dart';

class AfterPhotosRepositoryImpl implements AfterPhotosRepository {
  final Map<String, AfterPhotosData> _cache = {};

  void seedData(String orderId, AfterPhotosData data) {
    _cache[orderId] = data;
  }

  @override
  Future<AfterPhotosData> getAfterPhotosData(String orderId) async {
    if (_cache.containsKey(orderId)) {
      return _cache[orderId]!;
    }

    final initialRequirements = [
      const AfterPhotoRequirement(
        id: 'after_site_overview',
        categoryKey: 'site_overview',
        title: 'Site Overview',
        description: 'Completed site view showing overall installation area',
        isRequired: true,
      ),
      const AfterPhotoRequirement(
        id: 'after_cameras',
        categoryKey: 'cameras',
        title: 'Installed Cameras',
        description: 'Mounting positions and viewing angles of installed cameras',
        isRequired: true,
      ),
      const AfterPhotoRequirement(
        id: 'after_wiring_dvr',
        categoryKey: 'wiring_dvr',
        title: 'Wiring & DVR / NVR Setup',
        description: 'Neat cabling, connectors, power adapter, and recorder setup',
        isRequired: false,
      ),
      const AfterPhotoRequirement(
        id: 'after_live_display',
        categoryKey: 'live_display',
        title: 'Live Display View',
        description: 'Active monitor or mobile app screen showing all working camera feeds',
        isRequired: false,
      ),
    ];

    final initialData = AfterPhotosData(
      orderId: orderId,
      summary: const AfterPhotosSummary(
        title: 'Completed Installation',
        customerName: '',
        location: '',
        completedStages: [],
        status: '',
      ),
      photoRequirements: initialRequirements,
      completionNotes: '',
    );

    _cache[orderId] = initialData;
    return initialData;
  }

  @override
  Future<AfterPhotosData> saveAfterPhotosData(AfterPhotosData data) async {
    _cache[data.orderId] = data;
    return data;
  }

  @override
  Future<void> resetSession(String orderId) async {
    _cache.remove(orderId);
  }
}
