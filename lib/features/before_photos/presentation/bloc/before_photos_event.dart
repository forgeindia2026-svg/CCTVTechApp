import 'package:flutter/foundation.dart';
import '../../domain/entities/before_photos_data.dart';

@immutable
abstract class BeforePhotosEvent {
  const BeforePhotosEvent();
}

class FetchBeforePhotosEvent extends BeforePhotosEvent {
  final String orderId;

  const FetchBeforePhotosEvent({required this.orderId});
}

class CapturePhotoEvent extends BeforePhotosEvent {
  final String orderId;
  final PhotoAreaType areaType;

  const CapturePhotoEvent({
    required this.orderId,
    required this.areaType,
  });
}

class PickPhotoFromGalleryEvent extends BeforePhotosEvent {
  final String orderId;
  final PhotoAreaType areaType;

  const PickPhotoFromGalleryEvent({
    required this.orderId,
    required this.areaType,
  });
}

class RemovePhotoEvent extends BeforePhotosEvent {
  final String orderId;
  final PhotoAreaType areaType;

  const RemovePhotoEvent({
    required this.orderId,
    required this.areaType,
  });
}

class SubmitBeforePhotosEvent extends BeforePhotosEvent {
  final String orderId;

  const SubmitBeforePhotosEvent({required this.orderId});
}
