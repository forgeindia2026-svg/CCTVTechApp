import 'package:dio/dio.dart';
import 'package:intl/intl.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/error/exceptions.dart';
import '../../../../core/network/api_client.dart';
import '../../../../core/services/secure_storage_service.dart';
import '../models/expense_model.dart';

abstract class ExpensesRemoteDataSource {
  Future<List<ExpenseModel>> getMyExpenses({String? month});
  Future<ExpenseModel> claimExpense({
    required double amount,
    required String category,
    required String date,
    String? time,
    String? notes,
    String? receiptPhoto,
    String? jobCode,
    String? paymentMode,
    String? fundSource,
    String? referenceId,
    String? expenseType,
    String? employeeName,
  });
}

class ExpensesRemoteDataSourceImpl implements ExpensesRemoteDataSource {
  final ApiClient apiClient;
  final SecureStorageService secureStorage;

  ExpensesRemoteDataSourceImpl({
    required this.apiClient,
    required this.secureStorage,
  });

  Future<Map<String, String>> _getTechnicianInfo() async {
    final name = await secureStorage.read(key: AppConstants.userNameKey) ??
        await secureStorage.read(key: 'user_name') ??
        '';
    final id = await secureStorage.read(key: AppConstants.userIdKey) ??
        await secureStorage.read(key: 'user_id') ??
        '';
    final email = await secureStorage.read(key: AppConstants.userEmailKey) ??
        await secureStorage.read(key: 'user_email') ??
        await secureStorage.read(key: AppConstants.userSessionKey) ??
        '';

    return {
      'name': name,
      'id': id,
      'email': email,
    };
  }

  @override
  Future<List<ExpenseModel>> getMyExpenses({String? month}) async {
    try {
      final tech = await _getTechnicianInfo();
      final currentMonth = month ?? DateFormat('yyyy-MM').format(DateTime.now());

      final queryParams = <String, dynamic>{
        'month': currentMonth,
      };

      if (tech['name'] != null && tech['name']!.isNotEmpty && tech['name'] != 'Technician') {
        queryParams['technicianName'] = tech['name'];
      }

      final response = await apiClient.get('/expenses', queryParameters: queryParams);

      if (response.statusCode == 200) {
        final dynamic raw = response.data;
        List<dynamic> list = [];
        if (raw is List) {
          list = raw;
        } else if (raw is Map && raw['data'] is List) {
          list = raw['data'];
        }

        final myExpenses = list
            .map((json) => ExpenseModel.fromJson(json as Map<String, dynamic>))
            .where((item) {
              if (tech['name'] != null && tech['name']!.isNotEmpty && tech['name'] != 'Technician') {
                final matchName = item.technicianName.toLowerCase() == tech['name']!.toLowerCase();
                final matchId = tech['id']!.isNotEmpty && item.technicianId == tech['id'];
                return matchName || matchId;
              }
              return true;
            })
            .toList();

        // Sort by date descending
        myExpenses.sort((a, b) => b.date.compareTo(a.date));
        return myExpenses;
      }
      return [];
    } on DioException catch (e) {
      throw ServerException(message: e.response?.data['message'] ?? e.message ?? 'Failed to load expenses');
    } catch (e) {
      throw ServerException(message: e.toString());
    }
  }

  @override
  Future<ExpenseModel> claimExpense({
    required double amount,
    required String category,
    required String date,
    String? time,
    String? notes,
    String? receiptPhoto,
    String? jobCode,
    String? paymentMode,
    String? fundSource,
    String? referenceId,
    String? expenseType,
    String? employeeName,
  }) async {
    try {
      final tech = await _getTechnicianInfo();
      final nowTime = time ?? DateFormat('hh:mm a').format(DateTime.now());

      final resolvedExpenseType = expenseType ?? 'TECHNICIAN';
      final resolvedTechName = tech['name']?.isNotEmpty == true ? tech['name']! : (tech['email'] ?? 'Technician');
      final resolvedEmployeeName = employeeName?.isNotEmpty == true ? employeeName! : (tech['name'] ?? '');

      final payload = {
        'technicianId': tech['id'] ?? '',
        'technicianName': resolvedTechName,
        'employeeName': resolvedEmployeeName,
        'expenseType': resolvedExpenseType,
        'fundSource': fundSource ?? 'Branch 1 Soolagiri Petty Cash',
        'amount': amount,
        'category': category,
        'date': date,
        'time': nowTime,
        'notes': notes ?? '',
        'receiptPhoto': receiptPhoto ?? '',
        'jobCode': jobCode ?? '',
        'referenceId': referenceId ?? '',
        'paymentMode': paymentMode ?? 'Petty Cash',
        'status': 'PENDING',
        'createdBy': tech['name'] ?? 'Technician',
      };

      final response = await apiClient.post('/expenses', data: payload);

      if (response.statusCode == 200 || response.statusCode == 201) {
        final data = response.data;
        if (data is Map && data['expense'] != null) {
          return ExpenseModel.fromJson(data['expense']);
        } else if (data is Map && data['data'] != null) {
          return ExpenseModel.fromJson(data['data']);
        } else if (data is Map) {
          return ExpenseModel.fromJson(Map<String, dynamic>.from(data));
        }
      }
      throw ServerException(message: response.data?['message'] ?? 'Failed to submit expense claim');
    } on DioException catch (e) {
      throw ServerException(message: e.response?.data['message'] ?? e.message ?? 'Failed to submit expense');
    } catch (e) {
      throw ServerException(message: e.toString());
    }
  }
}
