import 'dart:convert';
import 'dart:io';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/services/image_picker_service.dart';
import '../../../../core/services/job_photo_upload_service.dart';
import '../../domain/usecases/before_photos_usecases.dart';
import 'before_photos_event.dart';
import 'before_photos_state.dart';

class BeforePhotosBloc extends Bloc<BeforePhotosEvent, BeforePhotosState> {
  final GetBeforePhotosDataUseCase getBeforePhotosDataUseCase;
  final SaveBeforePhotoUseCase saveBeforePhotoUseCase;
  final ImagePickerService imagePickerService;
  final JobPhotoUploadService photoUploadService;

  BeforePhotosBloc({
    required this.getBeforePhotosDataUseCase,
    required this.saveBeforePhotoUseCase,
    required this.imagePickerService,
    required this.photoUploadService,
  }) : super(const BeforePhotosInitialState()) {
    on<FetchBeforePhotosEvent>(_onFetchBeforePhotos);
    on<CapturePhotoEvent>(_onCapturePhoto);
    on<PickPhotoFromGalleryEvent>(_onPickPhotoFromGallery);
    on<RemovePhotoEvent>(_onRemovePhoto);
    on<SubmitBeforePhotosEvent>(_onSubmitBeforePhotos);
  }

  Future<void> _onFetchBeforePhotos(
    FetchBeforePhotosEvent event,
    Emitter<BeforePhotosState> emit,
  ) async {
    emit(const BeforePhotosLoadingState());
    try {
      final data = await getBeforePhotosDataUseCase.execute(event.orderId);
      emit(BeforePhotosLoadedState(data));
    } catch (e) {
      emit(BeforePhotosErrorState(e.toString()));
    }
  }

  Future<void> _onCapturePhoto(
    CapturePhotoEvent event,
    Emitter<BeforePhotosState> emit,
  ) async {
    final hasPermission = await imagePickerService.checkAndRequestCameraPermission();
    if (!hasPermission) {
      emit(const BeforePhotosPermissionDeniedState(
        'Camera permission was denied. Please allow camera access in system settings.',
      ));
      // Re-emit previous loaded state if data exists
      final data = await getBeforePhotosDataUseCase.execute(event.orderId);
      emit(BeforePhotosLoadedState(data));
      return;
    }

    try {
      final File? image = await imagePickerService.captureImage();
      if (image != null) {
        final updatedData = await saveBeforePhotoUseCase.execute(
          event.orderId,
          event.areaType,
          image,
        );
        emit(BeforePhotosLoadedState(updatedData));
      }
    } catch (e) {
      emit(BeforePhotosErrorState('Failed to capture photo: ${e.toString()}'));
    }
  }

  Future<void> _onPickPhotoFromGallery(
    PickPhotoFromGalleryEvent event,
    Emitter<BeforePhotosState> emit,
  ) async {
    try {
      final File? image = await imagePickerService.pickImageFromGallery();
      if (image != null) {
        final updatedData = await saveBeforePhotoUseCase.execute(
          event.orderId,
          event.areaType,
          image,
        );
        emit(BeforePhotosLoadedState(updatedData));
      }
    } catch (e) {
      emit(BeforePhotosErrorState('Failed to pick image from gallery: ${e.toString()}'));
    }
  }

  Future<void> _onRemovePhoto(
    RemovePhotoEvent event,
    Emitter<BeforePhotosState> emit,
  ) async {
    try {
      final updatedData = await saveBeforePhotoUseCase.execute(
        event.orderId,
        event.areaType,
        null,
      );
      emit(BeforePhotosLoadedState(updatedData));
    } catch (e) {
      emit(BeforePhotosErrorState(e.toString()));
    }
  }

  Future<void> _onSubmitBeforePhotos(
    SubmitBeforePhotosEvent event,
    Emitter<BeforePhotosState> emit,
  ) async {
    final data = await getBeforePhotosDataUseCase.execute(event.orderId);
    if (!data.isComplete) {
      emit(BeforePhotosUploadFailedState(data, 'Please capture all required photos before continuing.'));
      return;
    }

    final items = data.items.where((e) => e.file != null).toList();
    final List<String> uploadedUrls = [];
    try {
      for (var i = 0; i < items.length; i++) {
        emit(BeforePhotosUploadingState(current: i + 1, total: items.length));
        final url = await photoUploadService.uploadJobPhoto(
          orderId: event.orderId,
          localPath: items[i].file!.path,
          caption: items[i].label,
          type: JobPhotoType.before,
        );
        uploadedUrls.add(url);
      }
    } catch (e) {
      emit(BeforePhotosUploadFailedState(
        data,
        'Photo upload failed. Please check your internet and try again.',
      ));
      return;
    }

    // Save uploaded before-photos for this visit so they are included in the final Daily Work Status report
    if (uploadedUrls.isNotEmpty) {
      final cleanCode = event.orderId.replaceAll('#', '').trim();
      if (photoUploadService.secureStorageService != null) {
        await photoUploadService.secureStorageService!.write(
          key: 'job_visit_before_photos_$cleanCode',
          value: jsonEncode(uploadedUrls),
        );
        await photoUploadService.secureStorageService!.write(
          key: 'job_session_reset_$cleanCode',
          value: 'false',
        );
        await photoUploadService.secureStorageService!.write(
          key: 'job_stage_$cleanCode',
          value: 'afterPhotos',
        );
      }

      // Immediately sync with Admin Portal Field Reports collection so Admin sees IN_PROGRESS report with Before Photos
      try {
        await photoUploadService.syncFieldReport(
          orderId: event.orderId,
          beforePhotos: uploadedUrls,
          status: 'IN_PROGRESS',
          workDescription: 'Before installation site photos captured. Work in progress.',
        );
      } catch (_) {}
    }

    emit(const BeforePhotosSubmittedState());
  }
}
