import '../entities/work_progress_data.dart';

abstract class WorkProgressRepository {
  Future<WorkProgressData> getWorkProgress(String orderId);
  Future<WorkProgressData> updateWorkStatus(String orderId, WorkStatus newStatus);
  Future<WorkProgressData> saveTechnicianNote(String orderId, String note);
}
