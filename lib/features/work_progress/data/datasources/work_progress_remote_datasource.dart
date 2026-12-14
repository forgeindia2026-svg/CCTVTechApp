import '../../domain/entities/work_progress_data.dart';

abstract class WorkProgressRemoteDataSource {
  Future<WorkProgressData> fetchWorkProgress(String orderId);
  Future<WorkProgressData> updateStatus(String orderId, WorkStatus status);
  Future<WorkProgressData> saveNote(String orderId, String note);
}
