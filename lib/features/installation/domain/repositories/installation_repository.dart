import '../entities/installation_data.dart';

abstract class InstallationRepository {
  Future<InstallationData> getInstallationData(String orderId);
  Future<InstallationData> saveInstallationData(InstallationData data);
}
