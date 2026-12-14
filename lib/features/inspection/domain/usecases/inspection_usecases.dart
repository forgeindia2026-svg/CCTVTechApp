import '../entities/inspection_data.dart';
import '../repositories/inspection_repository.dart';

class GetInspectionDataUseCase {
  final InspectionRepository repository;

  const GetInspectionDataUseCase({required this.repository});

  Future<InspectionData> execute(String orderId) async {
    return await repository.getInspectionData(orderId);
  }
}

class SaveInspectionDataUseCase {
  final InspectionRepository repository;

  const SaveInspectionDataUseCase({required this.repository});

  Future<InspectionData> execute(InspectionData data) async {
    return await repository.saveInspectionData(data);
  }
}
