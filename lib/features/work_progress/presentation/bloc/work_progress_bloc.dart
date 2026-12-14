import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/usecases/work_progress_usecases.dart';
import 'work_progress_event.dart';
import 'work_progress_state.dart';

class WorkProgressBloc extends Bloc<WorkProgressEvent, WorkProgressState> {
  final GetWorkProgressUseCase getWorkProgressUseCase;
  final UpdateWorkStatusUseCase updateWorkStatusUseCase;
  final SaveTechnicianNoteUseCase saveTechnicianNoteUseCase;

  WorkProgressBloc({
    required this.getWorkProgressUseCase,
    required this.updateWorkStatusUseCase,
    required this.saveTechnicianNoteUseCase,
  }) : super(const WorkProgressInitialState()) {
    on<FetchWorkProgressEvent>(_onFetchWorkProgress);
    on<UpdateWorkStatusEvent>(_onUpdateWorkStatus);
    on<SaveWorkNoteEvent>(_onSaveWorkNote);
  }

  Future<void> _onFetchWorkProgress(
    FetchWorkProgressEvent event,
    Emitter<WorkProgressState> emit,
  ) async {
    emit(const WorkProgressLoadingState());
    try {
      final data = await getWorkProgressUseCase.execute(event.orderId);
      emit(WorkProgressLoadedState(data));
    } catch (e) {
      emit(WorkProgressErrorState(e.toString()));
    }
  }

  Future<void> _onUpdateWorkStatus(
    UpdateWorkStatusEvent event,
    Emitter<WorkProgressState> emit,
  ) async {
    if (state is WorkProgressLoadedState) {
      final currentStatus = (state as WorkProgressLoadedState).data.workStatus;
      if (currentStatus == event.newStatus) return;
    }

    emit(const WorkProgressLoadingState());
    try {
      final updatedData = await updateWorkStatusUseCase.execute(
        event.orderId,
        event.newStatus,
      );
      emit(WorkProgressLoadedState(updatedData));
    } catch (e) {
      emit(WorkProgressErrorState(e.toString()));
    }
  }

  Future<void> _onSaveWorkNote(
    SaveWorkNoteEvent event,
    Emitter<WorkProgressState> emit,
  ) async {
    try {
      final updatedData = await saveTechnicianNoteUseCase.execute(
        event.orderId,
        event.note,
      );
      emit(WorkProgressLoadedState(updatedData));
    } catch (e) {
      emit(WorkProgressErrorState(e.toString()));
    }
  }
}
