import 'dart:io';

enum ChecklistStatus {
  pending,
  passed,
  failed,
  notApplicable,
}

enum MaterialStatus {
  available,
  missing,
}

class ChecklistItem {
  final String id;
  final String title;
  final String description;
  final ChecklistStatus status;
  final String? issueDescription;
  final File? issuePhoto;
  final bool isMarkedForReview;
  final bool isCritical;

  const ChecklistItem({
    required this.id,
    required this.title,
    required this.description,
    this.status = ChecklistStatus.pending,
    this.issueDescription,
    this.issuePhoto,
    this.isMarkedForReview = false,
    this.isCritical = true,
  });

  ChecklistItem copyWith({
    String? id,
    String? title,
    String? description,
    ChecklistStatus? status,
    String? issueDescription,
    File? issuePhoto,
    bool removePhoto = false,
    bool? isMarkedForReview,
    bool? isCritical,
  }) {
    return ChecklistItem(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      status: status ?? this.status,
      issueDescription: issueDescription ?? this.issueDescription,
      issuePhoto: removePhoto ? null : (issuePhoto ?? this.issuePhoto),
      isMarkedForReview: isMarkedForReview ?? this.isMarkedForReview,
      isCritical: isCritical ?? this.isCritical,
    );
  }
}

class MaterialItem {
  final String id;
  final String name;
  final String quantity;
  final MaterialStatus status;

  const MaterialItem({
    required this.id,
    required this.name,
    required this.quantity,
    this.status = MaterialStatus.available,
  });

  MaterialItem copyWith({
    String? id,
    String? name,
    String? quantity,
    MaterialStatus? status,
  }) {
    return MaterialItem(
      id: id ?? this.id,
      name: name ?? this.name,
      quantity: quantity ?? this.quantity,
      status: status ?? this.status,
    );
  }
}

class SiteInfo {
  final String customerName;
  final String installationType;
  final String siteAddress;
  final String inspectionStatus;

  const SiteInfo({
    required this.customerName,
    required this.installationType,
    required this.siteAddress,
    required this.inspectionStatus,
  });

  SiteInfo copyWith({
    String? customerName,
    String? installationType,
    String? siteAddress,
    String? inspectionStatus,
  }) {
    return SiteInfo(
      customerName: customerName ?? this.customerName,
      installationType: installationType ?? this.installationType,
      siteAddress: siteAddress ?? this.siteAddress,
      inspectionStatus: inspectionStatus ?? this.inspectionStatus,
    );
  }
}

class InspectionSummary {
  final int totalChecks;
  final int passed;
  final int failed;
  final int notApplicable;
  final int pending;
  final int missingMaterials;

  const InspectionSummary({
    required this.totalChecks,
    required this.passed,
    required this.failed,
    required this.notApplicable,
    required this.pending,
    required this.missingMaterials,
  });

  bool get isReadyForInstallation =>
      failed == 0 && pending == 0 && missingMaterials == 0;
}

class InspectionData {
  final String orderId;
  final SiteInfo siteInfo;
  final List<ChecklistItem> checklistItems;
  final List<MaterialItem> materialsItems;

  const InspectionData({
    required this.orderId,
    required this.siteInfo,
    required this.checklistItems,
    required this.materialsItems,
  });

  InspectionSummary get summary {
    final passed = checklistItems.where((e) => e.status == ChecklistStatus.passed).length;
    final failed = checklistItems.where((e) => e.status == ChecklistStatus.failed).length;
    final notApplicable = checklistItems.where((e) => e.status == ChecklistStatus.notApplicable).length;
    final pending = checklistItems.where((e) => e.status == ChecklistStatus.pending).length;
    final missing = materialsItems.where((e) => e.status == MaterialStatus.missing).length;

    return InspectionSummary(
      totalChecks: checklistItems.length,
      passed: passed,
      failed: failed,
      notApplicable: notApplicable,
      pending: pending,
      missingMaterials: missing,
    );
  }

  InspectionData copyWith({
    String? orderId,
    SiteInfo? siteInfo,
    List<ChecklistItem>? checklistItems,
    List<MaterialItem>? materialsItems,
  }) {
    return InspectionData(
      orderId: orderId ?? this.orderId,
      siteInfo: siteInfo ?? this.siteInfo,
      checklistItems: checklistItems ?? this.checklistItems,
      materialsItems: materialsItems ?? this.materialsItems,
    );
  }
}
