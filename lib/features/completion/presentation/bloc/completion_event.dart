import '../../domain/entities/customer_handover.dart';

abstract class CompletionEvent {
  const CompletionEvent();
}

class FetchCompletionDataEvent extends CompletionEvent {
  final String orderId;

  const FetchCompletionDataEvent({required this.orderId});
}

class ToggleVerificationChecklistItemEvent extends CompletionEvent {
  final String orderId;
  final String itemId;
  final bool isCompleted;

  const ToggleVerificationChecklistItemEvent({
    required this.orderId,
    required this.itemId,
    required this.isCompleted,
  });
}

class UpdateCompletionNotesEvent extends CompletionEvent {
  final String orderId;
  final String? summary;
  final String? issues;
  final String? notes;
  final String? followUp;

  const UpdateCompletionNotesEvent({
    required this.orderId,
    this.summary,
    this.issues,
    this.notes,
    this.followUp,
  });
}

class UpdateCustomerHandoverEvent extends CompletionEvent {
  final String orderId;
  final HandoverStatus? status;
  final String? customerRemarks;

  const UpdateCustomerHandoverEvent({
    required this.orderId,
    this.status,
    this.customerRemarks,
  });
}

class SubmitCompletionForVerificationEvent extends CompletionEvent {
  final String orderId;

  const SubmitCompletionForVerificationEvent({required this.orderId});
}

class ResetCompletionSubmissionEvent extends CompletionEvent {
  const ResetCompletionSubmissionEvent();
}
