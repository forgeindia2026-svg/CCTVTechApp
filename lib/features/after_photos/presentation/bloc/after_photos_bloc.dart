import 'dart:convert';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/services/image_picker_service.dart';
import '../../../../core/services/job_photo_upload_service.dart';
import '../../domain/entities/after_photos_data.dart';
import '../../domain/usecases/after_photos_usecases.dart';
import 'after_photos_event.dart';
import 'after_photos_state.dart';

class AfterPhotosBloc extends Bloc<AfterPhotosEvent, AfterPhotosState> {
  final GetAfterPhotosDataUseCase getAfterPhotosDataUseCase;
  final SaveAfterPhotosDataUseCase saveAfterPhotosDataUseCase;
  final ImagePickerService imagePickerService;
  final JobPhotoUploadService? photoUploadService;

  AfterPhotosBloc({
    required this.getAfterPhotosDataUseCase,
    required this.saveAfterPhotosDataUseCase,
    required this.imagePickerService,
    this.photoUploadService,
  }) : super(const AfterPhotosInitialState()) {
    on<FetchAfterPhotosEvent>(_onFetchAfterPhotos);
    on<CaptureAfterPhotoEvent>(_onCaptureAfterPhoto);
    on<PickAfterPhotoFromGalleryEvent>(_onPickAfterPhotoFromGallery);
    on<DeleteAfterPhotoEvent>(_onDeleteAfterPhoto);
    on<UpdateCompletionNotesEvent>(_onUpdateCompletionNotes);
    on<SubmitAfterPhotosEvent>(_onSubmitAfterPhotos);
  }

  Future<void> _onFetchAfterPhotos(
    FetchAfterPhotosEvent event,
    Emitter<AfterPhotosState> emit,
  ) async {
    emit(const AfterPhotosLoadingState());
    try {
      final data = await getAfterPhotosDataUseCase.execute(event.orderId);
      emit(AfterPhotosLoadedState(data: data));
    } catch (e) {
      emit(AfterPhotosErrorState(message: e.toString()));
    }
  }

  Future<void> _onCaptureAfterPhoto(
    CaptureAfterPhotoEvent event,
    Emitter<AfterPhotosState> emit,
  ) async {
    final currentData = _getCurrentData(state);
    if (currentData == null) return;

    try {
      final hasPermission = await imagePickerService.checkAndRequestCameraPermission();
      if (!hasPermission) {
        emit(AfterPhotosPermissionDeniedState(
          data: currentData,
          message: 'Camera permission denied. Please enable camera access in app settings.',
        ));
        emit(AfterPhotosLoadedState(data: currentData));
        return;
      }

      final file = await imagePickerService.captureImage();
      if (file != null) {
        final updatedRequirements = currentData.photoRequirements.map((req) {
          if (req.id == event.categoryId) {
            return req.copyWith(imagePath: file.path);
          }
          return req;
        }).toList();

        final updatedData = currentData.copyWith(photoRequirements: updatedRequirements);
        await saveAfterPhotosDataUseCase.execute(updatedData);
        emit(AfterPhotosLoadedState(data: updatedData));
      }
    } catch (e) {
      emit(AfterPhotosErrorState(message: 'Failed to capture photo: ${e.toString()}'));
      emit(AfterPhotosLoadedState(data: currentData));
    }
  }

  Future<void> _onPickAfterPhotoFromGallery(
    PickAfterPhotoFromGalleryEvent event,
    Emitter<AfterPhotosState> emit,
  ) async {
    final currentData = _getCurrentData(state);
    if (currentData == null) return;

    try {
      final file = await imagePickerService.pickImageFromGallery();
      if (file != null) {
        final updatedRequirements = currentData.photoRequirements.map((req) {
          if (req.id == event.categoryId) {
            return req.copyWith(imagePath: file.path);
          }
          return req;
        }).toList();

        final updatedData = currentData.copyWith(photoRequirements: updatedRequirements);
        await saveAfterPhotosDataUseCase.execute(updatedData);
        emit(AfterPhotosLoadedState(data: updatedData));
      }
    } catch (e) {
      emit(AfterPhotosErrorState(message: 'Failed to select photo: ${e.toString()}'));
      emit(AfterPhotosLoadedState(data: currentData));
    }
  }

