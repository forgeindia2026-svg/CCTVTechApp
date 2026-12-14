import '../entities/installation_data.dart';
import '../repositories/installation_repository.dart';

class GetInstallationDataUseCase {
  final InstallationRepository repository;

  const GetInstallationDataUseCase({required this.repository});

  Future<InstallationData> execute(String orderId) async {
    return await repository.getInstallationData(orderId);
  }
}

class SaveInstallationDataUseCase {
  final InstallationRepository repository;

  const SaveInstallationDataUseCase({required this.repository});

  Future<InstallationData> execute(InstallationData data) async {
    return await repository.saveInstallationData(data);
  }
}
