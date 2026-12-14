import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/entities/completion_data.dart';
import '../../domain/usecases/completion_usecases.dart';
import 'completion_event.dart';
import 'completion_state.dart';

class CompletionBloc extends Bloc<CompletionEvent, CompletionState> {
  final GetCompletionDataUseCase getCompletionDataUseCase;
  final SubmitCompletionUseCase submitCompletionUseCase;

  CompletionData? _currentData;

  CompletionBloc({
    required this.getCompletionDataUseCase,
    required this.submitCompletionUseCase,
  }) : super(const CompletionInitialState()) {
    on<FetchCompletionDataEvent>(_onFetchCompletionData);
    on<ToggleVerificationChecklistItemEvent>(_onToggleChecklistItem);
    on<UpdateCompletionNotesEvent>(_onUpdateCompletionNotes);
    on<UpdateCustomerHandoverEvent>(_onUpdateCustomerHandover);
    on<SubmitCompletionForVerificationEvent>(_onSubmitCompletion);
    on<ResetCompletionSubmissionEvent>(_onResetSubmission);
  }

  Future<void> _onFetchCompletionData(
    FetchCompletionDataEvent event,
    Emitter<CompletionState> emit,
  ) async {
    emit(const CompletionLoadingState());
    try {
      final data = await getCompletionDataUseCase.execute(event.orderId);
      _currentData = data;
      if (data.isSubmitted) {
        emit(CompletionSubmittedState(data));
      } else {
        emit(CompletionReadyState(data));
      }
    } catch (e) {
      emit(CompletionErrorState('Failed to load completion data: ${e.toString()}'));
    }
  }

  void _onToggleChecklistItem(
    ToggleVerificationChecklistItemEvent event,
    Emitter<CompletionState> emit,
  ) {
    if (_currentData == null) return;

    final updatedChecklist = _currentData!.checklistItems.map((item) {
      if (item.id == event.itemId) {
        return item.copyWith(isCompleted: event.isCompleted);
      }
      return item;
    }).toList();

    _currentData = _currentData!.copyWith(checklistItems: updatedChecklist);
    emit(CompletionReadyState(_currentData!));
  }

  void _onUpdateCompletionNotes(
    UpdateCompletionNotesEvent event,
    Emitter<CompletionState> emit,
  ) {
    if (_currentData == null) return;

    final updatedNotes = _currentData!.notes.copyWith(
      summary: event.summary,
      issuesEncountered: event.issues,
      additionalNotes: event.notes,
      recommendedFollowUp: event.followUp,
    );

    _currentData = _currentData!.copyWith(notes: updatedNotes);
    emit(CompletionReadyState(_currentData!));
  }

  void _onUpdateCustomerHandover(
    UpdateCustomerHandoverEvent event,
    Emitter<CompletionState> emit,
  ) {
    if (_currentData == null) return;

    final updatedHandover = _currentData!.handoverInfo.copyWith(
      status: event.status,
      customerRemarks: event.customerRemarks,
    );

    _currentData = _currentData!.copyWith(handoverInfo: updatedHandover);
    emit(CompletionReadyState(_currentData!));
  }

  Future<void> _onSubmitCompletion(
    SubmitCompletionForVerificationEvent event,
    Emitter<CompletionState> emit,
  ) async {
    if (_currentData == null) return;

    // Handle duplicate submission safely
    if (_currentData!.isSubmitted) {
      emit(CompletionSubmittedState(_currentData!));
      return;
    }

    // Validate required checklist items
    if (!_currentData!.areRequiredChecklistItemsCompleted) {
      emit(CompletionValidationErrorState(
        data: _currentData!,
        errorMessage: 'validationChecklistError',
      ));
      emit(CompletionReadyState(_currentData!));
      return;
    }

    // Validate required after photos
    if (!_currentData!.isAfterPhotosValidated) {
      emit(CompletionValidationErrorState(
        data: _currentData!,
        errorMessage: 'validationAfterPhotosError',
      ));
      emit(CompletionReadyState(_currentData!));
      return;
    }

    // Validate completion summary info
    if (!_currentData!.isCompletionNotesValidated) {
      emit(CompletionValidationErrorState(
        data: _currentData!,
        errorMessage: 'validationNotesError',
      ));
      emit(CompletionReadyState(_currentData!));
      return;
    }

    emit(CompletionSubmittingState(_currentData!));

    try {
      final submittedData = await submitCompletionUseCase.execute(_currentData!);
      _currentData = submittedData;
      emit(CompletionSubmittedState(submittedData));
    } catch (e) {
      emit(CompletionErrorState('Submission failed: ${e.toString()}'));
    }
  }

  void _onResetSubmission(
    ResetCompletionSubmissionEvent event,
    Emitter<CompletionState> emit,
  ) {
    if (_currentData != null) {
      emit(CompletionReadyState(_currentData!));
    }
  }
}
