import 'package:dio/dio.dart';
import 'package:intl/intl.dart';
import '../../../../core/error/exceptions.dart';
import '../../../../core/services/secure_storage_service.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/network/api_client.dart';
import '../models/attendance_model.dart';

abstract class AttendanceRemoteDataSource {
  Future<AttendanceModel?> getTodayAttendance();
  Future<AttendanceModel> punchIn({
    String? punchInPhoto,
    String? location,
    double? latitude,
    double? longitude,
  });
  Future<AttendanceModel> punchOut({
    required String notes,
    required String voiceNoteUrl,
    String? checkOutLocation,
    double? checkOutLatitude,
    double? checkOutLongitude,
  });
  Future<List<AttendanceModel>> getAttendanceHistory();
}

class AttendanceRemoteDataSourceImpl implements AttendanceRemoteDataSource {
  final ApiClient apiClient;
  final SecureStorageService secureStorage;

  AttendanceRemoteDataSourceImpl({required this.apiClient, required this.secureStorage});

  Future<Map<String, String>> _getUserDetails() async {
    final email = await secureStorage.read(key: AppConstants.userEmailKey) ??
        await secureStorage.read(key: 'user_email') ??
        await secureStorage.read(key: AppConstants.userSessionKey) ??
        '';
    final name = await secureStorage.read(key: AppConstants.userNameKey) ??
        await secureStorage.read(key: 'user_name') ??
        'Technician';
    final id = await secureStorage.read(key: AppConstants.userIdKey) ??
        await secureStorage.read(key: 'user_id') ??
        '';
    return {'email': email, 'name': name, 'id': id};
  }

  @override
  Future<AttendanceModel?> getTodayAttendance() async {
    try {
      final user = await _getUserDetails();
      final myId = (user['id'] ?? '').trim();
      final myEmail = (user['email'] ?? '').trim().toLowerCase();
      final myName = (user['name'] ?? '').trim().toLowerCase();

      final response = await apiClient.get('/attendance/today', queryParameters: {
        if (myEmail.isNotEmpty) 'email': myEmail,
        if (myId.isNotEmpty) 'technicianId': myId,
        if (myName.isNotEmpty && myName != 'technician') 'technicianName': user['name'],
      });

      bool matchesUser(Map<String, dynamic> item) {
        final tId = (item['technicianId'] ?? '').toString().trim();
        final tEmail = (item['email'] ?? '').toString().trim().toLowerCase();
        final tName = (item['technicianName'] ?? '').toString().trim().toLowerCase();

        final matchesId = myId.isNotEmpty && (tId == myId || tEmail == myId);
        final matchesEmail = myEmail.isNotEmpty && (tEmail == myEmail || tId == myEmail);
        final matchesName = myName.isNotEmpty && myName != 'technician' && tName == myName;
        return matchesId || matchesEmail || matchesName;
      }

      // 1. If backend returned a List of today attendances: [ { ... }, { ... } ]
      if (response.data is List) {
        final list = response.data as List;
        for (final item in list) {
          if (item is Map<String, dynamic> && matchesUser(item)) {
            return AttendanceModel.fromJson(item);
          }
        }
      }

      // 2. If backend returned a Map: { success: true, attendance: { ... } or data: [...] }
      if (response.data is Map) {
        final map = response.data as Map;
        final rec = map['attendance'] ?? map['data'];
        if (rec is Map<String, dynamic> && matchesUser(rec)) {
          return AttendanceModel.fromJson(rec);
        } else if (rec is List) {
          for (final item in rec) {
            if (item is Map<String, dynamic> && matchesUser(item)) {
              return AttendanceModel.fromJson(item);
            }
          }
        }
      }

      // 3. Fallback: Query /attendance history for today's date if /attendance/today didn't match directly
      final history = await getAttendanceHistory();
      final now = DateTime.now();
      final todayStr = DateFormat('yyyy-MM-dd').format(now);
      for (final item in history) {
        final cleanDate = item.date.split('T')[0];
        if (cleanDate == todayStr) {
          return item;
        }
      }

      return null;
    } on DioException catch (_) {
      try {
        final history = await getAttendanceHistory();
        final now = DateTime.now();
        final todayStr = DateFormat('yyyy-MM-dd').format(now);
        for (final item in history) {
          final cleanDate = item.date.split('T')[0];
          if (cleanDate == todayStr) {
            return item;
          }
        }
      } catch (_) {}
      return null;
    } catch (_) {
      try {
        final history = await getAttendanceHistory();
        final now = DateTime.now();
        final todayStr = DateFormat('yyyy-MM-dd').format(now);
        for (final item in history) {
          final cleanDate = item.date.split('T')[0];
          if (cleanDate == todayStr) {
            return item;
          }
        }
      } catch (_) {}
      return null;
    }
  }

