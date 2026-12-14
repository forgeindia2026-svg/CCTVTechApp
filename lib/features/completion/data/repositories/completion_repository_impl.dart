import '../../domain/entities/completion_data.dart';
import '../../domain/entities/completion_notes.dart';
import '../../domain/entities/customer_handover.dart';
import '../../domain/repositories/completion_repository.dart';

class CompletionRepositoryImpl implements CompletionRepository {
  final Map<String, CompletionData> _cache = {};

  void seedData(String orderId, CompletionData data) {
    _cache[orderId] = data;
  }

  @override
  Future<CompletionData> getCompletionData(String orderId) async {
    if (_cache.containsKey(orderId)) {
      return _cache[orderId]!;
    }

    final initialData = CompletionData(
      orderId: orderId,
      summary: CompletionSummaryInfo(
        orderId: orderId,
        title: '',
        customerName: '',
        location: '',
        totalWorkDuration: '--:--',
        progressPercentage: 0.0,
        completedTasksCount: 0,
        totalTasksCount: 0,
        materialsCount: 0,
        status: 'In Progress',
      ),
      checklistItems: const [],
      notes: const CompletionNotes(
        summary: '',
        issuesEncountered: '',
        recommendedFollowUp: '',
      ),
      handoverInfo: const CustomerHandoverInfo(
        status: HandoverStatus.pending,
        customerRemarks: '',
      ),
      reviewSummary: const FinalReviewSummary(
        beforePhotosCount: 0,
        afterPhotosCount: 0,
        completedTasksCount: 0,
        totalTasksCount: 0,
        inspectionResult: 'Pending',
        materialsUsed: [],
      ),
      isSubmitted: false,
    );

    _cache[orderId] = initialData;
    return initialData;
  }

  @override
  Future<CompletionData> submitCompletion(CompletionData completionData) async {
    final updatedData = completionData.copyWith(
      isSubmitted: true,
      submissionTimestamp: DateTime.now(),
      summary: completionData.summary.copyWith(
        status: 'Pending Verification',
      ),
    );

    _cache[completionData.orderId] = updatedData;
    return updatedData;
  }
}
