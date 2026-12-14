import '../../../../core/error/exceptions.dart';
import '../../../../core/network/api_client.dart';
import '../../../../shared/enums/order_priority.dart';
import '../../domain/entities/work_progress_data.dart';
import 'work_progress_remote_datasource.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/services/secure_storage_service.dart';

class WorkProgressRemoteDataSourceImpl implements WorkProgressRemoteDataSource {
  final ApiClient apiClient;
  final SecureStorageService secureStorageService;

  WorkProgressRemoteDataSourceImpl({
    required this.apiClient,
    required this.secureStorageService,
  });

  @override
  Future<WorkProgressData> fetchWorkProgress(String orderId) async {
    try {
      final cleanOrderId = orderId.replaceAll('#', '').trim();
      dynamic responseData;
      
      if (cleanOrderId.isNotEmpty) {
        try {
          final response = await apiClient.get('/jobs/$cleanOrderId');
          if (response.statusCode == 200) {
            responseData = response.data;
          }
        } catch (_) {
          // Fallback to searching jobs
          try {
            final searchResponse = await apiClient.get('/jobs', queryParameters: {'search': cleanOrderId});
            if (searchResponse.statusCode == 200) {
              responseData = searchResponse.data;
            }
          } catch (_) {}
        }
      }

      if (responseData != null) {
        final raw = responseData['data'] ?? responseData['job'] ?? responseData;
        Map<String, dynamic> data = <String, dynamic>{};
        if (raw is List) {
          final matched = raw.firstWhere(
            (it) {
              if (it is! Map) return false;
              final code = (it['jobCode'] ?? it['orderNumber'] ?? it['id'] ?? it['_id'])
                  ?.toString()
                  .replaceAll('#', '')
                  .trim()
                  .toLowerCase();
              return code != null && (code == cleanOrderId.toLowerCase() || code.contains(cleanOrderId.toLowerCase()));
            },
            orElse: () => null,
          );
          if (matched is Map) {
            data = Map<String, dynamic>.from(matched);
          } else if (cleanOrderId.isEmpty && raw.isNotEmpty && raw.first is Map) {
            data = Map<String, dynamic>.from(raw.first as Map);
          }
        } else if (raw is Map) {
          data = Map<String, dynamic>.from(raw);
        }
        
        if (data.isNotEmpty) {
          final rawCustomer = data['customer'];
          final Map<String, dynamic> customer = (rawCustomer is Map)
              ? Map<String, dynamic>.from(rawCustomer)
              : <String, dynamic>{};
          
          final String customerName = customer['name']?.toString() ??
              data['customerName']?.toString() ??
              data['clientName']?.toString() ??
              (rawCustomer is String && rawCustomer.isNotEmpty ? rawCustomer : 'Customer');

          final String location = customer['address']?.toString() ??
              customer['city']?.toString() ??
              data['location']?.toString() ??
              data['address']?.toString() ??
              'Service Location';

          // Map priority
          OrderPriority priority = OrderPriority.medium;
          final rawPriority = data['priority']?.toString().toUpperCase();
          if (rawPriority == 'HIGH' || rawPriority == 'URGENT') {
            priority = OrderPriority.high;
          } else if (rawPriority == 'LOW') {
            priority = OrderPriority.low;
          }

          // Map status to WorkStatus
          WorkStatus workStatus = WorkStatus.notStarted;
          final backendStatus = data['status']?.toString().toUpperCase() ?? '';
          
          if (backendStatus == 'IN_PROGRESS') {
            workStatus = WorkStatus.inProgress;
          } else if (backendStatus == 'COMPLETED' || backendStatus == 'APPROVED' || backendStatus == 'WAITING_ADMIN_APPROVAL' || backendStatus == 'DELIVERED') {
            workStatus = WorkStatus.completed;
          }

          final String customerPhone = customer['phone']?.toString() ??
              customer['mobile']?.toString() ??
              data['phone']?.toString() ??
              data['contactNumber']?.toString() ??
              '';

          // Extract photos & reports to calculate genuine stage & progress
          final List rawBeforePhotos = (data['beforePhotos'] is List)
              ? (data['beforePhotos'] as List)
              : (data['workProgress'] is Map && data['workProgress']['beforeWorkPhotos'] is List)
                  ? (data['workProgress']['beforeWorkPhotos'] as List)
                  : [];
          final List rawAfterPhotos = (data['afterPhotos'] is List) ? (data['afterPhotos'] as List) : [];

          final bool hasBeforePhotos = rawBeforePhotos.isNotEmpty || backendStatus == 'BEFORE_PHOTOS_DONE';
          final bool hasAfterPhotos = rawAfterPhotos.isNotEmpty || backendStatus == 'AFTER_PHOTOS_DONE';
          final bool isJobCompleted = backendStatus == 'COMPLETED' ||
              backendStatus == 'WAITING_ADMIN_APPROVAL' ||
              backendStatus == 'APPROVED' ||
              backendStatus == 'DELIVERED';

          InstallationStage currentStage = InstallationStage.beforeInstallation;
          double overallProgress = 0.0;

          final String cleanCode = (data['jobCode']?.toString() ?? orderId).replaceAll('#', '').trim();
          final String? sessionResetFlag = await secureStorageService.read(key: 'job_session_reset_$cleanCode');
          final String? stageOverride = await secureStorageService.read(key: 'job_stage_$cleanCode');

          if (isJobCompleted) {
            currentStage = InstallationStage.workStatus;
            overallProgress = 1.0;
          } else if (stageOverride != null && stageOverride.isNotEmpty) {
            // Honor the exact active stage for the CURRENT session / visit
            switch (stageOverride) {
              case 'beforePhotos':
                currentStage = InstallationStage.beforeInstallation;
                overallProgress = 0.0;
                break;
              case 'installation':
                currentStage = InstallationStage.installation;
                overallProgress = 0.25;
                break;
              case 'afterPhotos':
                currentStage = InstallationStage.afterInstallation;
                overallProgress = 0.50;
                break;
              case 'workStatus':
                currentStage = InstallationStage.workStatus;
                overallProgress = 0.75;
                break;
              default:
                currentStage = InstallationStage.beforeInstallation;
                overallProgress = 0.0;
            }
          } else if (sessionResetFlag == 'true' || (sessionResetFlag != 'false' && backendStatus == 'IN_PROGRESS')) {
            // Fresh visit cycle: start from Before Photos
            currentStage = InstallationStage.beforeInstallation;
            overallProgress = 0.0;
          } else if (hasAfterPhotos) {
            currentStage = InstallationStage.workStatus;
            overallProgress = 0.67;
          } else if (hasBeforePhotos) {
            currentStage = InstallationStage.afterInstallation;
            overallProgress = 0.33;
          } else {
            currentStage = InstallationStage.beforeInstallation;
            overallProgress = 0.0;
          }

          // Check if current logged-in technician is a Sub-Technician on this job
          final myName = await secureStorageService.read(key: AppConstants.userNameKey) ?? '';
          final myId = await secureStorageService.read(key: AppConstants.userIdKey) ?? '';
          final List subTechs = (data['subTechnicians'] is List) ? (data['subTechnicians'] as List) : [];
          final bool isSubTech = subTechs.any((s) {
            final str = s?.toString().trim().toLowerCase() ?? '';
            return (myName.isNotEmpty && str == myName.trim().toLowerCase()) ||
                   (myId.isNotEmpty && str == myId.trim().toLowerCase());
          });

          final String mainTech = data['assignedTechnicianName']?.toString() ??
              data['assignedTechnician']?.toString() ??
              (data['assignedTechnicians'] is List && (data['assignedTechnicians'] as List).isNotEmpty
                  ? (data['assignedTechnicians'][0] is Map ? (data['assignedTechnicians'][0]['name'] ?? '') : data['assignedTechnicians'][0].toString())
                  : 'Main Technician');

          // Extract latest report details if available (from backend sync)
          final Map? latestReport = data['latestReport'] is Map ? (data['latestReport'] as Map) : null;
          final String repStatus = latestReport?['jobStatus']?.toString() ?? latestReport?['status']?.toString() ?? '';
          final String repDesc = latestReport?['workDescription']?.toString() ?? '';
          final List<String> repBefore = (latestReport?['beforePhotos'] is List)
              ? (latestReport!['beforePhotos'] as List).map((e) => e.toString()).toList()
              : [];
          final List<String> repAfter = (latestReport?['afterPhotos'] is List)
              ? (latestReport!['afterPhotos'] as List).map((e) => e.toString()).toList()
              : [];

          return WorkProgressData(
            orderId: data['jobCode']?.toString() ?? orderId,
            title: data['title']?.toString() ?? 'Job $orderId',
            customerName: customerName,
            customerPhone: customerPhone,
            location: location,
            priority: priority,
            workStatus: workStatus,
            currentStage: currentStage,
            overallProgress: overallProgress,
            estimatedRemainingTime: data['estimatedDuration']?.toString() ?? '2 Hours',
            startTime: data['scheduledTimeSlot']?.toString() ?? '09:00 AM',
            elapsedTime: '0h 0m',
            estimatedDuration: data['estimatedDuration']?.toString() ?? '2 Hours',
            technicianNote: data['fieldNotes']?.toString() ?? '',
            isSubTechnician: isSubTech,
            mainTechnicianName: mainTech,
            reportStatus: repStatus,
            reportDescription: repDesc,
            beforePhotos: repBefore.isNotEmpty ? repBefore : rawBeforePhotos.map((e) => e.toString()).toList(),
            afterPhotos: repAfter.isNotEmpty ? repAfter : rawAfterPhotos.map((e) => e.toString()).toList(),
          );
        }
      }

      return WorkProgressData(
        orderId: orderId,
        title: 'Job $orderId',
        customerName: 'Customer',
        customerPhone: '',
        location: 'Service Location',
        priority: OrderPriority.medium,
        workStatus: WorkStatus.inProgress,
        currentStage: InstallationStage.beforeInstallation,
        overallProgress: 0.0,
        estimatedRemainingTime: '2 Hours',
        startTime: '09:00 AM',
        elapsedTime: '0h 0m',
        estimatedDuration: '2 Hours',
        technicianNote: '',
      );
    } catch (_) {
      return WorkProgressData(
        orderId: orderId,
        title: 'Job $orderId',
        customerName: 'Customer',
        customerPhone: '',
        location: 'Service Location',
        priority: OrderPriority.medium,
        workStatus: WorkStatus.inProgress,
        currentStage: InstallationStage.beforeInstallation,
        overallProgress: 0.0,
        estimatedRemainingTime: '2 Hours',
        startTime: '09:00 AM',
        elapsedTime: '0h 0m',
        estimatedDuration: '2 Hours',
        technicianNote: '',
      );
    }
  }