  @override
  Future<AttendanceModel> punchIn({
    String? punchInPhoto,
    String? location,
    double? latitude,
    double? longitude,
  }) async {
    try {
      final user = await _getUserDetails();
      final response = await apiClient.post('/attendance/check-in', data: {
        'technicianId': user['id']!.isNotEmpty ? user['id'] : user['email'], 
        'technicianName': user['name']!.isNotEmpty ? user['name'] : user['email'],
        'email': user['email'],
        if (punchInPhoto != null && punchInPhoto.isNotEmpty) 'punchInPhoto': punchInPhoto,
        if (location != null && location.isNotEmpty) 'location': location,
        if (latitude != null) 'latitude': latitude,
        if (longitude != null) 'longitude': longitude,
      });
      if (response.data['success'] == true && response.data['attendance'] != null) {
        return AttendanceModel.fromJson(response.data['attendance']);
      }
      throw ServerException(message: response.data['message'] ?? 'Failed to punch in');
    } on DioException catch (e) {
      throw ServerException(message: e.response?.data['message'] ?? e.message ?? '');
    } catch (e) {
      throw ServerException(message: e.toString());
    }
  }

  @override
  Future<AttendanceModel> punchOut({
    required String notes,
    required String voiceNoteUrl,
    String? checkOutLocation,
    double? checkOutLatitude,
    double? checkOutLongitude,
  }) async {
    try {
      final user = await _getUserDetails();
      final response = await apiClient.post('/attendance/check-out', data: {
        'technicianId': user['id']!.isNotEmpty ? user['id'] : user['email'],
        'technicianName': user['name']!.isNotEmpty ? user['name'] : user['email'],
        'email': user['email'],
        'notes': notes,
        'voiceNoteUrl': voiceNoteUrl,
        if (checkOutLocation != null && checkOutLocation.isNotEmpty) 'checkOutLocation': checkOutLocation,
        if (checkOutLatitude != null) 'checkOutLatitude': checkOutLatitude,
        if (checkOutLongitude != null) 'checkOutLongitude': checkOutLongitude,
      });
      if (response.data['success'] == true && response.data['attendance'] != null) {
        return AttendanceModel.fromJson(response.data['attendance']);
      }
      throw ServerException(message: response.data['message'] ?? 'Failed to punch out');
    } on DioException catch (e) {
      throw ServerException(message: e.response?.data['message'] ?? e.message ?? '');
    } catch (e) {
      throw ServerException(message: e.toString());
    }
  }

  @override
  Future<List<AttendanceModel>> getAttendanceHistory() async {
    try {
      final user = await _getUserDetails();
      final response = await apiClient.get('/attendance', queryParameters: {
        if (user['id']!.isNotEmpty) 'technicianId': user['id'],
        if (user['name']!.isNotEmpty && user['name'] != 'Technician') 'technicianName': user['name'],
        if (user['email']!.isNotEmpty) 'email': user['email'],
      });
      if (response.statusCode == 200) {
        final dynamic raw = response.data;
        List<dynamic> data = [];
        if (raw is List) {
          data = raw;
        } else if (raw is Map) {
          data = (raw['data'] as List?) ??
              (raw['attendance'] as List?) ??
              (raw['history'] as List?) ??
              (raw['records'] as List?) ??
              [];
        }
        return data
            .whereType<Map<String, dynamic>>()
            .map((json) => AttendanceModel.fromJson(json))
            .toList();
      }
      return [];
    } on DioException catch (e) {
      throw ServerException(message: e.response?.data['message'] ?? e.message ?? '');
    } catch (e) {
      throw ServerException(message: e.toString());
    }
  }
}
