import 'dart:io';

abstract class ImagePickerService {
  Future<File?> captureImage();
  Future<File?> captureSelfie();
  Future<File?> pickImageFromGallery();
  Future<bool> checkAndRequestCameraPermission();
}
