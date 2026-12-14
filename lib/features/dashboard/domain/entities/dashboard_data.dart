class DashboardOverview {
  final int assigned;
  final int inProgress;
  final int completed;
  final int pending;

  const DashboardOverview({
    required this.assigned,
    required this.inProgress,
    required this.completed,
    required this.pending,
  });
}

class ActiveJob {
  final String orderId;
  final String title;
  final String customer;
  final String location;
  final String status;
  final double progress;
  final String estimatedRemainingTime;

  const ActiveJob({
    required this.orderId,
    required this.title,
    required this.customer,
    required this.location,
    required this.status,
    required this.progress,
    required this.estimatedRemainingTime,
  });
}

class ScheduleItemData {
  final String id;
  final String time;
  final String title;
  final String location;
  final String status;

  const ScheduleItemData({
    required this.id,
    required this.time,
    required this.title,
    required this.location,
    required this.status,
  });
}

class PerformanceSummaryData {
  final double completionRate;
  final double averageRating;
  final double hoursWorked;

  const PerformanceSummaryData({
    required this.completionRate,
    required this.averageRating,
    required this.hoursWorked,
  });
}

class DashboardData {
  final String technicianName;
  final String technicianId;
  final bool isOnline;
  final int notificationCount;
  final DashboardOverview overview;
  final ActiveJob? activeJob;
  final List<ScheduleItemData> schedule;
  final PerformanceSummaryData performance;
  final double totalEarnings;
  final double monthlyEarnings;
  final double todayEarnings;
  final double myMonthlyExpenses;
  final int myExpensesCount;
  final double totalCompanyExpenses;
  final int totalExpensesCount;

  const DashboardData({
    required this.technicianName,
    required this.technicianId,
    required this.isOnline,
    required this.notificationCount,
    required this.overview,
    this.activeJob,
    required this.schedule,
    required this.performance,
    required this.totalEarnings,
    this.monthlyEarnings = 0.0,
    this.todayEarnings = 0.0,
    this.myMonthlyExpenses = 0.0,
    this.myExpensesCount = 0,
    this.totalCompanyExpenses = 0.0,
    this.totalExpensesCount = 0,
  });

  factory DashboardData.initial() {
    return const DashboardData(
      technicianName: 'Technician',
      technicianId: 'SK-TECH',
      isOnline: true,
      notificationCount: 0,
      totalEarnings: 0.0,
      monthlyEarnings: 0.0,
      todayEarnings: 0.0,
      myMonthlyExpenses: 0.0,
      myExpensesCount: 0,
      totalCompanyExpenses: 0.0,
      totalExpensesCount: 0,
      overview: DashboardOverview(
        assigned: 0,
        inProgress: 0,
        completed: 0,
        pending: 0,
      ),
      activeJob: null,
      schedule: [],
      performance: PerformanceSummaryData(
        completionRate: 0.0,
        averageRating: 0.0,
        hoursWorked: 0.0,
      ),
    );
  }
}
