import '../../../../core/network/api_client.dart';
import '../../domain/entities/installation_data.dart';
import '../../domain/repositories/installation_repository.dart';

class InstallationRepositoryImpl implements InstallationRepository {
  final ApiClient? apiClient;
  final Map<String, InstallationData> _cache = {};

  InstallationRepositoryImpl({this.apiClient});

  void seedData(String orderId, InstallationData data) {
    _cache[orderId] = data;
  }

  @override
  Future<InstallationData> getInstallationData(String orderId) async {
    if (_cache.containsKey(orderId)) {
      return _cache[orderId]!;
    }

    String customerName = 'Customer';
    String location = 'Service Location';
    String phone = '';
    String title = orderId;

    if (apiClient != null) {
      final cleanId = orderId.replaceAll('#', '').trim();
      dynamic responseData;

      try {
        final res = await apiClient!.get('/jobs/$cleanId');
        if (res.statusCode == 200) {
          responseData = res.data;
        }
      } catch (_) {
        try {
          final searchRes = await apiClient!.get('/jobs', queryParameters: {'search': cleanId});
          if (searchRes.statusCode == 200) {
            responseData = searchRes.data;
          }
        } catch (_) {}
      }

      if (responseData != null) {
        final raw = responseData['data'] ?? responseData['job'] ?? responseData;
        final Map<String, dynamic> data = (raw is List)
            ? (raw.isNotEmpty && raw.first is Map ? Map<String, dynamic>.from(raw.first as Map) : <String, dynamic>{})
            : (raw is Map ? Map<String, dynamic>.from(raw) : <String, dynamic>{});

        final rawCustomer = data['customer'];
        final Map<String, dynamic> customer = (rawCustomer is Map)
            ? Map<String, dynamic>.from(rawCustomer)
            : <String, dynamic>{};

        customerName = customer['name']?.toString() ??
            data['customerName']?.toString() ??
            data['clientName']?.toString() ??
            (rawCustomer is String && rawCustomer.isNotEmpty ? rawCustomer : 'Customer');

        location = customer['address']?.toString() ??
            customer['city']?.toString() ??
            data['location']?.toString() ??
            data['address']?.toString() ??
            'Service Location';

        phone = customer['phone']?.toString() ??
            data['customerPhone']?.toString() ??
            '';

        title = data['title']?.toString() ?? data['jobCode']?.toString() ?? orderId;
      }
    }

    final initialData = InstallationData(
      orderId: orderId,
      jobSummary: InstallationJobSummary(
        title: title,
        customerName: customerName,
        location: location,
        phone: phone,
        scheduledTime: '',
        estimatedDuration: '',
      ),
      timerData: const WorkTimerData(
        startTime: '',
        elapsedSeconds: 0,
        estimatedDuration: '',
        status: WorkTimerStatus.notStarted,
      ),
      tasks: const [],
      materials: const [],
    );

    _cache[orderId] = initialData;
    return initialData;
  }

  @override
  Future<InstallationData> saveInstallationData(InstallationData data) async {
    _cache[data.orderId] = data;
    return data;
  }
}
