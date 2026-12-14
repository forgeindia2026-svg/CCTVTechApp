import 'package:flutter_test/flutter_test.dart';
import 'package:sktechapp/features/completion/data/repositories/completion_repository_impl.dart';
import 'package:sktechapp/features/completion/domain/entities/customer_handover.dart';
import 'package:sktechapp/features/completion/domain/entities/completion_data.dart';
import 'package:sktechapp/features/completion/domain/entities/completion_notes.dart';
import 'package:sktechapp/features/completion/domain/entities/verification_checklist_item.dart';
import 'package:sktechapp/features/completion/domain/usecases/completion_usecases.dart';
import 'package:sktechapp/features/completion/presentation/bloc/completion_bloc.dart';
import 'package:sktechapp/features/completion/presentation/bloc/completion_event.dart';
import 'package:sktechapp/features/completion/presentation/bloc/completion_state.dart';

void main() {
  group('Phase 13 — Completion & Technician Submission Unit Tests', () {
    late CompletionRepositoryImpl repository;
    late GetCompletionDataUseCase getUseCase;
    late SubmitCompletionUseCase submitUseCase;
    late CompletionBloc bloc;

    setUp(() {
      repository = CompletionRepositoryImpl();
      repository.seedData('#ORD-88241', CompletionData(
        orderId: '#ORD-88241',
        summary: const CompletionSummaryInfo(
          orderId: '#ORD-88241',
          title: 'Installation',
          customerName: 'Customer',
          location: 'Location',
          totalWorkDuration: '02:00:00',
          progressPercentage: 1.0,
          completedTasksCount: 7,
          totalTasksCount: 7,
          materialsCount: 1,
          status: 'Ready for Completion',
        ),
        checklistItems: const [
          VerificationChecklistItem(id: 'installation_completed', title: 'Install', description: '', isCompleted: false, isRequired: true),
          VerificationChecklistItem(id: 'equipment_tested', title: 'Test', description: '', isCompleted: false, isRequired: true),
          VerificationChecklistItem(id: 'camera_feeds_verified', title: 'Feeds', description: '', isCompleted: false, isRequired: true),
          VerificationChecklistItem(id: 'recording_verified', title: 'Recording', description: '', isCompleted: false, isRequired: true),
          VerificationChecklistItem(id: 'network_checked', title: 'Network', description: '', isCompleted: false, isRequired: true),
          VerificationChecklistItem(id: 'site_cleaned', title: 'Clean', description: '', isCompleted: false, isRequired: true),
          VerificationChecklistItem(id: 'customer_handover_completed', title: 'Handover', description: '', isCompleted: false, isRequired: true),
        ],
        notes: const CompletionNotes(summary: 'Summary'),
        handoverInfo: const CustomerHandoverInfo(status: HandoverStatus.completed),
        reviewSummary: const FinalReviewSummary(
          beforePhotosCount: 1,
          afterPhotosCount: 1,
          completedTasksCount: 7,
          totalTasksCount: 7,
          inspectionResult: 'Passed',
          materialsUsed: [],
        ),
        isSubmitted: false,
      ));
      getUseCase = GetCompletionDataUseCase(repository: repository);
      submitUseCase = SubmitCompletionUseCase(repository: repository);
      bloc = CompletionBloc(
        getCompletionDataUseCase: getUseCase,
        submitCompletionUseCase: submitUseCase,
      );
    });

    tearDown(() {
      bloc.close();
    });

    test('Fetch initial completion data for orderId', () async {
      final data = await getUseCase.execute('#ORD-88241');

      expect(data.orderId, '#ORD-88241');
      expect(data.checklistItems.length, 7);
      expect(data.areRequiredChecklistItemsCompleted, isFalse);
      expect(data.isAfterPhotosValidated, isTrue);
      expect(data.isCompletionNotesValidated, isTrue);
      expect(data.isSubmitted, isFalse);
      expect(data.summary.status, 'Ready for Completion');
    });

    test('Toggling checklist items updates state', () async {
      bloc.add(const FetchCompletionDataEvent(orderId: '#ORD-88241'));
      await bloc.stream.firstWhere((s) => s is CompletionReadyState);

      bloc.add(const ToggleVerificationChecklistItemEvent(
        orderId: '#ORD-88241',
        itemId: 'installation_completed',
        isCompleted: true,
      ));

      await expectLater(
        bloc.stream,
        emits(isA<CompletionReadyState>().having(
          (s) => s.data.checklistItems.firstWhere((i) => i.id == 'installation_completed').isCompleted,
          'installation_completed is true',
          isTrue,
        )),
      );
    });

    test('Validation error when submitting with uncompleted required checklist items', () async {
      bloc.add(const FetchCompletionDataEvent(orderId: '#ORD-88241'));
      await bloc.stream.firstWhere((s) => s is CompletionReadyState);

      bloc.add(const SubmitCompletionForVerificationEvent(orderId: '#ORD-88241'));

      await expectLater(
        bloc.stream,
        emitsInOrder([
          isA<CompletionValidationErrorState>().having(
            (s) => s.errorMessage,
            'errorMessage',
            'validationChecklistError',
          ),
          isA<CompletionReadyState>(),
        ]),
      );
    });

    test('Successful submission changes status to Pending Verification and records timestamp', () async {
      bloc.add(const FetchCompletionDataEvent(orderId: '#ORD-88241'));
      await bloc.stream.firstWhere((s) => s is CompletionReadyState);

      final currentData = (bloc.state as CompletionReadyState).data;
      for (final item in currentData.checklistItems) {
        bloc.add(ToggleVerificationChecklistItemEvent(
          orderId: '#ORD-88241',
          itemId: item.id,
          isCompleted: true,
        ));
        await bloc.stream.firstWhere((s) => s is CompletionReadyState);
      }

      bloc.add(const UpdateCompletionNotesEvent(
        orderId: '#ORD-88241',
        summary: 'Complete system installation and handover finished successfully.',
      ));
      await bloc.stream.firstWhere((s) => s is CompletionReadyState);

      bloc.add(const UpdateCustomerHandoverEvent(
        orderId: '#ORD-88241',
        status: HandoverStatus.completed,
        customerRemarks: 'Client satisfied with testing.',
      ));
      await bloc.stream.firstWhere((s) => s is CompletionReadyState);

      final expectFuture = expectLater(
        bloc.stream,
        emitsInOrder([
          isA<CompletionSubmittingState>(),
          isA<CompletionSubmittedState>().having(
            (s) => s.data.summary.status,
            'status',
            'Pending Verification',
          ).having(
            (s) => s.data.submissionTimestamp,
            'submissionTimestamp',
            isNotNull,
          ).having(
            (s) => s.data.isSubmitted,
            'isSubmitted',
            isTrue,
          ),
        ]),
      );

      bloc.add(const SubmitCompletionForVerificationEvent(orderId: '#ORD-88241'));

      await expectFuture;
    });

    test('Handles duplicate submission safely', () async {
      bloc.add(const FetchCompletionDataEvent(orderId: '#ORD-88241'));
      await bloc.stream.firstWhere((s) => s is CompletionReadyState);

      final currentData = (bloc.state as CompletionReadyState).data;
      for (final item in currentData.checklistItems) {
        bloc.add(ToggleVerificationChecklistItemEvent(
          orderId: '#ORD-88241',
          itemId: item.id,
          isCompleted: true,
        ));
        await bloc.stream.firstWhere((s) => s is CompletionReadyState);
      }

      bloc.add(const SubmitCompletionForVerificationEvent(orderId: '#ORD-88241'));
      await bloc.stream.firstWhere((s) => s is CompletionSubmittedState);

      // Trigger duplicate submission
      bloc.add(const SubmitCompletionForVerificationEvent(orderId: '#ORD-88241'));

      await expectLater(
        bloc.stream,
        emits(isA<CompletionSubmittedState>()),
      );
    });
  });
}
