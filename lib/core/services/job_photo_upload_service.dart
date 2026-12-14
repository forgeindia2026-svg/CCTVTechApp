import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:image_picker/image_picker.dart';
import '../constants/app_constants.dart';
import '../network/api_client.dart';
import 'secure_storage_service.dart';

/// Photo stage types understood by the backend `/jobs/:id/upload-photo` route.
enum JobPhotoType { before, after, proof }

/// Uploads job photos to the live AWS backend and synchronizes with Field Reports.
///
/// Flow:
///  1. Read bytes from the picked photo (works on Web `blob:` URLs and mobile file paths).
///  2. Upload to S3 via `POST /upload` (multipart, field `image`).
///     Falls back to a base64 data-URL if S3 upload fails.
///  3. Attach the resulting URL to the job via `POST /jobs/:jobCode/upload-photo`.
///  4. Sync with `POST /reports` so the Admin Portal Field Reports table updates immediately.
class JobPhotoUploadService {
  final ApiClient apiClient;
  final SecureStorageService? secureStorageService;

  /// Cache of local path -> uploaded URL to avoid duplicate uploads on retry.
  final Map<String, String> _uploadedCache = {};

  JobPhotoUploadService({
    required this.apiClient,
    this.secureStorageService,
  });

  static String cleanJobCode(String orderId) => orderId.replaceAll('#', '').trim();

  bool isAlreadyUploaded(String localPath) => _uploadedCache.containsKey(localPath);

  Future<String> uploadJobPhoto({
    required String orderId,
    required String localPath,
    required String caption,
    required JobPhotoType type,
  }) async {
    final cached = _uploadedCache[localPath];
    if (cached != null) return cached;
    if (localPath.startsWith('http://') || localPath.startsWith('https://')) {
      return localPath;
    }

    final jobCode = cleanJobCode(orderId);
    final bytes = await XFile(localPath).readAsBytes();
    if (bytes.isEmpty) {
      throw Exception('Selected photo is empty.');
    }

    final folder = switch (type) {
      JobPhotoType.before => 'before-photos',
      JobPhotoType.after => 'after-photos',
      JobPhotoType.proof => 'proof-photos',
    };
    final fileName = '${jobCode}_${caption.replaceAll(RegExp(r'[^A-Za-z0-9]+'), '-')}_'
        '${DateTime.now().millisecondsSinceEpoch}.jpg';

    // 1. Upload to S3
    String? photoUrl;
    try {
      final formData = FormData.fromMap({
        'folder': folder,
        'image': MultipartFile.fromBytes(
          bytes,
          filename: fileName,
          contentType: DioMediaType('image', 'jpeg'),
        ),
      });
      final res = await apiClient.post('/upload', data: formData);
      final body = res.data;
      if (body is Map) {
        photoUrl = (body['url'] ?? body['imageUrl'])?.toString();
      }
    } catch (_) {
      photoUrl = null;
    }

    // 2. Fallback: base64 data URL (backend accepts "Photo URL or base64")
    if (photoUrl == null || photoUrl.isEmpty) {
      photoUrl = 'data:image/jpeg;base64,${base64Encode(bytes)}';
    }

    // 3. Attach to job in MongoDB
    final typeStr = switch (type) {
      JobPhotoType.before => 'BEFORE',
      JobPhotoType.after => 'AFTER',
      JobPhotoType.proof => 'PROOF',
    };
    final attachRes = await apiClient.post(
      '/jobs/${Uri.encodeComponent(jobCode)}/upload-photo',
      data: {
        'url': photoUrl,
        'caption': caption,
        'type': typeStr,
      },
    );
    if (attachRes.statusCode != 200 && attachRes.statusCode != 201) {
      throw Exception('Server rejected photo (${attachRes.statusCode}).');
    }

    _uploadedCache[localPath] = photoUrl;
    return photoUrl;
  }

