import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/services/image_picker_service.dart';
import '../../domain/entities/inspection_data.dart';
import '../../domain/usecases/inspection_usecases.dart';
import 'inspection_event.dart';
import 'inspection_state.dart';

class InspectionBloc extends Bloc<InspectionEvent, InspectionState> {
  final GetInspectionDataUseCase getInspectionDataUseCase;
  final SaveInspectionDataUseCase saveInspectionDataUseCase;
  final ImagePickerService imagePickerService;

  InspectionBloc({
    required this.getInspectionDataUseCase,
    required this.saveInspectionDataUseCase,
    required this.imagePickerService,
  }) : super(const InspectionInitialState()) {
    on<FetchInspectionEvent>(_onFetchInspection);
    on<UpdateChecklistItemStatusEvent>(_onUpdateChecklistItemStatus);
    on<UpdateChecklistItemIssueEvent>(_onUpdateChecklistItemIssue);
    on<CaptureChecklistItemPhotoEvent>(_onCaptureChecklistItemPhoto);
    on<PickChecklistItemPhotoFromGalleryEvent>(_onPickChecklistItemPhotoFromGallery);
    on<RemoveChecklistItemPhotoEvent>(_onRemoveChecklistItemPhoto);
    on<UpdateMaterialStatusEvent>(_onUpdateMaterialStatus);
    on<SubmitInspectionEvent>(_onSubmitInspection);
  }

  Future<void> _onFetchInspection(
    FetchInspectionEvent event,
    Emitter<InspectionState> emit,
  ) async {
    emit(const InspectionLoadingState());
    try {
      final data = await getInspectionDataUseCase.execute(event.orderId);
      emit(InspectionLoadedState(data: data));
    } catch (e) {
      emit(InspectionErrorState(message: e.toString()));
    }
  }

  Future<void> _onUpdateChecklistItemStatus(
    UpdateChecklistItemStatusEvent event,
    Emitter<InspectionState> emit,
  ) async {
    if (state is! InspectionLoadedState && state is! InspectionValidationErrorState && state is! InspectionPermissionDeniedState) return;
    final currentData = _getCurrentData(state);
    if (currentData == null) return;

    final updatedItems = currentData.checklistItems.map((item) {
      if (item.id == event.itemId) {
        return item.copyWith(status: event.status);
      }
      return item;
    }).toList();

    final updatedData = currentData.copyWith(checklistItems: updatedItems);
    emit(InspectionLoadedState(data: updatedData));
  }

  Future<void> _onUpdateChecklistItemIssue(
    UpdateChecklistItemIssueEvent event,
    Emitter<InspectionState> emit,
  ) async {
    final currentData = _getCurrentData(state);
    if (currentData == null) return;

    final updatedItems = currentData.checklistItems.map((item) {
      if (item.id == event.itemId) {
        return item.copyWith(
          issueDescription: event.issueDescription ?? item.issueDescription,
          isMarkedForReview: event.isMarkedForReview ?? item.isMarkedForReview,
        );
      }
      return item;
    }).toList();

    final updatedData = currentData.copyWith(checklistItems: updatedItems);
    emit(InspectionLoadedState(data: updatedData));
  }

  Future<void> _onCaptureChecklistItemPhoto(
    CaptureChecklistItemPhotoEvent event,
    Emitter<InspectionState> emit,
  ) async {
    final currentData = _getCurrentData(state);
    if (currentData == null) return;

    final hasPermission = await imagePickerService.checkAndRequestCameraPermission();
    if (!hasPermission) {
      emit(InspectionPermissionDeniedState(
        data: currentData,
        message: 'Camera permission denied. Please enable camera access in settings.',
      ));
      emit(InspectionLoadedState(data: currentData));
      return;
    }

    final photoFile = await imagePickerService.captureImage();
    if (photoFile != null) {
      final updatedItems = currentData.checklistItems.map((item) {
        if (item.id == event.itemId) {
          return item.copyWith(issuePhoto: photoFile);
        }
        return item;
      }).toList();

      final updatedData = currentData.copyWith(checklistItems: updatedItems);
      emit(InspectionLoadedState(data: updatedData));
    }
  }

