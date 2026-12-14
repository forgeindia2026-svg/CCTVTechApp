import '../../domain/entities/installation_data.dart';

abstract class InstallationState {
  const InstallationState();
}

class InstallationInitialState extends InstallationState {
  const InstallationInitialState();
}

class InstallationLoadingState extends InstallationState {
  const InstallationLoadingState();
}

class InstallationLoadedState extends InstallationState {
  final InstallationData data;

  const InstallationLoadedState({required this.data});
}

class InstallationSavingState extends InstallationState {
  final InstallationData data;

  const InstallationSavingState({required this.data});
}

class InstallationSavedState extends InstallationState {
  final InstallationData data;
  final String message;

  const InstallationSavedState({
    required this.data,
    required this.message,
  });
}

class InstallationSubmittingState extends InstallationState {
  final InstallationData data;

  const InstallationSubmittingState({required this.data});
}

class InstallationSubmittedState extends InstallationState {
  final String orderId;

  const InstallationSubmittedState({required this.orderId});
}

class InstallationErrorState extends InstallationState {
  final String message;

  const InstallationErrorState({required this.message});
}

class InstallationValidationErrorState extends InstallationState {
  final InstallationData data;
  final String message;

  const InstallationValidationErrorState({
    required this.data,
    required this.message,
  });
}
