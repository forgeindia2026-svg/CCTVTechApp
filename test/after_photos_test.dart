import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:sktechapp/core/services/image_picker_service.dart';
import 'package:sktechapp/features/after_photos/data/repositories/after_photos_repository_impl.dart';
import 'package:sktechapp/features/after_photos/domain/entities/after_photos_data.dart';
import 'package:sktechapp/features/after_photos/domain/usecases/after_photos_usecases.dart';

import 'package:sktechapp/features/after_photos/presentation/bloc/after_photos_bloc.dart';
import 'package:sktechapp/features/after_photos/presentation/bloc/after_photos_event.dart';
import 'package:sktechapp/features/after_photos/presentation/bloc/after_photos_state.dart';

class MockImagePickerService implements ImagePickerService {
  @override
  Future<bool> checkAndRequestCameraPermission() async => true;

  @override
  Future<File?> captureImage() async => File('assets/mock/after_captured.jpg');

  @override
  Future<File?> captureSelfie() async => File('assets/mock/after_captured.jpg');

  @override
  Future<File?> pickImageFromGallery() async => File('assets/mock/after_gallery.jpg');
}

void main() {
  group('After Photos Phase 12 Unit Tests', () {
    late AfterPhotosRepositoryImpl repository;
    late GetAfterPhotosDataUseCase getUseCase;
    late SaveAfterPhotosDataUseCase saveUseCase;
    late MockImagePickerService mockImagePickerService;
    late AfterPhotosBloc bloc;

    setUp(() {
      repository = AfterPhotosRepositoryImpl();
      repository.seedData(
        '#ORD-88241',
        const AfterPhotosData(
          orderId: '#ORD-88241',
          summary: AfterPhotosSummary(
            title: 'CCTV Installation',
            customerName: 'Customer',
            location: 'Location',
            completedStages: ['Before Photos', 'Inspection', 'Installation'],
            status: 'In Progress',
          ),
          photoRequirements: [
            AfterPhotoRequirement(
              id: 'req_1',
              categoryKey: 'camera_view',
              title: 'Camera Angle View',
              description: 'Clear live feed angle photo',
              isRequired: true,
            ),
          ],
          completionNotes: '',
        ),
      );
      getUseCase = GetAfterPhotosDataUseCase(repository: repository);
      saveUseCase = SaveAfterPhotosDataUseCase(repository: repository);
      mockImagePickerService = MockImagePickerService();
      bloc = AfterPhotosBloc(
        getAfterPhotosDataUseCase: getUseCase,
        saveAfterPhotosDataUseCase: saveUseCase,
        imagePickerService: mockImagePickerService,
      );
    });

    tearDown(() {
      bloc.close();
    });

    test('Fetch initial mock after photos data for orderId', () async {
      final data = await getUseCase.execute('#ORD-88241');

      expect(data.orderId, '#ORD-88241');
      expect(data.photoRequirements.length, 1);
      expect(data.capturedCount, 0);
      expect(data.isReadyForCompletion, isFalse);
    });

    test('Capturing required photos updates captured count correctly', () async {
      var data = await getUseCase.execute('#ORD-88241');

      final updatedRequirements = data.photoRequirements.map((req) {
        return req.copyWith(imagePath: 'assets/mock/captured.jpg');
      }).toList();

      data = data.copyWith(photoRequirements: updatedRequirements, completionNotes: 'Installation verified.');

      expect(data.capturedCount, 1);
      expect(data.isReadyForCompletion, isTrue);
    });

    test('BLoC handles FetchAfterPhotosEvent correctly', () async {
      bloc.add(const FetchAfterPhotosEvent(orderId: '#ORD-88241'));

      await expectLater(
        bloc.stream,
        emitsInOrder([
          isA<AfterPhotosLoadingState>(),
          isA<AfterPhotosLoadedState>(),
        ]),
      );
    });

    test('BLoC allows submission when all required photos and notes are present', () async {
      bloc.add(const FetchAfterPhotosEvent(orderId: '#ORD-88241'));
      await bloc.stream.firstWhere((s) => s is AfterPhotosLoadedState);

      bloc.add(const CaptureAfterPhotoEvent(orderId: '#ORD-88241', categoryId: 'req_1'));
      await bloc.stream.firstWhere((s) => s is AfterPhotosLoadedState && s.data.isReadyForCompletion);

      final expectFuture = expectLater(
        bloc.stream,
        emitsInOrder([
          isA<AfterPhotosSubmittingState>(),
          isA<AfterPhotosSubmittedState>(),
        ]),
      );

      bloc.add(const SubmitAfterPhotosEvent(orderId: '#ORD-88241'));

      await expectFuture;
    });
  });
}
