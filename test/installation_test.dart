import 'package:flutter_test/flutter_test.dart';
import 'package:sktechapp/features/installation/data/repositories/installation_repository_impl.dart';
import 'package:sktechapp/features/installation/domain/entities/installation_data.dart';
import 'package:sktechapp/features/installation/domain/usecases/installation_usecases.dart';
import 'package:sktechapp/features/installation/presentation/bloc/installation_bloc.dart';
import 'package:sktechapp/features/installation/presentation/bloc/installation_event.dart';
import 'package:sktechapp/features/installation/presentation/bloc/installation_state.dart';

void main() {
  group('Installation Phase 11 Unit Tests', () {
    late InstallationRepositoryImpl repository;
    late GetInstallationDataUseCase getUseCase;
    late SaveInstallationDataUseCase saveUseCase;
    late InstallationBloc bloc;

    setUp(() {
      repository = InstallationRepositoryImpl();
      repository.seedData('#ORD-88241', const InstallationData(
        orderId: '#ORD-88241',
        jobSummary: InstallationJobSummary(
          title: 'Installation',
          customerName: 'Customer',
          location: 'Location',
          scheduledTime: '10:00 AM',
          estimatedDuration: '4 Hours',
        ),
        timerData: WorkTimerData(
          startTime: '10:00 AM',
          elapsedSeconds: 0,
          estimatedDuration: '04:00:00',
          status: WorkTimerStatus.notStarted,
        ),
        tasks: [
          InstallationTask(id: 'task_1', title: 'Mount cameras', description: '', status: InstallationTaskStatus.completed),
          InstallationTask(id: 'task_2', title: 'Connect power', description: '', status: InstallationTaskStatus.completed),
          InstallationTask(id: 'task_3', title: 'Route cables', description: '', status: InstallationTaskStatus.pending),
          InstallationTask(id: 'task_4', title: 'Configure DVR', description: '', status: InstallationTaskStatus.pending),
          InstallationTask(id: 'task_5', title: 'Configure cameras', description: '', status: InstallationTaskStatus.pending),
          InstallationTask(id: 'task_6', title: 'Network', description: '', status: InstallationTaskStatus.pending),
          InstallationTask(id: 'task_7', title: 'Test feeds', description: '', status: InstallationTaskStatus.pending),
          InstallationTask(id: 'task_8', title: 'Verify', description: '', status: InstallationTaskStatus.pending),
        ],
        materials: [
          MaterialUsedItem(id: 'mat_1', name: 'Cable', requiredQuantity: '1', isUsed: true),
          MaterialUsedItem(id: 'mat_2', name: 'Router', requiredQuantity: '1', isUsed: true),
          MaterialUsedItem(id: 'mat_3', name: 'Brackets', requiredQuantity: '4', isUsed: true),
          MaterialUsedItem(id: 'mat_4', name: 'Power', requiredQuantity: '1', isUsed: false),
          MaterialUsedItem(id: 'mat_5', name: 'Spool', requiredQuantity: '1', isUsed: false),
        ],
      ));
      getUseCase = GetInstallationDataUseCase(repository: repository);
      saveUseCase = SaveInstallationDataUseCase(repository: repository);
      bloc = InstallationBloc(
        getInstallationDataUseCase: getUseCase,
        saveInstallationDataUseCase: saveUseCase,
      );
    });

    tearDown(() {
      bloc.close();
    });

    test('Fetch initial mock installation data for orderId', () async {
      final data = await getUseCase.execute('#ORD-88241');

      expect(data.orderId, '#ORD-88241');
      expect(data.tasks.length, 8);
      expect(data.materials.length, 5);
      expect(data.completedTasksCount, 2);
      expect(data.progressPercentage, 0.25);
      expect(data.computedStage, InstallationStage.installation);
      expect(data.isReadyForAfterPhotos, isFalse);
    });

    test('Updating task status recalculates progress percentage dynamically', () async {
      var data = await getUseCase.execute('#ORD-88241');

      final updatedTasks = data.tasks.map((task) {
        return task.copyWith(status: InstallationTaskStatus.completed);
      }).toList();

      data = data.copyWith(tasks: updatedTasks);

      expect(data.completedTasksCount, 8);
      expect(data.progressPercentage, 1.0);
      expect(data.computedStage, InstallationStage.readyForCompletion);
      expect(data.isReadyForAfterPhotos, isTrue);
    });

    test('BLoC handles FetchInstallationEvent correctly', () async {
      bloc.add(const FetchInstallationEvent(orderId: '#ORD-88241'));

      await expectLater(
        bloc.stream,
        emitsInOrder([
          isA<InstallationLoadingState>(),
          isA<InstallationLoadedState>(),
        ]),
      );
    });

    test('BLoC validates incomplete required tasks on submit', () async {
      bloc.add(const FetchInstallationEvent(orderId: '#ORD-88241'));
      await bloc.stream.firstWhere((s) => s is InstallationLoadedState);

      bloc.add(const SubmitInstallationEvent(orderId: '#ORD-88241'));

      await expectLater(
        bloc.stream,
        emitsInOrder([
          isA<InstallationValidationErrorState>(),
          isA<InstallationLoadedState>(),
        ]),
      );
    });

    test('BLoC allows submission when all required tasks are completed', () async {
      bloc.add(const FetchInstallationEvent(orderId: '#ORD-88241'));
      await bloc.stream.firstWhere((s) => s is InstallationLoadedState);

      final currentData = (bloc.state as InstallationLoadedState).data;
      for (final task in currentData.tasks) {
        bloc.add(UpdateInstallationTaskStatusEvent(
          orderId: '#ORD-88241',
          taskId: task.id,
          status: InstallationTaskStatus.completed,
        ));
      }

      // Wait until task updates settle to loaded state
      await bloc.stream.firstWhere((s) => s is InstallationLoadedState && s.data.completedTasksCount == currentData.tasks.length);


      bloc.add(const SubmitInstallationEvent(orderId: '#ORD-88241'));

      await expectLater(
        bloc.stream,
        emitsInOrder([
          isA<InstallationSubmittingState>(),
          isA<InstallationSubmittedState>(),
        ]),
      );
    });

  });
}