  @override
  Future<WorkProgressData> updateStatus(String orderId, WorkStatus status) async {
    try {
      final cleanOrderId = orderId.replaceAll('#', '');
      final employeeId = await secureStorageService.read(key: AppConstants.userSessionKey);
      
      String backendStatus = 'IN_PROGRESS';
      if (status == WorkStatus.completed) {
        backendStatus = 'COMPLETED';
      } else if (status == WorkStatus.notStarted) {
        backendStatus = 'ASSIGNED'; // or similar
      }

      final response = await apiClient.put(
        '/jobs/$cleanOrderId',
        data: {
          'status': backendStatus,
          'technicianId': employeeId,
        }
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
         return fetchWorkProgress(orderId);
      } else {
        throw ServerException(message: 'Failed to update status');
      }
    } catch (e) {
      throw ServerException(message: e.toString());
    }
  }

  @override
  Future<WorkProgressData> saveNote(String orderId, String note) async {
    try {
      final cleanOrderId = orderId.replaceAll('#', '');
      final employeeId = await secureStorageService.read(key: AppConstants.userSessionKey);

      final response = await apiClient.put(
        '/jobs/$cleanOrderId',
        data: {
          'fieldNotes': note,
          'technicianId': employeeId,
        }
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
         return fetchWorkProgress(orderId);
      } else {
        throw ServerException(message: 'Failed to save note');
      }
    } catch (e) {
      throw ServerException(message: e.toString());
    }
  }
}
