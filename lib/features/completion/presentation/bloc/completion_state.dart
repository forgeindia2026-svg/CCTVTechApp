import '../../domain/entities/completion_data.dart';

abstract class CompletionState {
  const CompletionState();
}

class CompletionInitialState extends CompletionState {
  const CompletionInitialState();
}

class CompletionLoadingState extends CompletionState {
  const CompletionLoadingState();
}

class CompletionReadyState extends CompletionState {
  final CompletionData data;

  const CompletionReadyState(this.data);
}

class CompletionValidationErrorState extends CompletionState {
  final CompletionData data;
  final String errorMessage;

  const CompletionValidationErrorState({
    required this.data,
    required this.errorMessage,
  });
}

class CompletionSubmittingState extends CompletionState {
  final CompletionData data;

  const CompletionSubmittingState(this.data);
}

class CompletionSubmittedState extends CompletionState {
  final CompletionData data;

  const CompletionSubmittedState(this.data);
}

class CompletionErrorState extends CompletionState {
  final String message;

  const CompletionErrorState(this.message);
}
