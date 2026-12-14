import '../../../../core/constants/app_constants.dart';
import '../../../../core/network/api_client.dart';
import '../../../../core/services/secure_storage_service.dart';
import '../../domain/entities/dashboard_data.dart';
import 'dashboard_remote_datasource.dart';

class DashboardRemoteDataSourceImpl implements DashboardRemoteDataSource {
  final ApiClient apiClient;
  final SecureStorageService secureStorageService;

  DashboardRemoteDataSourceImpl({
    required this.apiClient,
    required this.secureStorageService,
  });

  @override
  Future<DashboardData> fetchDashboardData() async {
    try {
      final creds = await Future.wait([
        secureStorageService.read(key: AppConstants.userNameKey),
        secureStorageService.read(key: AppConstants.userIdKey),
        secureStorageService.read(key: AppConstants.userSessionKey),
        secureStorageService.read(key: AppConstants.userEmailKey),
      ]);
      var storedName = creds[0];
      var storedId = creds[1];
      final storedSession = creds[2];
      final storedEmail = creds[3];

      // Resolve technician credentials dynamically without hardcoded email
      final email = (storedEmail != null && storedEmail.isNotEmpty)
          ? storedEmail
          : ((storedSession != null && storedSession.contains('@')) ? storedSession : '');

      if ((storedName == null || storedName.isEmpty || storedId == null || storedId.isEmpty) && email.isNotEmpty) {
        try {
          final profileRes = await apiClient.get('/auth/profile', queryParameters: {'email': email});
          if (profileRes.statusCode == 200 && profileRes.data['success'] == true) {
            final pData = profileRes.data['data'] ?? {};
            storedName = pData['name']?.toString() ?? storedName;
            storedId = pData['id']?.toString() ?? pData['_id']?.toString() ?? storedId;
            if (storedName != null && storedName.isNotEmpty) {
              await Future.wait([
                secureStorageService.write(key: AppConstants.userNameKey, value: storedName),
                secureStorageService.write(key: 'user_name', value: storedName),
              ]);
            }
            if (storedId != null && storedId.isNotEmpty) {
              await Future.wait([
                secureStorageService.write(key: AppConstants.userIdKey, value: storedId),
                secureStorageService.write(key: 'user_id', value: storedId),
              ]);
            }
          }
        } catch (_) {}
      }

      final techName = storedName ?? '';
      final techId = storedId ?? '';

      final now2 = DateTime.now();
      final currentYearMonth2 = '${now2.year}-${now2.month.toString().padLeft(2, '0')}';

      // ⚡ Parallel-fetch jobs, expenses, and dedicated single-source-of-truth earnings
      final jobsFuture = apiClient.get(
        '/jobs',
        queryParameters: {
          if (techId.isNotEmpty) 'technicianId': techId,
          if (techName.isNotEmpty) 'technicianName': techName,
        },
      );
      final expFuture = apiClient.get(
        '/expenses/summary',
        queryParameters: {'month': currentYearMonth2},
      ).then<dynamic>((v) => v).catchError((_) => null);
      final earningsFuture = apiClient.get(
        '/jobs/technician-earnings-statement',
        queryParameters: {
          if (techId.isNotEmpty) 'id': techId,
          if (techName.isNotEmpty) 'name': techName,
        },
      ).then<dynamic>((v) => v).catchError((_) => null);

      final results = await Future.wait([jobsFuture, expFuture, earningsFuture]);
      final response = results[0];
      final expRes = results[1];
      final earningsRes = results[2];

      if (response.statusCode == 200 && response.data['success'] == true) {
        final List jobsList = (response.data['data'] as List?) ?? [];

        double myMonthlyExpenses = 0.0;
        int myExpensesCount = 0;
        double totalCompanyExpenses = 0.0;
        int totalExpensesCount = 0;
        try {
          if (expRes != null && expRes.statusCode == 200 && expRes.data['success'] == true) {
            final summary = expRes.data['summary'] as Map<String, dynamic>? ?? {};
            totalCompanyExpenses = (summary['thisMonthTotal'] ?? 0).toDouble();
            totalExpensesCount = (summary['thisMonthCount'] ?? 0) as int;

            final breakdown = (expRes.data['technicianBreakdown'] as List?) ?? [];
            final myNameLower = techName.toLowerCase();
            for (final t in breakdown) {
              if (t is! Map) continue;
              final tName = (t['technicianName'] ?? '').toString().toLowerCase().trim();
              if (tName.startsWith('office')) continue;
              if (myNameLower.isNotEmpty && (tName.contains(myNameLower) || myNameLower.contains(tName))) {
                myMonthlyExpenses = (t['monthTotal'] ?? 0).toDouble();
                myExpensesCount = (t['monthCount'] ?? 0) as int;
                break;
              }
            }
          }
        } catch (_) {}

        // Single source of truth earnings from live database statement
        double totalEarnings = 0.0;
        double monthlyEarnings = 0.0;
        double todayEarnings = 0.0;
        int completedCount = 0;

        if (earningsRes != null && earningsRes.statusCode == 200 && earningsRes.data != null && earningsRes.data['success'] == true) {
          final eData = earningsRes.data['data'] ?? {};
          totalEarnings = (eData['lifetimeEarnings'] as num?)?.toDouble() ?? 0.0;
          monthlyEarnings = (eData['thisMonthEarnings'] as num?)?.toDouble() ?? 0.0;
          todayEarnings = (eData['todayEarnings'] as num?)?.toDouble() ?? 0.0;
          completedCount = (eData['thisMonthJobsCount'] as num?)?.toInt() ?? 0;
        }

        int assignedCount = jobsList.length;
        int inProgressCount = 0;
        int pendingCount = 0;
        Map<String, dynamic>? activeJobMap;

        for (final item in jobsList) {
          if (item is! Map<String, dynamic>) continue;
          final status = (item['status'] ?? '').toString().toUpperCase();

          if (status == 'IN_PROGRESS' || status == 'ACCEPTED' || status == 'ASSIGNED') {
            inProgressCount++;
            activeJobMap ??= item;
          } else if (status == 'PENDING' || status == 'PENDING APPROVAL') {
            pendingCount++;
          }
        }

        // Cache the live values so app never resets to 0
        try {
          await secureStorageService.write(key: 'cached_total_earnings', value: totalEarnings.toString());
          await secureStorageService.write(key: 'cached_monthly_earnings', value: monthlyEarnings.toString());
          await secureStorageService.write(key: 'cached_today_earnings', value: todayEarnings.toString());
        } catch (_) {}

        return DashboardData(
          technicianName: techName.isNotEmpty ? techName : 'Technician',
          technicianId: techId,
          isOnline: true,
          notificationCount: 0,
          totalEarnings: totalEarnings,
          monthlyEarnings: monthlyEarnings,
          todayEarnings: todayEarnings,
          myMonthlyExpenses: myMonthlyExpenses,
          myExpensesCount: myExpensesCount,
          totalCompanyExpenses: totalCompanyExpenses,
          totalExpensesCount: totalExpensesCount,
          overview: DashboardOverview(
            assigned: assignedCount,
            inProgress: inProgressCount,
            completed: completedCount,
            pending: pendingCount,
          ),
          activeJob: activeJobMap != null
              ? ActiveJob(
                  orderId: activeJobMap['orderId'] ?? activeJobMap['jobNumber'] ?? activeJobMap['jobCode'] ?? '',
                  title: activeJobMap['title'] ?? activeJobMap['serviceType'] ?? 'Surveillance Installation',
                  customer: activeJobMap['customerName'] ?? activeJobMap['customer']?['name'] ?? '',
                  location: activeJobMap['location'] ?? activeJobMap['siteAddress'] ?? '',
                  status: activeJobMap['status'] ?? 'In Progress',
                  progress: 0.5,
                  estimatedRemainingTime: '2 hours',
                )
              : null,
          schedule: const [],
          performance: const PerformanceSummaryData(
            completionRate: 98.0,
            averageRating: 5.0,
            hoursWorked: 80.0,
          ),
        );
      }

      throw Exception('Failed to load dashboard data');
    } catch (_) {
      final employeeId = await secureStorageService.read(key: AppConstants.userIdKey);
      final storedName = await secureStorageService.read(key: AppConstants.userNameKey);
      final cachedMonthly = double.tryParse(await secureStorageService.read(key: 'cached_monthly_earnings') ?? '') ?? 0.0;
      final cachedToday = double.tryParse(await secureStorageService.read(key: 'cached_today_earnings') ?? '') ?? 0.0;
      final cachedTotal = double.tryParse(await secureStorageService.read(key: 'cached_total_earnings') ?? '') ?? 0.0;

      return DashboardData(
        technicianName: storedName ?? 'Technician',
        technicianId: employeeId ?? '',
        isOnline: true,
        notificationCount: 0,
        totalEarnings: cachedTotal,
        monthlyEarnings: cachedMonthly,
        todayEarnings: cachedToday,
        overview: const DashboardOverview(
          assigned: 0,
          inProgress: 0,
          completed: 0,
          pending: 0,
        ),
        activeJob: null,
        schedule: const [],
        performance: const PerformanceSummaryData(
          completionRate: 100.0,
          averageRating: 5.0,
          hoursWorked: 0.0,
        ),
      );
    }
  }
}
