import '../entities/work_progress_data.dart';
import '../repositories/work_progress_repository.dart';

class GetWorkProgressUseCase {
  final WorkProgressRepository repository;

  const GetWorkProgressUseCase({required this.repository});

  Future<WorkProgressData> execute(String orderId) {
    return repository.getWorkProgress(orderId);
  }
}

class UpdateWorkStatusUseCase {
  final WorkProgressRepository repository;

  const UpdateWorkStatusUseCase({required this.repository});

  Future<WorkProgressData> execute(String orderId, WorkStatus newStatus) {
    return repository.updateWorkStatus(orderId, newStatus);
  }
}

class SaveTechnicianNoteUseCase {
  final WorkProgressRepository repository;

  const SaveTechnicianNoteUseCase({required this.repository});

  Future<WorkProgressData> execute(String orderId, String note) {
    return repository.saveTechnicianNote(orderId, note);
  }
}
