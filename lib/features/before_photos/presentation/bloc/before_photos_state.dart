import 'package:flutter/foundation.dart';
import '../../domain/entities/before_photos_data.dart';

@immutable
abstract class BeforePhotosState {
  const BeforePhotosState();
}

class BeforePhotosInitialState extends BeforePhotosState {
  const BeforePhotosInitialState();
}

class BeforePhotosLoadingState extends BeforePhotosState {
  const BeforePhotosLoadingState();
}

class BeforePhotosLoadedState extends BeforePhotosState {
  final BeforePhotosData data;

  const BeforePhotosLoadedState(this.data);
}

class BeforePhotosPermissionDeniedState extends BeforePhotosState {
  final String message;

  const BeforePhotosPermissionDeniedState(this.message);
}

class BeforePhotosErrorState extends BeforePhotosState {
  final String message;

  const BeforePhotosErrorState(this.message);
}

class BeforePhotosSubmittedState extends BeforePhotosState {
  const BeforePhotosSubmittedState();
}

/// Photos are being uploaded to the AWS backend.
class BeforePhotosUploadingState extends BeforePhotosState {
  final int current;
  final int total;

  const BeforePhotosUploadingState({required this.current, required this.total});
}

/// Upload failed - keeps showing the loaded content, listener shows a snackbar.
class BeforePhotosUploadFailedState extends BeforePhotosLoadedState {
  final String message;

  const BeforePhotosUploadFailedState(super.data, this.message);
}
