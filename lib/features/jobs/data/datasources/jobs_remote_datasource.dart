import 'dart:convert';
import '../../../../core/network/api_client.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/services/secure_storage_service.dart';
import '../../domain/entities/job_item.dart';

abstract class JobsRemoteDataSource {
  Future<List<JobItem>> fetchJobs({String? status, String? category});
  Future<bool> acceptJob(String jobId);
  Future<bool> declineJob(String jobId);
  Future<bool> startJob(String jobId);
  Future<bool> submitDailyReport({
    required String jobCode,
    required String status, // 'IN_PROGRESS' or 'COMPLETED'
    required String workDescription,
    num? hoursWorked,
    List<String> beforePhotos = const [],
    List<String> afterPhotos = const [],
  });
}

class JobsRemoteDataSourceImpl implements JobsRemoteDataSource {
  final ApiClient apiClient;
  final SecureStorageService secureStorageService;

  JobsRemoteDataSourceImpl({
    required this.apiClient,
    required this.secureStorageService,
  });

  @override
  Future<List<JobItem>> fetchJobs({String? status, String? category}) async {
    try {
      final creds = await Future.wait([
        secureStorageService.read(key: AppConstants.userNameKey),
        secureStorageService.read(key: AppConstants.userIdKey),
        secureStorageService.read(key: AppConstants.userSessionKey),
      ]);
      final storedName = creds[0];
      final storedId = creds[1];
      final storedSession = creds[2];

      String? technicianName = storedName;
      if (technicianName == null || technicianName.isEmpty) {
        if (storedSession != null && !storedSession.contains('@')) {
          technicianName = storedSession;
        }
      }

      // 1. Prepare query parameters
      final Map<String, dynamic> queryParams = {};
      if (technicianName != null && technicianName.isNotEmpty) {
        queryParams['technicianName'] = technicianName;
      }
      if (storedId != null && storedId.isNotEmpty) {
        queryParams['technicianId'] = storedId;
      }
      if (status != null && status != 'ALL') {
        queryParams['status'] = status;
      }

      // ⚡ Parallel-fetch /jobs and /tasks/my concurrently
      final jobsFuture = apiClient.get(
        '/jobs',
        queryParameters: queryParams.isNotEmpty ? queryParams : null,
      );
      final tasksFuture = apiClient.get('/tasks/my').then<dynamic>((v) => v).catchError((_) => null);

      final results = await Future.wait([jobsFuture, tasksFuture]);
      final jobsResponse = results[0];
      final tasksResponse = results[1];

      final List<JobItem> items = [];

      if (jobsResponse.statusCode == 200) {
        final rawJobs = jobsResponse.data['data'] ?? jobsResponse.data['jobs'] ?? jobsResponse.data;
        if (rawJobs is List) {
          for (final item in rawJobs) {
            if (item is Map<String, dynamic>) {
              items.add(JobItem.fromJson(item));
            }
          }
        }
      }

      // 2. Process tasks assigned to employee (/tasks/my)
      if (tasksResponse != null && tasksResponse.statusCode == 200) {
        final rawTasks = tasksResponse.data['data'] ?? tasksResponse.data;
        if (rawTasks is List) {
          for (final item in rawTasks) {
            if (item is Map<String, dynamic>) {
              final taskId = item['_id']?.toString() ?? '';
              if (!items.any((j) => j.id == taskId)) {
                items.add(JobItem.fromJson({
                  ...item,
                  'jobCode': item['jobCode'] ?? 'TSK-${item['_id']?.toString().substring(0, 5) ?? '001'}',
                  'serviceType': 'Internal Task',
                  'category': 'Assigned Tasks',
                }));
              }
            }
          }
        }
      }

      return items;
    } catch (e) {
      // Re-throw or return empty list
      return [];
    }
  }

  @override
  Future<bool> acceptJob(String jobId) async {
    try {
      final cleanId = jobId.replaceAll('#', '');
      final techId = await secureStorageService.read(key: AppConstants.userIdKey) ??
          await secureStorageService.read(key: AppConstants.userSessionKey) ??
          'tech-1';
      final techName = await secureStorageService.read(key: AppConstants.userNameKey) ??
          await secureStorageService.read(key: AppConstants.userSessionKey) ??
          'Technician';
      final techPhone = await secureStorageService.read(key: AppConstants.userPhoneKey) ?? '';

      final response = await apiClient.post(
        '/jobs/$cleanId/accept',
        data: {
          'technician': {
            'id': techId,
            'name': techName,
            'phone': techPhone,
          },
          'technicianName': techName,
          'technicianId': techId,
        },
      );
      return response.statusCode == 200 || response.statusCode == 201;
    } catch (_) {
      return false;
    }
  }

  @override
  Future<bool> declineJob(String jobId) async {
    try {
      final cleanId = jobId.replaceAll('#', '');
      final techId = await secureStorageService.read(key: AppConstants.userIdKey) ??
          await secureStorageService.read(key: AppConstants.userSessionKey) ??
          'tech-1';
      final techName = await secureStorageService.read(key: AppConstants.userNameKey) ??
          await secureStorageService.read(key: AppConstants.userSessionKey) ??
          'Technician';

      final response = await apiClient.post(
        '/jobs/$cleanId/reject',
        data: {
          'technicianId': techId,
          'technicianName': techName,
          'reason': 'Declined by technician via mobile app',
        },
      );
      return response.statusCode == 200 || response.statusCode == 201;
    } catch (_) {
      return false;
    }
  }

