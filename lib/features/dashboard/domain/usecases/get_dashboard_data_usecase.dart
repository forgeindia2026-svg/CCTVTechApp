import '../entities/dashboard_data.dart';
import '../repositories/dashboard_repository.dart';

class GetDashboardDataUseCase {
  final DashboardRepository repository;

  const GetDashboardDataUseCase({required this.repository});

  Future<DashboardData> execute() {
    return repository.getDashboardData();
  }
}
