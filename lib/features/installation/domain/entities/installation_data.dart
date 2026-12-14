enum InstallationStage {
  inspection,
  preparation,
  installation,
  configuration,
  testing,
  readyForCompletion,
}

enum InstallationTaskStatus {
  pending,
  inProgress,
  completed,
  blocked,
}

enum WorkTimerStatus {
  notStarted,
  running,
  paused,
}

class InstallationTask {
  final String id;
  final String title;
  final String description;
  final InstallationTaskStatus status;
  final bool isRequired;

  const InstallationTask({
    required this.id,
    required this.title,
    required this.description,
    this.status = InstallationTaskStatus.pending,
    this.isRequired = true,
  });

  InstallationTask copyWith({
    String? id,
    String? title,
    String? description,
    InstallationTaskStatus? status,
    bool? isRequired,
  }) {
    return InstallationTask(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      status: status ?? this.status,
      isRequired: isRequired ?? this.isRequired,
    );
  }
}

class MaterialUsedItem {
  final String id;
  final String name;
  final String requiredQuantity;
  final bool isUsed;

  const MaterialUsedItem({
    required this.id,
    required this.name,
    required this.requiredQuantity,
    this.isUsed = false,
  });

  MaterialUsedItem copyWith({
    String? id,
    String? name,
    String? requiredQuantity,
    bool? isUsed,
  }) {
    return MaterialUsedItem(
      id: id ?? this.id,
      name: name ?? this.name,
      requiredQuantity: requiredQuantity ?? this.requiredQuantity,
      isUsed: isUsed ?? this.isUsed,
    );
  }
}

class InstallationJobSummary {
  final String title;
  final String customerName;
  final String location;
  final String phone;
  final String scheduledTime;
  final String estimatedDuration;

  const InstallationJobSummary({
    required this.title,
    required this.customerName,
    required this.location,
    this.phone = '',
    this.scheduledTime = '',
    this.estimatedDuration = '',
  });

  InstallationJobSummary copyWith({
    String? title,
    String? customerName,
    String? location,
    String? phone,
    String? scheduledTime,
    String? estimatedDuration,
  }) {
    return InstallationJobSummary(
      title: title ?? this.title,
      customerName: customerName ?? this.customerName,
      location: location ?? this.location,
      phone: phone ?? this.phone,
      scheduledTime: scheduledTime ?? this.scheduledTime,
      estimatedDuration: estimatedDuration ?? this.estimatedDuration,
    );
  }
}

class WorkTimerData {
  final String startTime;
  final int elapsedSeconds;
  final String estimatedDuration;
  final WorkTimerStatus status;

  const WorkTimerData({
    required this.startTime,
    required this.elapsedSeconds,
    required this.estimatedDuration,
    required this.status,
  });

  String get formattedElapsedTime {
    final minutes = (elapsedSeconds ~/ 60).toString().padLeft(2, '0');
    final seconds = (elapsedSeconds % 60).toString().padLeft(2, '0');
    final hours = (elapsedSeconds ~/ 3600);
    if (hours > 0) {
      final hrs = hours.toString().padLeft(2, '0');
      final mins = ((elapsedSeconds % 3600) ~/ 60).toString().padLeft(2, '0');
      final secs = (elapsedSeconds % 60).toString().padLeft(2, '0');
      return '$hrs:$mins:$secs';
    }
    return '$minutes:$seconds';
  }

  WorkTimerData copyWith({
    String? startTime,
    int? elapsedSeconds,
    String? estimatedDuration,
    WorkTimerStatus? status,
  }) {
    return WorkTimerData(
      startTime: startTime ?? this.startTime,
      elapsedSeconds: elapsedSeconds ?? this.elapsedSeconds,
      estimatedDuration: estimatedDuration ?? this.estimatedDuration,
      status: status ?? this.status,
    );
  }
}

class InstallationData {
  final String orderId;
  final InstallationJobSummary jobSummary;
  final WorkTimerData timerData;
  final List<InstallationTask> tasks;
  final List<MaterialUsedItem> materials;
  final String workNote;

  const InstallationData({
    required this.orderId,
    required this.jobSummary,
    required this.timerData,
    required this.tasks,
    required this.materials,
    this.workNote = '',
  });

  int get completedTasksCount => tasks.where((t) => t.status == InstallationTaskStatus.completed).length;
  int get totalTasksCount => tasks.length;
  double get progressPercentage => totalTasksCount == 0 ? 0.0 : (completedTasksCount / totalTasksCount);

  InstallationStage get computedStage {
    if (progressPercentage == 0.0) return InstallationStage.inspection;
    if (progressPercentage < 0.25) return InstallationStage.preparation;
    if (progressPercentage < 0.65) return InstallationStage.installation;
    if (progressPercentage < 0.90) return InstallationStage.configuration;
    if (progressPercentage < 1.0) return InstallationStage.testing;
    return InstallationStage.readyForCompletion;
  }

  bool get isReadyForAfterPhotos {
    return tasks.where((t) => t.isRequired && t.status != InstallationTaskStatus.completed).isEmpty;
  }

  InstallationData copyWith({
    String? orderId,
    InstallationJobSummary? jobSummary,
    WorkTimerData? timerData,
    List<InstallationTask>? tasks,
    List<MaterialUsedItem>? materials,
    String? workNote,
  }) {
    return InstallationData(
      orderId: orderId ?? this.orderId,
      jobSummary: jobSummary ?? this.jobSummary,
      timerData: timerData ?? this.timerData,
      tasks: tasks ?? this.tasks,
      materials: materials ?? this.materials,
      workNote: workNote ?? this.workNote,
    );
  }
}
