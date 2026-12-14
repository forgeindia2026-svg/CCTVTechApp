import '../../domain/entities/installation_data.dart';

abstract class InstallationEvent {
  const InstallationEvent();
}

class FetchInstallationEvent extends InstallationEvent {
  final String orderId;

  const FetchInstallationEvent({required this.orderId});
}

class StartWorkTimerEvent extends InstallationEvent {
  final String orderId;

  const StartWorkTimerEvent({required this.orderId});
}

class PauseWorkTimerEvent extends InstallationEvent {
  final String orderId;

  const PauseWorkTimerEvent({required this.orderId});
}

class ResumeWorkTimerEvent extends InstallationEvent {
  final String orderId;

  const ResumeWorkTimerEvent({required this.orderId});
}

class TickWorkTimerEvent extends InstallationEvent {
  final String orderId;

  const TickWorkTimerEvent({required this.orderId});
}

class UpdateInstallationTaskStatusEvent extends InstallationEvent {
  final String orderId;
  final String taskId;
  final InstallationTaskStatus status;

  const UpdateInstallationTaskStatusEvent({
    required this.orderId,
    required this.taskId,
    required this.status,
  });
}

class ToggleMaterialUsedEvent extends InstallationEvent {
  final String orderId;
  final String materialId;
  final bool isUsed;

  const ToggleMaterialUsedEvent({
    required this.orderId,
    required this.materialId,
    required this.isUsed,
  });
}

class UpdateWorkNoteEvent extends InstallationEvent {
  final String orderId;
  final String note;

  const UpdateWorkNoteEvent({
    required this.orderId,
    required this.note,
  });
}

class SaveInstallationProgressEvent extends InstallationEvent {
  final String orderId;

  const SaveInstallationProgressEvent({required this.orderId});
}

class SubmitInstallationEvent extends InstallationEvent {
  final String orderId;

  const SubmitInstallationEvent({required this.orderId});
}
