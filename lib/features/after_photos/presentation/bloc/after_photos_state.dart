import '../../domain/entities/after_photos_data.dart';

abstract class AfterPhotosState {
  const AfterPhotosState();
}

class AfterPhotosInitialState extends AfterPhotosState {
  const AfterPhotosInitialState();
}

class AfterPhotosLoadingState extends AfterPhotosState {
  const AfterPhotosLoadingState();
}

class AfterPhotosLoadedState extends AfterPhotosState {
  final AfterPhotosData data;

  const AfterPhotosLoadedState({required this.data});
}

class AfterPhotosSubmittingState extends AfterPhotosState {
  final AfterPhotosData data;

  const AfterPhotosSubmittingState({required this.data});
}

class AfterPhotosSubmittedState extends AfterPhotosState {
  final String orderId;

  const AfterPhotosSubmittedState({required this.orderId});
}

class AfterPhotosErrorState extends AfterPhotosState {
  final String message;

  const AfterPhotosErrorState({required this.message});
}

class AfterPhotosValidationErrorState extends AfterPhotosState {
  final AfterPhotosData data;
  final String message;

  const AfterPhotosValidationErrorState({
    required this.data,
    required this.message,
  });
}

class AfterPhotosPermissionDeniedState extends AfterPhotosState {
  final AfterPhotosData data;
  final String message;

  const AfterPhotosPermissionDeniedState({
    required this.data,
    required this.message,
  });
}
