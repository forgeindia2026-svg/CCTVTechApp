import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:sktechapp/core/services/image_picker_service.dart';
import 'package:sktechapp/features/inspection/data/repositories/inspection_repository_impl.dart';
import 'package:sktechapp/features/inspection/domain/entities/inspection_data.dart';
import 'package:sktechapp/features/inspection/domain/usecases/inspection_usecases.dart';
import 'package:sktechapp/features/inspection/presentation/bloc/inspection_bloc.dart';
import 'package:sktechapp/features/inspection/presentation/bloc/inspection_event.dart';
import 'package:sktechapp/features/inspection/presentation/bloc/inspection_state.dart';

class MockImagePickerService implements ImagePickerService {
  @override
  Future<bool> checkAndRequestCameraPermission() async => true;

  @override
  Future<File?> captureImage() async => null;

  @override
  Future<File?> captureSelfie() async => null;

  @override
  Future<File?> pickImageFromGallery() async => null;
}


void main() {
  group('Inspection Phase 10 Unit Tests', () {
    late InspectionRepositoryImpl repository;
    late GetInspectionDataUseCase getUseCase;
    late SaveInspectionDataUseCase saveUseCase;
    late MockImagePickerService mockImagePickerService;
    late InspectionBloc bloc;

    setUp(() {
      repository = InspectionRepositoryImpl();
      repository.seedData(
        '#ORD-88241',
        const InspectionData(
          orderId: '#ORD-88241',
          siteInfo: SiteInfo(
            customerName: 'Acme Logistics Hub',
            installationType: 'Standard CCTV 8-Channel',
            siteAddress: 'Sector 62, Noida',
            inspectionStatus: 'Pending',
          ),
          checklistItems: [
            ChecklistItem(id: 'c1', title: 'Mounting Area Check', description: 'Ensure surface is stable', status: ChecklistStatus.pending),
            ChecklistItem(id: 'c2', title: 'Cable Pathway Check', description: 'Verify conduit route', status: ChecklistStatus.pending),
            ChecklistItem(id: 'c3', title: 'Power Outlet Proximity', description: 'Ensure power outlet within 2 meters', status: ChecklistStatus.pending),
            ChecklistItem(id: 'c4', title: 'Network Port / Switch Check', description: 'Confirm RJ45 connectivity', status: ChecklistStatus.pending),
            ChecklistItem(id: 'c5', title: 'Drilling Clearance Check', description: 'Check for buried electrical wiring', status: ChecklistStatus.pending),
            ChecklistItem(id: 'c6', title: 'Weather Protection Check', description: 'Ensure camera outdoor dome rating', status: ChecklistStatus.pending),
            ChecklistItem(id: 'c7', title: 'Field of View Clearance', description: 'Ensure no line-of-sight obstruction', status: ChecklistStatus.pending),
          ],
          materialsItems: [
            MaterialItem(id: 'mat_1', name: '4MP Dome Cameras', quantity: '4 Units', status: MaterialStatus.available),
            MaterialItem(id: 'mat_2', name: 'CAT6 UTP Cable Roll (305m)', quantity: '1 Box', status: MaterialStatus.available),
            MaterialItem(id: 'mat_3', name: '8-Channel PoE NVR', quantity: '1 Unit', status: MaterialStatus.available),
            MaterialItem(id: 'mat_4', name: 'RJ45 Connectors & Boots', quantity: '20 Pcs', status: MaterialStatus.available),
            MaterialItem(id: 'mat_5', name: 'BNC / DC Power Splitters', quantity: '4 Sets', status: MaterialStatus.available),
          ],
        ),
      );
      getUseCase = GetInspectionDataUseCase(repository: repository);
      saveUseCase = SaveInspectionDataUseCase(repository: repository);
      mockImagePickerService = MockImagePickerService();
      bloc = InspectionBloc(
        getInspectionDataUseCase: getUseCase,
        saveInspectionDataUseCase: saveUseCase,
        imagePickerService: mockImagePickerService,
      );
    });

    tearDown(() {
      bloc.close();
    });

    test('Fetch initial mock inspection data for orderId', () async {
      final data = await getUseCase.execute('#ORD-88241');

      expect(data.orderId, '#ORD-88241');
      expect(data.checklistItems.length, 7);
      expect(data.materialsItems.length, 5);
      expect(data.siteInfo.customerName, 'Acme Logistics Hub');
      expect(data.summary.totalChecks, 7);
      expect(data.summary.pending, 7);
      expect(data.summary.passed, 0);
      expect(data.summary.isReadyForInstallation, isFalse);
    });

    test('Updating checklist status recalculates summary counts correctly', () async {
      var data = await getUseCase.execute('#ORD-88241');

      final updatedItems = data.checklistItems.map((item) {
        return item.copyWith(status: ChecklistStatus.passed);
      }).toList();

      data = data.copyWith(checklistItems: updatedItems);

      expect(data.summary.passed, 7);
      expect(data.summary.pending, 0);
      expect(data.summary.failed, 0);
      expect(data.summary.isReadyForInstallation, isTrue);

    });

    test('Updating material status to missing marks summary as not ready', () async {
      var data = await getUseCase.execute('#ORD-88241');

      final updatedItems = data.checklistItems.map((item) {
        return item.copyWith(status: ChecklistStatus.passed);
      }).toList();

      final updatedMaterials = data.materialsItems.map((mat) {
        if (mat.id == 'mat_1') {
          return mat.copyWith(status: MaterialStatus.missing);
        }
        return mat;
      }).toList();

      data = data.copyWith(checklistItems: updatedItems, materialsItems: updatedMaterials);

      expect(data.summary.missingMaterials, 1);
      expect(data.summary.isReadyForInstallation, isFalse);
    });

    test('BLoC handles FetchInspectionEvent correctly', () async {
      bloc.add(const FetchInspectionEvent(orderId: '#ORD-88241'));

      await expectLater(
        bloc.stream,
        emitsInOrder([
          isA<InspectionLoadingState>(),
          isA<InspectionLoadedState>(),
        ]),
      );
    });

    test('BLoC validates pending checklist items on submit', () async {
      bloc.add(const FetchInspectionEvent(orderId: '#ORD-88241'));
      await bloc.stream.firstWhere((s) => s is InspectionLoadedState);

      bloc.add(const SubmitInspectionEvent(orderId: '#ORD-88241'));

      await expectLater(
        bloc.stream,
        emitsInOrder([
          isA<InspectionValidationErrorState>(),
          isA<InspectionLoadedState>(),
        ]),
      );
    });
  });
}
