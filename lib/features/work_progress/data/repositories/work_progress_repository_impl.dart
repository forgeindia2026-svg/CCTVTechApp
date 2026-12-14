import '../../domain/entities/work_progress_data.dart';
import '../../domain/repositories/work_progress_repository.dart';
import '../datasources/work_progress_remote_datasource.dart';

class WorkProgressRepositoryImpl implements WorkProgressRepository {
  final WorkProgressRemoteDataSource remoteDataSource;

  WorkProgressRepositoryImpl({required this.remoteDataSource});

  @override
  Future<WorkProgressData> getWorkProgress(String orderId) {
    return remoteDataSource.fetchWorkProgress(orderId);
  }

  @override
  Future<WorkProgressData> updateWorkStatus(String orderId, WorkStatus newStatus) {
    return remoteDataSource.updateStatus(orderId, newStatus);
  }

  @override
  Future<WorkProgressData> saveTechnicianNote(String orderId, String note) {
    return remoteDataSource.saveNote(orderId, note);
  }
}
