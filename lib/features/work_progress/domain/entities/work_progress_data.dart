import '../../../../shared/enums/order_priority.dart';

enum WorkStatus {
  notStarted,
  inProgress,
  paused,
  completed,
}

enum InstallationStage {
  beforeInstallation,
  installation,
  afterInstallation,
  workStatus,
  inspection,
  testing,
  completion,
}

class WorkProgressData {
  final String orderId;
  final String title;
  final String customerName;
  final String customerPhone;
  final String location;
  final OrderPriority priority;
  final WorkStatus workStatus;
  final InstallationStage currentStage;
  final double overallProgress; // 0.0 to 1.0
  final String estimatedRemainingTime;
  final String startTime;
  final String elapsedTime;
  final String estimatedDuration;
  final String technicianNote;
  final bool isSubTechnician;
  final String mainTechnicianName;
  final String reportStatus;
  final String reportDescription;
  final List<String> beforePhotos;
  final List<String> afterPhotos;

  const WorkProgressData({
    required this.orderId,
    required this.title,
    required this.customerName,
    this.customerPhone = '',
    required this.location,
    required this.priority,
    required this.workStatus,
    required this.currentStage,
    required this.overallProgress,
    required this.estimatedRemainingTime,
    required this.startTime,
    required this.elapsedTime,
    required this.estimatedDuration,
    required this.technicianNote,
    this.isSubTechnician = false,
    this.mainTechnicianName = '',
    this.reportStatus = '',
    this.reportDescription = '',
    this.beforePhotos = const [],
    this.afterPhotos = const [],
  });

  WorkProgressData copyWith({
    String? customerPhone,
    WorkStatus? workStatus,
    InstallationStage? currentStage,
    double? overallProgress,
    String? elapsedTime,
    String? technicianNote,
  }) {
    return WorkProgressData(
      orderId: orderId,
      title: title,
      customerName: customerName,
      customerPhone: customerPhone ?? this.customerPhone,
      location: location,
      priority: priority,
      workStatus: workStatus ?? this.workStatus,
      currentStage: currentStage ?? this.currentStage,
      overallProgress: overallProgress ?? this.overallProgress,
      estimatedRemainingTime: estimatedRemainingTime,
      startTime: startTime,
      elapsedTime: elapsedTime ?? this.elapsedTime,
      estimatedDuration: estimatedDuration,
      technicianNote: technicianNote ?? this.technicianNote,
    );
  }
}
