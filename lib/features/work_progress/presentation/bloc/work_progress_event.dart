import 'package:flutter/foundation.dart';
import '../../domain/entities/work_progress_data.dart';

@immutable
abstract class WorkProgressEvent {
  const WorkProgressEvent();
}

class FetchWorkProgressEvent extends WorkProgressEvent {
  final String orderId;

  const FetchWorkProgressEvent({required this.orderId});
}

class UpdateWorkStatusEvent extends WorkProgressEvent {
  final String orderId;
  final WorkStatus newStatus;

  const UpdateWorkStatusEvent({
    required this.orderId,
    required this.newStatus,
  });
}

class SaveWorkNoteEvent extends WorkProgressEvent {
  final String orderId;
  final String note;

  const SaveWorkNoteEvent({
    required this.orderId,
    required this.note,
  });
}
