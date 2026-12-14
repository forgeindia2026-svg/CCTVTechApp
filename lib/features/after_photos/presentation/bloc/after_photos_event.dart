abstract class AfterPhotosEvent {
  const AfterPhotosEvent();
}

class FetchAfterPhotosEvent extends AfterPhotosEvent {
  final String orderId;

  const FetchAfterPhotosEvent({required this.orderId});
}

class CaptureAfterPhotoEvent extends AfterPhotosEvent {
  final String orderId;
  final String categoryId;

  const CaptureAfterPhotoEvent({
    required this.orderId,
    required this.categoryId,
  });
}

class PickAfterPhotoFromGalleryEvent extends AfterPhotosEvent {
  final String orderId;
  final String categoryId;

  const PickAfterPhotoFromGalleryEvent({
    required this.orderId,
    required this.categoryId,
  });
}

class DeleteAfterPhotoEvent extends AfterPhotosEvent {
  final String orderId;
  final String categoryId;

  const DeleteAfterPhotoEvent({
    required this.orderId,
    required this.categoryId,
  });
}

class UpdateCompletionNotesEvent extends AfterPhotosEvent {
  final String orderId;
  final String notes;

  const UpdateCompletionNotesEvent({
    required this.orderId,
    required this.notes,
  });
}

class SubmitAfterPhotosEvent extends AfterPhotosEvent {
  final String orderId;

  const SubmitAfterPhotosEvent({required this.orderId});
}
