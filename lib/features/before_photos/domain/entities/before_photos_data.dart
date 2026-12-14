import 'dart:io';

enum PhotoAreaType {
  siteOverview,
  existingEquipment,
  installationArea,
  wiringConnection,
}

class PhotoCaptureItem {
  final PhotoAreaType areaType;
  final String label;
  final File? file;
  final bool isRequired;

  const PhotoCaptureItem({
    required this.areaType,
    required this.label,
    this.file,
    this.isRequired = true,
  });

  PhotoCaptureItem copyWith({
    File? file,
    bool removeFile = false,
    bool? isRequired,
  }) {
    return PhotoCaptureItem(
      areaType: areaType,
      label: label,
      file: removeFile ? null : (file ?? this.file),
      isRequired: isRequired ?? this.isRequired,
    );
  }
}

class BeforePhotosData {
  final String orderId;
  final List<PhotoCaptureItem> items;

  const BeforePhotosData({
    required this.orderId,
    required this.items,
  });

  int get capturedCount => items.where((e) => e.file != null).length;
  int get requiredTotal => items.where((e) => e.isRequired).length;
  int get requiredCapturedCount => items.where((e) => e.isRequired && e.file != null).length;
  bool get isComplete => requiredCapturedCount >= requiredTotal;
}
