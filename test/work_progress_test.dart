import 'package:flutter_test/flutter_test.dart';
import 'package:sktechapp/core/error/exceptions.dart';
import 'package:sktechapp/features/work_progress/data/datasources/work_progress_remote_datasource.dart';
import 'package:sktechapp/features/work_progress/data/repositories/work_progress_repository_impl.dart';
import 'package:sktechapp/features/work_progress/domain/entities/work_progress_data.dart';
import 'package:sktechapp/features/work_progress/domain/usecases/work_progress_usecases.dart';
import 'package:sktechapp/shared/enums/order_priority.dart';

class _MockWorkProgressRemoteDataSourceImpl implements WorkProgressRemoteDataSource {
  WorkProgressData? _cachedData;

  @override
  Future<WorkProgressData> fetchWorkProgress(String orderId) async {
    final targetId = orderId.isEmpty ? '#ORD-88241' : orderId;
    if (targetId.contains('INVALID')) {
      throw const ServerException(message: 'Invalid work progress order ID.');
    }

    _cachedData ??= WorkProgressData(
      orderId: targetId,
      title: 'IP Camera 8-Channel System Installation',
      customerName: 'Apex Logistics Hub',
      location: 'Sector 62, Industrial Area, Noida',
      priority: OrderPriority.high,
      workStatus: WorkStatus.inProgress,
      currentStage: InstallationStage.installation,
      overallProgress: 0.60,
      estimatedRemainingTime: '1h 45m',
      startTime: '09:30 AM',
      elapsedTime: '2h 15m',
      estimatedDuration: '4h 00m',
      technicianNote: 'Main NVR rack cabling completed. Mounting exterior PTZ camera 2.',
    );

    return _cachedData!;
  }

  @override
  Future<WorkProgressData> updateStatus(String orderId, WorkStatus status) async {
    final data = await fetchWorkProgress(orderId);
    InstallationStage newStage = data.currentStage;
    double progress = data.overallProgress;

    switch (status) {
      case WorkStatus.notStarted:
        newStage = InstallationStage.beforeInstallation;
        progress = 0.0;
        break;
      case WorkStatus.inProgress:
        newStage = InstallationStage.installation;
        progress = 0.60;
        break;
      case WorkStatus.paused:
        break;
      case WorkStatus.completed:
        newStage = InstallationStage.completion;
        progress = 1.0;
        break;
    }

    _cachedData = data.copyWith(
      workStatus: status,
      currentStage: newStage,
      overallProgress: progress,
    );
    return _cachedData!;
  }

  @override
  Future<WorkProgressData> saveNote(String orderId, String note) async {
    final data = await fetchWorkProgress(orderId);
    _cachedData = data.copyWith(technicianNote: note);
    return _cachedData!;
  }
}

void main() {
  group('Work Progress Unit Tests', () {
    late _MockWorkProgressRemoteDataSourceImpl dataSource;
    late WorkProgressRepositoryImpl repository;
    late GetWorkProgressUseCase getUseCase;
    late UpdateWorkStatusUseCase updateUseCase;
    late SaveTechnicianNoteUseCase saveNoteUseCase;

    setUp(() {
      dataSource = _MockWorkProgressRemoteDataSourceImpl();
      repository = WorkProgressRepositoryImpl(remoteDataSource: dataSource);
      getUseCase = GetWorkProgressUseCase(repository: repository);
      updateUseCase = UpdateWorkStatusUseCase(repository: repository);
      saveNoteUseCase = SaveTechnicianNoteUseCase(repository: repository);
    });

    test('Fetch work progress for valid orderId', () async {
      final data = await getUseCase.execute('#ORD-88241');

      expect(data.orderId, '#ORD-88241');
      expect(data.customerName, 'Apex Logistics Hub');
      expect(data.currentStage, InstallationStage.installation);
      expect(data.workStatus, WorkStatus.inProgress);
    });

    test('Update work status to paused', () async {
      final updated = await updateUseCase.execute('#ORD-88241', WorkStatus.paused);

      expect(updated.workStatus, WorkStatus.paused);
    });

    test('Save technician work note', () async {
      final updated = await saveNoteUseCase.execute('#ORD-88241', 'Cable run testing passed.');

      expect(updated.technicianNote, 'Cable run testing passed.');
    });
  });
}