  /// Automatically syncs with Admin Portal Field Reports collection (`/api/reports`).
  Future<void> syncFieldReport({
    required String orderId,
    required List<String> beforePhotos,
    List<String> afterPhotos = const [],
    String status = 'IN_PROGRESS',
    String workDescription = 'Before installation site photos captured and verified.',
  }) async {
    final cleanCode = cleanJobCode(orderId);

    String customerName = 'Customer';
    String customerPhone = '';
    String location = 'Service Location';

    String techName = '';
    String techId = '';

    try {
      final jobRes = await apiClient.get('/jobs/$cleanCode');
      if (jobRes.statusCode == 200) {
        final jobData = jobRes.data['data'] ?? jobRes.data['job'] ?? jobRes.data;
        if (jobData is Map) {
          final customer = jobData['customer'];
          if (customer is Map) {
            customerName = customer['name']?.toString() ?? customerName;
            customerPhone = customer['phone']?.toString() ?? customerPhone;
            location = customer['address']?.toString() ?? customer['city']?.toString() ?? location;
          }
          final assigned = jobData['assignedTechnicians'];
          if (assigned is List && assigned.isNotEmpty && assigned[0] is Map) {
            techName = assigned[0]['name']?.toString() ?? '';
            techId = assigned[0]['id']?.toString() ?? '';
          }
        }
      }
    } catch (_) {}

    if (secureStorageService != null) {
      final storedName = await secureStorageService!.read(key: AppConstants.userNameKey) ??
          await secureStorageService!.read(key: AppConstants.userSessionKey);
      final storedId = await secureStorageService!.read(key: AppConstants.userIdKey) ??
          await secureStorageService!.read(key: AppConstants.userSessionKey);
      if (storedName != null && storedName.isNotEmpty && storedName != 'Field Technician') {
        techName = storedName;
      }
      if (storedId != null && storedId.isNotEmpty) {
        techId = storedId;
      }
    }

    if (techName.isEmpty) techName = 'Field Technician';
    if (techId.isEmpty) techId = 'tech-1';

    final now = DateTime.now();
    final todayDate = now.toIso8601String().split('T')[0];
    final timeStr = "${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}";

    String sessionDate = todayDate;
    int sessionCount = 1;
    if (secureStorageService != null) {
      // Clear the reset flag since before-photos for this cycle have started
      await secureStorageService!.write(key: 'job_session_reset_$cleanCode', value: 'false');
      final sessionCountStr = await secureStorageService!.read(key: 'job_session_count_$cleanCode') ?? '1';
      sessionCount = int.tryParse(sessionCountStr) ?? 1;
      if (sessionCount > 1) {
        sessionDate = '$todayDate (Visit $sessionCount)';
      }
    }

    String? activeReportId;
    if (secureStorageService != null) {
      activeReportId = await secureStorageService!.read(key: 'job_active_report_id_$cleanCode');
    }

    try {
      final res = await apiClient.post(
        '/reports',
        data: {
          if (activeReportId != null && activeReportId.isNotEmpty) 'reportId': activeReportId,
          'technicianId': techId,
          'technicianName': techName,
          'jobCode': orderId.startsWith('#') ? orderId : '#$orderId',
          'date': sessionDate,
          'time': sessionCount > 1 ? '$timeStr (Visit $sessionCount)' : timeStr,
          'hoursWorked': 0,
          'jobStatus': status,
          'status': status == 'COMPLETED' ? 'COMPLETED' : 'PRESENT',
          'workDescription': workDescription,
          'activityType': 'Field Installation / Service',
          'beforePhotos': beforePhotos,
          'afterPhotos': afterPhotos,
          'isMultiDay': true,
          'dayNumber': sessionCount,
          'isNewSession': sessionCount > 1 && (activeReportId == null || activeReportId.isEmpty),
          'customerName': customerName,
          'customerPhone': customerPhone,
          'location': location,
        },
      );

      // Save the returned report _id so subsequent photo/status updates in THIS visit update this exact report
      if (res.statusCode == 200 || res.statusCode == 201) {
        final body = res.data;
        if (body is Map && body['data'] is Map && body['data']['_id'] != null) {
          final newReportId = body['data']['_id'].toString();
          if (secureStorageService != null && newReportId.isNotEmpty) {
            await secureStorageService!.write(key: 'job_active_report_id_$cleanCode', value: newReportId);
          }
        }
      }

      // Update the Job status in backend so job cards in web & mobile stay in sync
      try {
        await apiClient.put('/jobs/$cleanCode', data: {
          'status': status == 'COMPLETED' ? 'COMPLETED' : 'IN_PROGRESS',
        });
      } catch (_) {}
    } catch (_) {
      // Non-blocking sync to ensure smooth UI experience even on spotty internet
    }
  }
}
