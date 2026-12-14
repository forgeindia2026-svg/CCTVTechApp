import '../../domain/entities/inspection_data.dart';
import '../../domain/repositories/inspection_repository.dart';

class InspectionRepositoryImpl implements InspectionRepository {
  final Map<String, InspectionData> _cache = {};

  void seedData(String orderId, InspectionData data) {
    _cache[orderId] = data;
  }

  @override
  Future<InspectionData> getInspectionData(String orderId) async {
    if (_cache.containsKey(orderId)) {
      return _cache[orderId]!;
    }

    final initialData = InspectionData(
      orderId: orderId,
      siteInfo: const SiteInfo(
        customerName: '',
        installationType: '',
        siteAddress: '',
        inspectionStatus: 'Pending',
      ),
      checklistItems: const [],
      materialsItems: const [],
    );

    _cache[orderId] = initialData;
    return initialData;
  }

  @override
  Future<InspectionData> saveInspectionData(InspectionData data) async {
    final updatedSiteInfo = data.siteInfo.copyWith(
      inspectionStatus: data.summary.isReadyForInstallation
          ? 'Passed'
          : (data.summary.failed > 0 || data.summary.missingMaterials > 0
              ? 'Requires Attention'
              : 'In Progress'),
    );

    final updatedData = data.copyWith(siteInfo: updatedSiteInfo);
    _cache[data.orderId] = updatedData;
    return updatedData;
  }
}
