import 'completion_notes.dart';
import 'customer_handover.dart';
import 'verification_checklist_item.dart';

class CompletionSummaryInfo {
  final String orderId;
  final String title;
  final String customerName;
  final String location;
  final String totalWorkDuration;
  final double progressPercentage;
  final int completedTasksCount;
  final int totalTasksCount;
  final int materialsCount;
  final String status;

  const CompletionSummaryInfo({
    required this.orderId,
    required this.title,
    required this.customerName,
    required this.location,
    required this.totalWorkDuration,
    required this.progressPercentage,
    required this.completedTasksCount,
    required this.totalTasksCount,
    required this.materialsCount,
    required this.status,
  });

  CompletionSummaryInfo copyWith({
    String? orderId,
    String? title,
    String? customerName,
    String? location,
    String? totalWorkDuration,
    double? progressPercentage,
    int? completedTasksCount,
    int? totalTasksCount,
    int? materialsCount,
    String? status,
  }) {
    return CompletionSummaryInfo(
      orderId: orderId ?? this.orderId,
      title: title ?? this.title,
      customerName: customerName ?? this.customerName,
      location: location ?? this.location,
      totalWorkDuration: totalWorkDuration ?? this.totalWorkDuration,
      progressPercentage: progressPercentage ?? this.progressPercentage,
      completedTasksCount: completedTasksCount ?? this.completedTasksCount,
      totalTasksCount: totalTasksCount ?? this.totalTasksCount,
      materialsCount: materialsCount ?? this.materialsCount,
      status: status ?? this.status,
    );
  }
}

class FinalReviewSummary {
  final int beforePhotosCount;
  final int afterPhotosCount;
  final int completedTasksCount;
  final int totalTasksCount;
  final String inspectionResult;
  final List<String> materialsUsed;

  const FinalReviewSummary({
    required this.beforePhotosCount,
    required this.afterPhotosCount,
    required this.completedTasksCount,
    required this.totalTasksCount,
    required this.inspectionResult,
    required this.materialsUsed,
  });

  FinalReviewSummary copyWith({
    int? beforePhotosCount,
    int? afterPhotosCount,
    int? completedTasksCount,
    int? totalTasksCount,
    String? inspectionResult,
    List<String>? materialsUsed,
  }) {
    return FinalReviewSummary(
      beforePhotosCount: beforePhotosCount ?? this.beforePhotosCount,
      afterPhotosCount: afterPhotosCount ?? this.afterPhotosCount,
      completedTasksCount: completedTasksCount ?? this.completedTasksCount,
      totalTasksCount: totalTasksCount ?? this.totalTasksCount,
      inspectionResult: inspectionResult ?? this.inspectionResult,
      materialsUsed: materialsUsed ?? this.materialsUsed,
    );
  }
}

class CompletionData {
  final String orderId;
  final CompletionSummaryInfo summary;
  final List<VerificationChecklistItem> checklistItems;
  final CompletionNotes notes;
  final CustomerHandoverInfo handoverInfo;
  final FinalReviewSummary reviewSummary;
  final bool isSubmitted;
  final DateTime? submissionTimestamp;

  const CompletionData({
    required this.orderId,
    required this.summary,
    required this.checklistItems,
    required this.notes,
    required this.handoverInfo,
    required this.reviewSummary,
    this.isSubmitted = false,
    this.submissionTimestamp,
  });

  bool get areRequiredChecklistItemsCompleted {
    return checklistItems.where((item) => item.isRequired && !item.isCompleted).isEmpty;
  }

  bool get isAfterPhotosValidated {
    return reviewSummary.afterPhotosCount > 0;
  }

  bool get isCompletionNotesValidated {
    return notes.summary.trim().isNotEmpty;
  }

  bool get isValidForSubmission {
    return areRequiredChecklistItemsCompleted && isAfterPhotosValidated && isCompletionNotesValidated;
  }

  CompletionData copyWith({
    String? orderId,
    CompletionSummaryInfo? summary,
    List<VerificationChecklistItem>? checklistItems,
    CompletionNotes? notes,
    CustomerHandoverInfo? handoverInfo,
    FinalReviewSummary? reviewSummary,
    bool? isSubmitted,
    DateTime? submissionTimestamp,
  }) {
    return CompletionData(
      orderId: orderId ?? this.orderId,
      summary: summary ?? this.summary,
      checklistItems: checklistItems ?? this.checklistItems,
      notes: notes ?? this.notes,
      handoverInfo: handoverInfo ?? this.handoverInfo,
      reviewSummary: reviewSummary ?? this.reviewSummary,
      isSubmitted: isSubmitted ?? this.isSubmitted,
      submissionTimestamp: submissionTimestamp ?? this.submissionTimestamp,
    );
  }
}
