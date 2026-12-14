import '../entities/inspection_data.dart';

abstract class InspectionRepository {
  Future<InspectionData> getInspectionData(String orderId);
  Future<InspectionData> saveInspectionData(InspectionData data);
}
