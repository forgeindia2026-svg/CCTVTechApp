import '../../domain/entities/inspection_data.dart';

abstract class InspectionState {
  const InspectionState();
}

class InspectionInitialState extends InspectionState {
  const InspectionInitialState();
}

class InspectionLoadingState extends InspectionState {
  const InspectionLoadingState();
}

class InspectionLoadedState extends InspectionState {
  final InspectionData data;

  const InspectionLoadedState({required this.data});
}

class InspectionSubmittingState extends InspectionState {
  final InspectionData data;

  const InspectionSubmittingState({required this.data});
}

class InspectionSubmittedState extends InspectionState {
  final String orderId;

  const InspectionSubmittedState({required this.orderId});
}

class InspectionErrorState extends InspectionState {
  final String message;

  const InspectionErrorState({required this.message});
}

class InspectionValidationErrorState extends InspectionState {
  final InspectionData data;
  final String message;

  const InspectionValidationErrorState({
    required this.data,
    required this.message,
  });
}

class InspectionPermissionDeniedState extends InspectionState {
  final InspectionData data;
  final String message;

  const InspectionPermissionDeniedState({
    required this.data,
    required this.message,
  });
}
