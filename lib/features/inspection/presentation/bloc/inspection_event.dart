import '../../domain/entities/inspection_data.dart';

abstract class InspectionEvent {
  const InspectionEvent();
}

class FetchInspectionEvent extends InspectionEvent {
  final String orderId;

  const FetchInspectionEvent({required this.orderId});
}

class UpdateChecklistItemStatusEvent extends InspectionEvent {
  final String orderId;
  final String itemId;
  final ChecklistStatus status;

  const UpdateChecklistItemStatusEvent({
    required this.orderId,
    required this.itemId,
    required this.status,
  });
}

class UpdateChecklistItemIssueEvent extends InspectionEvent {
  final String orderId;
  final String itemId;
  final String? issueDescription;
  final bool? isMarkedForReview;

  const UpdateChecklistItemIssueEvent({
    required this.orderId,
    required this.itemId,
    this.issueDescription,
    this.isMarkedForReview,
  });
}

class CaptureChecklistItemPhotoEvent extends InspectionEvent {
  final String orderId;
  final String itemId;

  const CaptureChecklistItemPhotoEvent({
    required this.orderId,
    required this.itemId,
  });
}

class PickChecklistItemPhotoFromGalleryEvent extends InspectionEvent {
  final String orderId;
  final String itemId;

  const PickChecklistItemPhotoFromGalleryEvent({
    required this.orderId,
    required this.itemId,
  });
}

class RemoveChecklistItemPhotoEvent extends InspectionEvent {
  final String orderId;
  final String itemId;

  const RemoveChecklistItemPhotoEvent({
    required this.orderId,
    required this.itemId,
  });
}

class UpdateMaterialStatusEvent extends InspectionEvent {
  final String orderId;
  final String materialId;
  final MaterialStatus status;

  const UpdateMaterialStatusEvent({
    required this.orderId,
    required this.materialId,
    required this.status,
  });
}

class SubmitInspectionEvent extends InspectionEvent {
  final String orderId;

  const SubmitInspectionEvent({required this.orderId});
}