  Future<void> _onDeleteAfterPhoto(
    DeleteAfterPhotoEvent event,
    Emitter<AfterPhotosState> emit,
  ) async {
    final currentData = _getCurrentData(state);
    if (currentData == null) return;

    final updatedRequirements = currentData.photoRequirements.map((req) {
      if (req.id == event.categoryId) {
        return req.copyWith(clearImagePath: true);
      }
      return req;
    }).toList();

    final updatedData = currentData.copyWith(photoRequirements: updatedRequirements);
    await saveAfterPhotosDataUseCase.execute(updatedData);
    emit(AfterPhotosLoadedState(data: updatedData));
  }

  Future<void> _onUpdateCompletionNotes(
    UpdateCompletionNotesEvent event,
    Emitter<AfterPhotosState> emit,
  ) async {
    final currentData = _getCurrentData(state);
    if (currentData == null) return;

    final updatedData = currentData.copyWith(completionNotes: event.notes);
    emit(AfterPhotosLoadedState(data: updatedData));
  }

  Future<void> _onSubmitAfterPhotos(
    SubmitAfterPhotosEvent event,
    Emitter<AfterPhotosState> emit,
  ) async {
    final currentData = _getCurrentData(state);
    if (currentData == null) return;

    if (!currentData.isReadyForCompletion) {
      emit(AfterPhotosValidationErrorState(
        data: currentData,
        message: 'Cannot continue to Completion: Please capture all ${currentData.requiredCount} required photos and enter completion notes.',
      ));
      emit(AfterPhotosLoadedState(data: currentData));
      return;
    }

    emit(AfterPhotosSubmittingState(data: currentData));
    try {
      final List<String> uploadedUrls = [];
      if (photoUploadService != null) {
        final capturedRequirements = currentData.photoRequirements
            .where((req) => req.hasCaptured && !req.imagePath!.startsWith('assets/'))
            .toList();

        for (var req in capturedRequirements) {
          final url = await photoUploadService!.uploadJobPhoto(
            orderId: event.orderId,
            localPath: req.imagePath!,
            caption: req.title,
            type: JobPhotoType.after,
          );
          uploadedUrls.add(url);
        }

        final cleanCode = event.orderId.replaceAll('#', '').trim();
        // Save uploaded after-photos for this visit so they are included in the final Daily Work Status report
        if (uploadedUrls.isNotEmpty && photoUploadService?.secureStorageService != null) {
          await photoUploadService!.secureStorageService!.write(
            key: 'job_visit_after_photos_$cleanCode',
            value: jsonEncode(uploadedUrls),
          );

          try {
            List<String> currentBefore = [];
            final storedBefore = await photoUploadService!.secureStorageService!.read(key: 'job_visit_before_photos_$cleanCode');
            if (storedBefore != null && storedBefore.isNotEmpty) {
              final parsed = jsonDecode(storedBefore);
              if (parsed is List) currentBefore = parsed.map((e) => e.toString()).toList();
            }

            await photoUploadService!.syncFieldReport(
              orderId: event.orderId,
              beforePhotos: currentBefore,
              afterPhotos: uploadedUrls,
              status: 'IN_PROGRESS',
              workDescription: 'After installation completion photos captured. Pending final customer signoff.',
            );
          } catch (_) {}
        }
      }

      final cleanCode = event.orderId.replaceAll('#', '').trim();
      if (photoUploadService?.secureStorageService != null) {
        await photoUploadService!.secureStorageService!.write(
          key: 'job_stage_$cleanCode',
          value: 'workStatus',
        );
      }

      await saveAfterPhotosDataUseCase.execute(currentData);
      emit(AfterPhotosSubmittedState(orderId: event.orderId));
    } catch (e) {
      emit(AfterPhotosValidationErrorState(
        data: currentData,
        message: 'Photo upload failed. Please check internet and try again.',
      ));
      emit(AfterPhotosLoadedState(data: currentData));
    }
  }

  AfterPhotosData? _getCurrentData(AfterPhotosState state) {
    if (state is AfterPhotosLoadedState) return state.data;
    if (state is AfterPhotosSubmittingState) return state.data;
    if (state is AfterPhotosValidationErrorState) return state.data;
    if (state is AfterPhotosPermissionDeniedState) return state.data;
    return null;
  }
}