  @override
  Future<bool> startJob(String jobId) async {
    try {
      final cleanId = jobId.replaceAll('#', '');
      final response = await apiClient.put(
        '/jobs/$cleanId',
        data: {'status': 'IN_PROGRESS'},
      );
      return response.statusCode == 200 || response.statusCode == 201;
    } catch (_) {
      return false;
    }
  }

  @override
  Future<bool> submitDailyReport({
    required String jobCode,
    required String status,
    required String workDescription,
    num? hoursWorked,
    List<String> beforePhotos = const [],
    List<String> afterPhotos = const [],
  }) async {
    try {
      final cleanCode = jobCode.replaceAll('#', '').trim();
      final technicianName = await secureStorageService.read(key: AppConstants.userNameKey) ??
          await secureStorageService.read(key: AppConstants.userSessionKey) ??
          'Field Technician';
      final technicianId = await secureStorageService.read(key: AppConstants.userIdKey) ??
          await secureStorageService.read(key: AppConstants.userSessionKey) ??
          'TECH-01';

      final todayDate = DateTime.now().toIso8601String().split('T')[0];
      final timeStr = "${DateTime.now().hour.toString().padLeft(2, '0')}:${DateTime.now().minute.toString().padLeft(2, '0')}";

      final sessionCountStr = await secureStorageService.read(key: 'job_session_count_$cleanCode') ?? '1';
      final sessionCount = int.tryParse(sessionCountStr) ?? 1;
      String sessionDate = todayDate;
      if (sessionCount > 1) {
        sessionDate = '$todayDate (Visit $sessionCount)';
      }

      // 1. Gather Before Photos for this visit
      List<String> finalBefore = List<String>.from(beforePhotos);
      if (finalBefore.isEmpty) {
        final storedBefore = await secureStorageService.read(key: 'job_visit_before_photos_$cleanCode');
        if (storedBefore != null && storedBefore.isNotEmpty) {
          try {
            final parsed = jsonDecode(storedBefore);
            if (parsed is List) {
              finalBefore = parsed.map((e) => e.toString()).toList();
            }
          } catch (_) {}
        }
      }

      // 2. Gather After Photos for this visit
      List<String> finalAfter = List<String>.from(afterPhotos);
      if (finalAfter.isEmpty) {
        final storedAfter = await secureStorageService.read(key: 'job_visit_after_photos_$cleanCode');
        if (storedAfter != null && storedAfter.isNotEmpty) {
          try {
            final parsed = jsonDecode(storedAfter);
            if (parsed is List) {
              finalAfter = parsed.map((e) => e.toString()).toList();
            }
          } catch (_) {}
        }
      }

      // 3. Fallback: query job details for customer info & any missing photos
      String customerName = 'Customer';
      String customerPhone = '';
      String location = 'Service Location';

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
            if (finalBefore.isEmpty && jobData['beforePhotos'] is List) {
              finalBefore = (jobData['beforePhotos'] as List)
                  .map((p) => p is Map ? (p['url'] ?? '') : p.toString())
                  .where((p) => p.isNotEmpty)
                  .cast<String>()
                  .toList();
            }
            if (finalAfter.isEmpty && jobData['afterPhotos'] is List) {
              finalAfter = (jobData['afterPhotos'] as List)
                  .map((p) => p is Map ? (p['url'] ?? '') : p.toString())
                  .where((p) => p.isNotEmpty)
                  .cast<String>()
                  .toList();
            }
          }
        }
      } catch (_) {}

      // 4. Submit or update the single consolidated Daily Work Status Report for this visit
      final String? activeReportId = await secureStorageService.read(key: 'job_active_report_id_$cleanCode');

      final dedupedBefore = finalBefore.toSet().toList();
      final dedupedAfter = finalAfter.toSet().toList();

      final response = await apiClient.post(
        '/reports',
        data: {
          if (activeReportId != null && activeReportId.isNotEmpty) 'reportId': activeReportId,
          'technicianId': technicianId,
          'technicianName': technicianName,
          'jobCode': jobCode.startsWith('#') ? jobCode : '#$jobCode',
          'date': sessionDate,
          'time': sessionCount > 1 ? '$timeStr (Visit $sessionCount)' : timeStr,
          'hoursWorked': hoursWorked ?? 0,
          'jobStatus': status,
          'status': status == 'COMPLETED' ? 'COMPLETED' : 'PRESENT',
          'workDescription': workDescription,
          'activityType': 'Field Installation / Service',
          'beforePhotos': dedupedBefore,
          'afterPhotos': dedupedAfter,
          'isMultiDay': true,
          'dayNumber': sessionCount,
          'isNewSession': sessionCount > 1 && (activeReportId == null || activeReportId.isEmpty),
          'customerName': customerName,
          'customerPhone': customerPhone,
          'location': location,
        },
      );

      // 5. Update the Job status in backend
      try {
        await apiClient.put('/jobs/$cleanCode', data: {
          'status': status == 'COMPLETED' ? 'COMPLETED' : 'IN_PROGRESS',
          'fieldNotes': workDescription,
        });
      } catch (_) {}

      // 6. Clean up visit photos caches and active report ID so next session starts fresh
      await secureStorageService.delete(key: 'job_active_report_id_$cleanCode');
      await secureStorageService.delete(key: 'job_visit_before_photos_$cleanCode');
      await secureStorageService.delete(key: 'job_visit_after_photos_$cleanCode');

      return response.statusCode == 200 || response.statusCode == 201;
    } catch (_) {
      return false;
    }
  }
}
