import 'package:flutter_test/flutter_test.dart';
import 'package:sktechapp/features/dashboard/data/datasources/dashboard_remote_datasource.dart';
import 'package:sktechapp/features/dashboard/data/repositories/dashboard_repository_impl.dart';
import 'package:sktechapp/features/dashboard/domain/entities/dashboard_data.dart';
import 'package:sktechapp/features/dashboard/domain/usecases/get_dashboard_data_usecase.dart';

class _MockDashboardRemoteDataSourceImpl implements DashboardRemoteDataSource {
  @override
  Future<DashboardData> fetchDashboardData() async {
    return const DashboardData(
      technicianName: 'Rahul',
      technicianId: 'TECH-24058',
      isOnline: true,
      notificationCount: 3,
      totalEarnings: 8450.0,
      monthlyEarnings: 71950.0,
      todayEarnings: 0.0,
      overview: DashboardOverview(
        assigned: 8,
        inProgress: 2,
        completed: 14,
        pending: 3,
      ),
      activeJob: ActiveJob(
        orderId: '#ORD-88241',
        title: 'IP Camera 8-Channel System Installation',
        customer: 'Apex Logistics Hub',
        location: 'Sector 62, Industrial Area, Noida',
        status: 'In Progress',
        progress: 0.65,
        estimatedRemainingTime: '1h 45m',
      ),
      schedule: [
        ScheduleItemData(
          id: 'SCH-01',
          time: '09:30 AM',
          title: 'IP Camera Setup',
          location: 'Apex Logistics Hub',
          status: 'In Progress',
        ),
        ScheduleItemData(
          id: 'SCH-02',
          time: '01:00 PM',
          title: 'NVR Firmware Upgrade & Test',
          location: 'Vanguard Plaza, Tower B',
          status: 'Upcoming',
        ),
        ScheduleItemData(
          id: 'SCH-03',
          time: '04:15 PM',
          title: 'PTZ Dome Camera Inspection',
          location: 'Nexus Commerce Zone',
          status: 'Scheduled',
        ),
      ],
      performance: PerformanceSummaryData(
        completionRate: 94.8,
        averageRating: 4.9,
        hoursWorked: 38.5,
      ),
    );
  }
}

void main() {
  group('Dashboard Unit Tests', () {
    late _MockDashboardRemoteDataSourceImpl dataSource;
    late DashboardRepositoryImpl repository;
    late GetDashboardDataUseCase useCase;

    setUp(() {
      dataSource = _MockDashboardRemoteDataSourceImpl();
      repository = DashboardRepositoryImpl(remoteDataSource: dataSource);
      useCase = GetDashboardDataUseCase(repository: repository);
    });

    test('Fetch dashboard data returns complete technician data', () async {
      final data = await useCase.execute();

      expect(data.technicianName, 'Rahul');
      expect(data.technicianId, 'TECH-24058');
      expect(data.isOnline, isTrue);
      expect(data.overview.assigned, 8);
      expect(data.activeJob, isNotNull);
      expect(data.activeJob?.orderId, '#ORD-88241');
      expect(data.schedule.length, 3);
      expect(data.performance.completionRate, 94.8);
      expect(data.monthlyEarnings, 71950.0);
      expect(data.todayEarnings, 0.0);
    });
  });
}