  Future<void> _onPickChecklistItemPhotoFromGallery(
    PickChecklistItemPhotoFromGalleryEvent event,
    Emitter<InspectionState> emit,
  ) async {
    final currentData = _getCurrentData(state);
    if (currentData == null) return;

    final photoFile = await imagePickerService.pickImageFromGallery();
    if (photoFile != null) {
      final updatedItems = currentData.checklistItems.map((item) {
        if (item.id == event.itemId) {
          return item.copyWith(issuePhoto: photoFile);
        }
        return item;
      }).toList();

      final updatedData = currentData.copyWith(checklistItems: updatedItems);
      emit(InspectionLoadedState(data: updatedData));
    }
  }

  Future<void> _onRemoveChecklistItemPhoto(
    RemoveChecklistItemPhotoEvent event,
    Emitter<InspectionState> emit,
  ) async {
    final currentData = _getCurrentData(state);
    if (currentData == null) return;

    final updatedItems = currentData.checklistItems.map((item) {
      if (item.id == event.itemId) {
        return item.copyWith(removePhoto: true);
      }
      return item;
    }).toList();

    final updatedData = currentData.copyWith(checklistItems: updatedItems);
    emit(InspectionLoadedState(data: updatedData));
  }

  Future<void> _onUpdateMaterialStatus(
    UpdateMaterialStatusEvent event,
    Emitter<InspectionState> emit,
  ) async {
    final currentData = _getCurrentData(state);
    if (currentData == null) return;

    final updatedMaterials = currentData.materialsItems.map((mat) {
      if (mat.id == event.materialId) {
        return mat.copyWith(status: event.status);
      }
      return mat;
    }).toList();

    final updatedData = currentData.copyWith(materialsItems: updatedMaterials);
    emit(InspectionLoadedState(data: updatedData));
  }

  Future<void> _onSubmitInspection(
    SubmitInspectionEvent event,
    Emitter<InspectionState> emit,
  ) async {
    final currentData = _getCurrentData(state);
    if (currentData == null) return;

    // Validation checks
    final pendingItems = currentData.checklistItems.where((e) => e.status == ChecklistStatus.pending).toList();
    final failedItems = currentData.checklistItems.where((e) => e.status == ChecklistStatus.failed).toList();
    final missingMaterials = currentData.materialsItems.where((e) => e.status == MaterialStatus.missing).toList();

    if (pendingItems.isNotEmpty) {
      emit(InspectionValidationErrorState(
        data: currentData,
        message: 'Please complete all checklist items (${pendingItems.length} pending).',
      ));
      emit(InspectionLoadedState(data: currentData));
      return;
    }

    if (failedItems.isNotEmpty) {
      final failedTitles = failedItems.map((e) => e.title).join(', ');
      emit(InspectionValidationErrorState(
        data: currentData,
        message: 'Cannot proceed: Critical inspection checks failed ($failedTitles).',
      ));
      emit(InspectionLoadedState(data: currentData));
      return;
    }

    if (missingMaterials.isNotEmpty) {
      final missingNames = missingMaterials.map((e) => e.name).join(', ');
      emit(InspectionValidationErrorState(
        data: currentData,
        message: 'Cannot proceed: Required installation materials are missing ($missingNames).',
      ));
      emit(InspectionLoadedState(data: currentData));
      return;
    }

    emit(InspectionSubmittingState(data: currentData));

    try {
      await saveInspectionDataUseCase.execute(currentData);
      emit(InspectionSubmittedState(orderId: event.orderId));
    } catch (e) {
      emit(InspectionErrorState(message: e.toString()));
    }
  }

  InspectionData? _getCurrentData(InspectionState state) {
    if (state is InspectionLoadedState) return state.data;
    if (state is InspectionSubmittingState) return state.data;
    if (state is InspectionValidationErrorState) return state.data;
    if (state is InspectionPermissionDeniedState) return state.data;
    return null;
  }
}
