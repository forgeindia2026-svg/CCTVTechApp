import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/entities/installation_data.dart';
import '../../domain/usecases/installation_usecases.dart';
import 'installation_event.dart';
import 'installation_state.dart';

class InstallationBloc extends Bloc<InstallationEvent, InstallationState> {
  final GetInstallationDataUseCase getInstallationDataUseCase;
  final SaveInstallationDataUseCase saveInstallationDataUseCase;
  Timer? _timerTicker;

  InstallationBloc({
    required this.getInstallationDataUseCase,
    required this.saveInstallationDataUseCase,
  }) : super(const InstallationInitialState()) {
    on<FetchInstallationEvent>(_onFetchInstallation);
    on<StartWorkTimerEvent>(_onStartWorkTimer);
    on<PauseWorkTimerEvent>(_onPauseWorkTimer);
    on<ResumeWorkTimerEvent>(_onResumeWorkTimer);
    on<TickWorkTimerEvent>(_onTickWorkTimer);
    on<UpdateInstallationTaskStatusEvent>(_onUpdateTaskStatus);
    on<ToggleMaterialUsedEvent>(_onToggleMaterialUsed);
    on<UpdateWorkNoteEvent>(_onUpdateWorkNote);
    on<SaveInstallationProgressEvent>(_onSaveProgress);
    on<SubmitInstallationEvent>(_onSubmitInstallation);
  }

  @override
  Future<void> close() {
    _timerTicker?.cancel();
    return super.close();
  }

  Future<void> _onFetchInstallation(
    FetchInstallationEvent event,
    Emitter<InstallationState> emit,
  ) async {
    emit(const InstallationLoadingState());
    try {
      final data = await getInstallationDataUseCase.execute(event.orderId);
      if (data.timerData.status == WorkTimerStatus.running) {
        _startTimerTicker(event.orderId);
      }
      emit(InstallationLoadedState(data: data));
    } catch (e) {
      emit(InstallationErrorState(message: e.toString()));
    }
  }

  Future<void> _onStartWorkTimer(
    StartWorkTimerEvent event,
    Emitter<InstallationState> emit,
  ) async {
    final currentData = _getCurrentData(state);
    if (currentData == null) return;

    final updatedTimer = currentData.timerData.copyWith(
      status: WorkTimerStatus.running,
    );
    final updatedData = currentData.copyWith(timerData: updatedTimer);
    _startTimerTicker(event.orderId);
    emit(InstallationLoadedState(data: updatedData));
  }

  Future<void> _onPauseWorkTimer(
    PauseWorkTimerEvent event,
    Emitter<InstallationState> emit,
  ) async {
    final currentData = _getCurrentData(state);
    if (currentData == null) return;

    _timerTicker?.cancel();
    final updatedTimer = currentData.timerData.copyWith(
      status: WorkTimerStatus.paused,
    );
    final updatedData = currentData.copyWith(timerData: updatedTimer);
    emit(InstallationLoadedState(data: updatedData));
  }

  Future<void> _onResumeWorkTimer(
    ResumeWorkTimerEvent event,
    Emitter<InstallationState> emit,
  ) async {
    final currentData = _getCurrentData(state);
    if (currentData == null) return;

    final updatedTimer = currentData.timerData.copyWith(
      status: WorkTimerStatus.running,
    );
    final updatedData = currentData.copyWith(timerData: updatedTimer);
    _startTimerTicker(event.orderId);
    emit(InstallationLoadedState(data: updatedData));
  }

  void _onTickWorkTimer(
    TickWorkTimerEvent event,
    Emitter<InstallationState> emit,
  ) {
    final currentData = _getCurrentData(state);
    if (currentData == null) return;
    if (currentData.timerData.status != WorkTimerStatus.running) return;

    final updatedTimer = currentData.timerData.copyWith(
      elapsedSeconds: currentData.timerData.elapsedSeconds + 1,
    );
    final updatedData = currentData.copyWith(timerData: updatedTimer);
    emit(InstallationLoadedState(data: updatedData));
  }

  Future<void> _onUpdateTaskStatus(
    UpdateInstallationTaskStatusEvent event,
    Emitter<InstallationState> emit,
  ) async {
    final currentData = _getCurrentData(state);
    if (currentData == null) return;

    final updatedTasks = currentData.tasks.map((task) {
      if (task.id == event.taskId) {
        return task.copyWith(status: event.status);
      }
      return task;
    }).toList();

    final updatedData = currentData.copyWith(tasks: updatedTasks);
    emit(InstallationLoadedState(data: updatedData));
  }

  Future<void> _onToggleMaterialUsed(
    ToggleMaterialUsedEvent event,
    Emitter<InstallationState> emit,
  ) async {
    final currentData = _getCurrentData(state);
    if (currentData == null) return;

    final updatedMaterials = currentData.materials.map((mat) {
      if (mat.id == event.materialId) {
        return mat.copyWith(isUsed: event.isUsed);
      }
      return mat;
    }).toList();

    final updatedData = currentData.copyWith(materials: updatedMaterials);
    emit(InstallationLoadedState(data: updatedData));
  }

  Future<void> _onUpdateWorkNote(
    UpdateWorkNoteEvent event,
    Emitter<InstallationState> emit,
  ) async {
    final currentData = _getCurrentData(state);
    if (currentData == null) return;

    final updatedData = currentData.copyWith(workNote: event.note);
    emit(InstallationLoadedState(data: updatedData));
  }

  Future<void> _onSaveProgress(
    SaveInstallationProgressEvent event,
    Emitter<InstallationState> emit,
  ) async {
    final currentData = _getCurrentData(state);
    if (currentData == null) return;

    emit(InstallationSavingState(data: currentData));
    try {
      final savedData = await saveInstallationDataUseCase.execute(currentData);
      emit(InstallationSavedState(
        data: savedData,
        message: 'Installation progress saved successfully.',
      ));
      emit(InstallationLoadedState(data: savedData));
    } catch (e) {
      emit(InstallationErrorState(message: e.toString()));
    }
  }

  Future<void> _onSubmitInstallation(
    SubmitInstallationEvent event,
    Emitter<InstallationState> emit,
  ) async {
    final currentData = _getCurrentData(state);
    if (currentData == null) return;

    if (!currentData.isReadyForAfterPhotos) {
      final pendingCount = currentData.tasks.where((t) => t.isRequired && t.status != InstallationTaskStatus.completed).length;
      emit(InstallationValidationErrorState(
        data: currentData,
        message: 'Cannot continue to After Photos: $pendingCount required installation tasks are incomplete.',
      ));
      emit(InstallationLoadedState(data: currentData));
      return;
    }

    emit(InstallationSubmittingState(data: currentData));
    try {
      await saveInstallationDataUseCase.execute(currentData);
      emit(InstallationSubmittedState(orderId: event.orderId));
    } catch (e) {
      emit(InstallationErrorState(message: e.toString()));
    }
  }

  void _startTimerTicker(String orderId) {
    _timerTicker?.cancel();
    _timerTicker = Timer.periodic(const Duration(seconds: 1), (_) {
      add(TickWorkTimerEvent(orderId: orderId));
    });
  }

  InstallationData? _getCurrentData(InstallationState state) {
    if (state is InstallationLoadedState) return state.data;
    if (state is InstallationSavingState) return state.data;
    if (state is InstallationSavedState) return state.data;
    if (state is InstallationSubmittingState) return state.data;
    if (state is InstallationValidationErrorState) return state.data;
    return null;
  }
}
