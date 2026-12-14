class AfterPhotoRequirement {
  final String id;
  final String categoryKey;
  final String title;
  final String description;
  final bool isRequired;
  final String? imagePath;
  final String? beforePhotoPath;

  const AfterPhotoRequirement({
    required this.id,
    required this.categoryKey,
    required this.title,
    required this.description,
    this.isRequired = true,
    this.imagePath,
    this.beforePhotoPath,
  });

  bool get hasCaptured => imagePath != null && imagePath!.isNotEmpty;
  bool get hasBeforePhoto => beforePhotoPath != null && beforePhotoPath!.isNotEmpty;

  AfterPhotoRequirement copyWith({
    String? id,
    String? categoryKey,
    String? title,
    String? description,
    bool? isRequired,
    String? imagePath,
    bool clearImagePath = false,
    String? beforePhotoPath,
  }) {
    return AfterPhotoRequirement(
      id: id ?? this.id,
      categoryKey: categoryKey ?? this.categoryKey,
      title: title ?? this.title,
      description: description ?? this.description,
      isRequired: isRequired ?? this.isRequired,
      imagePath: clearImagePath ? null : (imagePath ?? this.imagePath),
      beforePhotoPath: beforePhotoPath ?? this.beforePhotoPath,
    );
  }
}

class AfterPhotosSummary {
  final String title;
  final String customerName;
  final String location;
  final List<String> completedStages;
  final String status;

  const AfterPhotosSummary({
    required this.title,
    required this.customerName,
    required this.location,
    required this.completedStages,
    required this.status,
  });

  AfterPhotosSummary copyWith({
    String? title,
    String? customerName,
    String? location,
    List<String>? completedStages,
    String? status,
  }) {
    return AfterPhotosSummary(
      title: title ?? this.title,
      customerName: customerName ?? this.customerName,
      location: location ?? this.location,
      completedStages: completedStages ?? this.completedStages,
      status: status ?? this.status,
    );
  }
}

class AfterPhotosData {
  final String orderId;
  final AfterPhotosSummary summary;
  final List<AfterPhotoRequirement> photoRequirements;
  final String completionNotes;

  const AfterPhotosData({
    required this.orderId,
    required this.summary,
    required this.photoRequirements,
    this.completionNotes = '',
  });

  int get capturedCount => photoRequirements.where((r) => r.hasCaptured).length;
  int get totalCount => photoRequirements.length;
  int get requiredCount => photoRequirements.where((r) => r.isRequired).length;
  int get requiredCapturedCount => photoRequirements.where((r) => r.isRequired && r.hasCaptured).length;

  bool get isReadyForCompletion => requiredCapturedCount >= requiredCount;

  AfterPhotosData copyWith({
    String? orderId,
    AfterPhotosSummary? summary,
    List<AfterPhotoRequirement>? photoRequirements,
    String? completionNotes,
  }) {
    return AfterPhotosData(
      orderId: orderId ?? this.orderId,
      summary: summary ?? this.summary,
      photoRequirements: photoRequirements ?? this.photoRequirements,
      completionNotes: completionNotes ?? this.completionNotes,
    );
  }
}
