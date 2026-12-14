import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../../../core/network/api_client.dart';
import '../../../../core/routes/app_routes.dart';
import '../../../../core/theme/sk_colors.dart';
import '../../../../core/theme/sk_spacing.dart';
import '../../../../core/widgets/sk_glass_background.dart';
import '../../../../core/widgets/sk_section_header.dart';
import '../../../../core/di/injection_container.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/widgets/sk_sidebar_drawer.dart';
import '../../../../shared/widgets/technician_bottom_navigation.dart';
import '../bloc/dashboard_bloc.dart';
import '../bloc/dashboard_event.dart';
import '../bloc/dashboard_state.dart';
import '../../domain/entities/dashboard_data.dart';
import '../../../attendance/presentation/widgets/attendance_card.dart';
import '../../../attendance/presentation/bloc/attendance_bloc.dart';
import '../../../attendance/presentation/bloc/attendance_event.dart';
import '../widgets/dashboard_header.dart';
import '../widgets/overview_card.dart';
import '../widgets/search_banner_widget.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  DateTime? _lastBackPressTime;
  List<Map<String, dynamic>> _topTechnicians = [];
  bool _isLoadingLeaderboard = true;

  @override
  void initState() {
    super.initState();
    context.read<DashboardBloc>().add(const FetchDashboardDataEvent());
    _loadLeaderboardPreview();
  }

  Future<void> _loadLeaderboardPreview() async {
    try {
      final apiClient = sl<ApiClient>();
      final res = await apiClient.get('/jobs/technicians-overview');

      final List<Map<String, dynamic>> parsedTechs = [];
      final Map<String, String> avatarMap = {
        'ajith': 'https://sk-cctv-website.s3.ap-south-1.amazonaws.com/reports/1789725387359-235675824-1000152316.jpg',
        'poovaras': 'https://sk-cctv-website.s3.ap-south-1.amazonaws.com/reports/1789104152347-443849246-1000259550.jpg',
        'naveen': 'https://sk-cctv-website.s3.ap-south-1.amazonaws.com/reports/1792549850102-99905664-129747.jpg',
        'ganesan': 'https://sk-cctv-website.s3.ap-south-1.amazonaws.com/reports/1789401180431-991599901-IMG_6215.jpg',
        'saran': 'https://sk-cctv-website.s3.ap-south-1.amazonaws.com/reports/1789401180431-991599901-IMG_6215.jpg',
        'gopinath': 'https://sk-cctv-website.s3.ap-south-1.amazonaws.com/reports/1791885411567-727403576-IMG20260501124036.jpg',
      };

      if (res.statusCode == 200 && res.data != null && res.data['success'] == true) {
        final Map<String, dynamic> data = Map<String, dynamic>.from(res.data['data'] as Map);

        data.forEach((techName, val) {
          if (val is! Map) return;
          final stats = Map<String, dynamic>.from(val);
          final double monthlyEarn = (stats['monthlyEarnings'] as num?)?.toDouble() ?? 0.0;
          final double totalEarn = (stats['totalEarnings'] as num?)?.toDouble() ?? 0.0;
          final int completed = (stats['totalCompleted'] as num?)?.toInt() ?? 0;

          String avatar = '';
          final lower = techName.toLowerCase();
          avatarMap.forEach((k, v) {
            if (lower.contains(k) && avatar.isEmpty) {
              avatar = v;
            }
          });

          parsedTechs.add({
            'name': techName,
            'earnings': monthlyEarn,
            'totalEarnings': totalEarn,
            'completed': completed,
            'avatar': avatar,
          });
        });
      }

      parsedTechs.sort((a, b) {
        final cmp = (b['earnings'] as double).compareTo(a['earnings'] as double);
        if (cmp != 0) return cmp;
        return (b['totalEarnings'] as double).compareTo(a['totalEarnings'] as double);
      });

      for (int i = 0; i < parsedTechs.length; i++) {
        parsedTechs[i]['rank'] = i + 1;
      }

      if (mounted) {
        setState(() {
          _topTechnicians = parsedTechs.take(3).toList();
          _isLoadingLeaderboard = false;
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() => _isLoadingLeaderboard = false);
      }
    }
  }

  void _handleBackPress() {
    final now = DateTime.now();
    if (_lastBackPressTime == null ||
        now.difference(_lastBackPressTime!) > const Duration(seconds: 2)) {
      _lastBackPressTime = now;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Press back again to exit app'),
          duration: Duration(seconds: 2),
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }
    SystemNavigator.pop();
  }

  void _onBottomNavTapped(int index) {
    switch (index) {
      case 0:
        break; // Home
      case 1:
        context.go(AppRoutes.jobs);
        break;
      case 2:
        context.go(AppRoutes.chat);
        break;
      case 3:
        context.go(AppRoutes.reports);
        break;
      case 4:
        context.go(AppRoutes.profile);
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (didPop) return;
        _handleBackPress();
      },
      child: Scaffold(
        drawer: const SkSidebarDrawer(),
      body: SkGlassBackground(
        child: SafeArea(
          child: BlocBuilder<DashboardBloc, DashboardState>(
            builder: (context, state) {
              final data = state is DashboardLoadedState ? state.data : DashboardData.initial();

              return RefreshIndicator(
                color: SkColors.primary,
                onRefresh: () async {
                  context.read<DashboardBloc>().add(const RefreshDashboardDataEvent());
                  context.read<AttendanceBloc>().add(const FetchTodayAttendanceEvent());
                },
                child: SingleChildScrollView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: SkSpacing.paddingMd,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // 1. Header
                      DashboardHeader(
                        technicianName: data.technicianName,
                        technicianId: data.technicianId,
                        notificationCount: data.notificationCount,
                        onNotificationTap: () => context.push(AppRoutes.notifications),
                        onProfileTap: () => context.push(AppRoutes.profile),
                      ),
                      const SizedBox(height: SkSpacing.md),
                      
                      // Attendance Card
                      const AttendanceCard(),
                      const SizedBox(height: SkSpacing.md),

                      // 2. Amazon/Flipkart Search & Featured Banner
                      SearchBannerWidget(
                        onSearchTap: () => context.push(AppRoutes.workProgress),
                        onScanTap: () => context.push(AppRoutes.workProgress),
                      ),
                      const SizedBox(height: SkSpacing.lg),

                      // 2. Earnings KPI Cards (This Month & Today)
                      const SkSectionHeader(title: 'Earnings Overview'),
                      const SizedBox(height: SkSpacing.xs),
                      Row(
                        children: [
                          // 1. This Month's Earnings (Indigo Theme matching Website)
                          Expanded(
                            child: InkWell(
                              borderRadius: BorderRadius.circular(20),
                              onTap: () => context.push(
                                AppRoutes.earningsBreakdown,
                                extra: {
                                  'monthlyEarnings': data.monthlyEarnings,
                                  'todayEarnings': data.todayEarnings,
                                },
                              ),
                              child: Container(
                                padding: const EdgeInsets.all(SkSpacing.md),
                                decoration: BoxDecoration(
                                  gradient: const LinearGradient(
                                    colors: [Color(0xFF4F46E5), Color(0xFF4338CA)],
                                    begin: Alignment.topLeft,
                                    end: Alignment.bottomRight,
                                  ),
                                  borderRadius: BorderRadius.circular(20),
                                  boxShadow: [
                                    BoxShadow(
                                      color: const Color(0xFF4F46E5).withValues(alpha: 0.3),
                                      blurRadius: 12,
                                      offset: const Offset(0, 4),
                                    ),
                                  ],
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                      children: [
                                        const Expanded(
                                          child: Text(
                                            'THIS MONTH',
                                            style: TextStyle(
                                              color: Colors.white70,
                                              fontSize: 10,
                                              fontWeight: FontWeight.w900,
                                              letterSpacing: 0.8,
                                            ),
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                        ),
                                        Container(
                                          padding: const EdgeInsets.all(6),
                                          decoration: BoxDecoration(
                                            color: Colors.white.withValues(alpha: 0.2),
                                            borderRadius: BorderRadius.circular(10),
                                          ),
                                          child: const Icon(
                                            Icons.trending_up_rounded,
                                            color: Colors.white,
                                            size: 16,
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: SkSpacing.sm),
                                    FittedBox(
                                      fit: BoxFit.scaleDown,
                                      alignment: Alignment.centerLeft,
                                      child: Text(
                                        '₹${NumberFormat('#,##,###').format(data.monthlyEarnings.toInt())}',
                                        style: const TextStyle(
                                          color: Colors.white,
                                          fontSize: 22,
                                          fontWeight: FontWeight.w900,
                                          letterSpacing: -0.5,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(height: SkSpacing.xxs),
                                    const Text(
                                      'Earned this month',
                                      style: TextStyle(
                                        color: Colors.white70,
                                        fontSize: 10,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: SkSpacing.sm),
                          // 2. Today's Earnings (Pink Theme matching Website)
                          Expanded(
                            child: InkWell(
                              borderRadius: BorderRadius.circular(20),
                              onTap: () => context.push(
                                AppRoutes.earningsBreakdown,
                                extra: {
                                  'monthlyEarnings': data.monthlyEarnings,
                                  'todayEarnings': data.todayEarnings,
                                },
                              ),
                              child: Container(
                                padding: const EdgeInsets.all(SkSpacing.md),
                                decoration: BoxDecoration(
                                  gradient: const LinearGradient(
                                    colors: [Color(0xFFEC4899), Color(0xFFDB2777)],
                                    begin: Alignment.topLeft,
                                    end: Alignment.bottomRight,
                                  ),
                                  borderRadius: BorderRadius.circular(20),
                                  boxShadow: [
                                    BoxShadow(
                                      color: const Color(0xFFEC4899).withValues(alpha: 0.3),
                                      blurRadius: 12,
                                      offset: const Offset(0, 4),
                                    ),
                                  ],
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                      children: [
                                        const Expanded(
                                          child: Text(
                                            'TODAY',
                                            style: TextStyle(
                                              color: Colors.white70,
                                              fontSize: 10,
                                              fontWeight: FontWeight.w900,
                                              letterSpacing: 0.8,
                                            ),
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                        ),
                                        Container(
                                          padding: const EdgeInsets.all(6),
                                          decoration: BoxDecoration(
                                            color: Colors.white.withValues(alpha: 0.2),
                                            borderRadius: BorderRadius.circular(10),
                                          ),
                                          child: const Icon(
                                            Icons.bolt_rounded,
                                            color: Colors.white,
                                            size: 16,
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: SkSpacing.sm),
                                    FittedBox(
                                      fit: BoxFit.scaleDown,
                                      alignment: Alignment.centerLeft,
                                      child: Text(
                                        '₹${NumberFormat('#,##,###').format(data.todayEarnings.toInt())}',
                                        style: const TextStyle(
                                          color: Colors.white,
                                          fontSize: 22,
                                          fontWeight: FontWeight.w900,
                                          letterSpacing: -0.5,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(height: SkSpacing.xxs),
                                    const Text(
                                      'Earned today',
                                      style: TextStyle(
                                        color: Colors.white70,
                                        fontSize: 10,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: SkSpacing.lg),

                      // 2b. Expense KPI Cards (My Expenses & Total Company Expenses)
                      const SkSectionHeader(title: 'Expense Overview'),
                      const SizedBox(height: SkSpacing.xs),
                      Row(
                        children: [
                          // My This Month's Expenses (Red - Clickable)
                          Expanded(
                            child: InkWell(
                              borderRadius: BorderRadius.circular(20),
                              onTap: () => context.push(AppRoutes.expenses),
                              child: Container(
                                padding: const EdgeInsets.all(SkSpacing.md),
                                decoration: BoxDecoration(
                                  gradient: const LinearGradient(
                                    colors: [Color(0xFFDC2626), Color(0xFFB91C1C)],
                                    begin: Alignment.topLeft,
                                    end: Alignment.bottomRight,
                                  ),
                                  borderRadius: BorderRadius.circular(20),
                                  boxShadow: [
                                    BoxShadow(
                                      color: const Color(0xFFDC2626).withValues(alpha: 0.3),
                                      blurRadius: 12,
                                      offset: const Offset(0, 4),
                                    ),
                                  ],
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                      children: [
                                        const Expanded(
                                          child: Text(
                                            'MY THIS\nMONTH\'S\nEXPENSES',
                                            style: TextStyle(
                                              color: Colors.white70,
                                              fontSize: 10,
                                              fontWeight: FontWeight.w900,
                                              letterSpacing: 0.8,
                                            ),
                                          ),
                                        ),
                                        Container(
                                          padding: const EdgeInsets.all(6),
                                          decoration: BoxDecoration(
                                            color: Colors.white.withValues(alpha: 0.2),
                                            borderRadius: BorderRadius.circular(10),
                                          ),
                                          child: const Icon(
                                            Icons.arrow_forward_ios_rounded,
                                            color: Colors.white,
                                            size: 13,
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: SkSpacing.sm),
                                    FittedBox(
                                      fit: BoxFit.scaleDown,
                                      alignment: Alignment.centerLeft,
                                      child: Text(
                                        '₹${NumberFormat('#,##,###').format(data.myMonthlyExpenses.toInt())}',
                                        style: const TextStyle(
                                          color: Colors.white,
                                          fontSize: 22,
                                          fontWeight: FontWeight.w900,
                                          letterSpacing: -0.5,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(height: SkSpacing.xxs),
                                    Text(
                                      '${data.myExpensesCount} daily claims • Tap to view',
                                      style: const TextStyle(
                                        color: Colors.white70,
                                        fontSize: 10,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: SkSpacing.sm),
                          // Total Company Expenses (Orange/Amber - Non-Clickable Info Card)
                          Expanded(
                            child: Container(
                              padding: const EdgeInsets.all(SkSpacing.md),
                              decoration: BoxDecoration(
                                gradient: const LinearGradient(
                                  colors: [Color(0xFFD97706), Color(0xFFB45309)],
                                  begin: Alignment.topLeft,
                                  end: Alignment.bottomRight,
                                ),
                                borderRadius: BorderRadius.circular(20),
                                boxShadow: [
                                  BoxShadow(
                                    color: const Color(0xFFD97706).withValues(alpha: 0.3),
                                    blurRadius: 12,
                                    offset: const Offset(0, 4),
                                  ),
                                ],
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                    children: [
                                      const Expanded(
                                        child: Text(
                                          'TOTAL\nCOMPANY\nEXPENSES',
                                          style: TextStyle(
                                            color: Colors.white70,
                                            fontSize: 10,
                                            fontWeight: FontWeight.w900,
                                            letterSpacing: 0.8,
                                          ),
                                        ),
                                      ),
                                      Container(
                                        padding: const EdgeInsets.all(6),
                                        decoration: BoxDecoration(
                                          color: Colors.white.withValues(alpha: 0.2),
                                          borderRadius: BorderRadius.circular(10),
                                        ),
                                        child: const Icon(
                                          Icons.layers_rounded,
                                          color: Colors.white,
                                          size: 16,
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: SkSpacing.sm),
                                  FittedBox(
                                    fit: BoxFit.scaleDown,
                                    alignment: Alignment.centerLeft,
                                    child: Text(
                                      '₹${NumberFormat('#,##,###').format(data.totalCompanyExpenses.toInt())}',
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 22,
                                        fontWeight: FontWeight.w900,
                                        letterSpacing: -0.5,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: SkSpacing.xxs),
                                  Text(
                                    '${data.totalExpensesCount} company claims',
                                    style: const TextStyle(
                                      color: Colors.white70,
                                      fontSize: 10,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: SkSpacing.lg),

                      // 3. Today's Overview
                      SkSectionHeader(title: l10n.todaysOverview),
                      const SizedBox(height: SkSpacing.xs),
                      GridView.count(
                        crossAxisCount: 2,
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        crossAxisSpacing: SkSpacing.sm,
                        mainAxisSpacing: SkSpacing.sm,
                        childAspectRatio: 1.4, // Reduced from 1.8 to prevent bottom overflow
                        children: [
                          OverviewCard(
                            label: l10n.kpiAssigned,
                            count: data.overview.assigned,
                            icon: Icons.assignment_outlined,
                            accentColor: SkColors.info,
                            onTap: () => context.push(AppRoutes.jobs),
                          ),
                          OverviewCard(
                            label: l10n.kpiInProgress,
                            count: data.overview.inProgress,
                            icon: Icons.build_circle_outlined,
                            accentColor: SkColors.warning,
                            onTap: () => context.push(AppRoutes.jobs),
                          ),
                          OverviewCard(
                            label: l10n.kpiCompleted,
                            count: data.overview.completed,
                            icon: Icons.check_circle_outline_rounded,
                            accentColor: SkColors.success,
                            onTap: () => context.push(AppRoutes.jobs),
                          ),
                          OverviewCard(
                            label: l10n.kpiPending,
                            count: data.overview.pending,
                            icon: Icons.pending_actions_rounded,
                            accentColor: SkColors.secondary,
                            onTap: () => context.push(AppRoutes.jobs),
                          ),
                        ],
                      ),
                      const SizedBox(height: SkSpacing.md),

                      // 4. Leadership Board Summary Widget (Matching user request)
                      Builder(
                        builder: (context) {
                          final isDark = Theme.of(context).brightness == Brightness.dark;
                          final currentMonthYear = DateFormat('MMMM yyyy').format(DateTime.now());
                          final cardBg = isDark ? const Color(0xFF1E293B) : Colors.white;
                          final cardBorder = isDark ? const Color(0xFFF59E0B).withValues(alpha: 0.3) : const Color(0xFFCBD5E1);
                          final titleColor = isDark ? Colors.white : const Color(0xFF0F172A);
                          final dividerColor = isDark ? Colors.white10 : const Color(0xFFE2E8F0);
                          final currency = NumberFormat.currency(locale: 'en_IN', symbol: '₹', decimalDigits: 0);

                          return InkWell(
                            onTap: () => context.push(AppRoutes.leaderboard),
                            borderRadius: BorderRadius.circular(16),
                            child: Container(
                              padding: const EdgeInsets.all(14),
                              decoration: BoxDecoration(
                                color: cardBg,
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(color: cardBorder),
                                boxShadow: [
                                  BoxShadow(
                                    color: isDark
                                        ? const Color(0xFFF59E0B).withValues(alpha: 0.08)
                                        : Colors.black.withValues(alpha: 0.05),
                                    blurRadius: 10,
                                    offset: const Offset(0, 3),
                                  ),
                                ],
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                    children: [
                                      Row(
                                        children: [
                                          const Icon(Icons.emoji_events_rounded, color: Color(0xFFF59E0B), size: 18),
                                          const SizedBox(width: 8),
                                          Text(
                                            '$currentMonthYear Leadership Board',
                                            style: TextStyle(
                                              color: titleColor,
                                              fontWeight: FontWeight.bold,
                                              fontSize: 13,
                                            ),
                                          ),
                                        ],
                                      ),
                                      Row(
                                        children: const [
                                          Text(
                                            'View Standings',
                                            style: TextStyle(color: Color(0xFF0284C7), fontSize: 11, fontWeight: FontWeight.bold),
                                          ),
                                          Icon(Icons.chevron_right_rounded, color: Color(0xFF0284C7), size: 16),
                                        ],
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 10),
                                  Divider(color: dividerColor, height: 1),
                                  const SizedBox(height: 10),
                                  if (_isLoadingLeaderboard)
                                    const Padding(
                                      padding: EdgeInsets.symmetric(vertical: 8),
                                      child: Center(
                                        child: SizedBox(
                                          width: 20,
                                          height: 20,
                                          child: CircularProgressIndicator(strokeWidth: 2),
                                        ),
                                      ),
                                    )
                                  else if (_topTechnicians.isEmpty)
                                    Padding(
                                      padding: const EdgeInsets.symmetric(vertical: 8),
                                      child: Center(
                                        child: Text(
                                          'No standings yet this month',
                                          style: TextStyle(color: isDark ? Colors.white54 : const Color(0xFF64748B), fontSize: 12),
                                        ),
                                      ),
                                    )
                                  else
                                    Row(
                                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                                      children: [
                                        if (_topTechnicians.length > 1)
                                          _buildPodiumAvatarChip(
                                            _topTechnicians[1],
                                            '#2',
                                            const Color(0xFF94A3B8),
                                            isDark,
                                            currency,
                                          ),
                                        if (_topTechnicians.isNotEmpty)
                                          _buildPodiumAvatarChip(
                                            _topTechnicians[0],
                                            '#1',
                                            const Color(0xFFF59E0B),
                                            isDark,
                                            currency,
                                            isChampion: true,
                                          ),
                                        if (_topTechnicians.length > 2)
                                          _buildPodiumAvatarChip(
                                            _topTechnicians[2],
                                            '#3',
                                            const Color(0xFFD97706),
                                            isDark,
                                            currency,
                                          ),
                                      ],
                                    ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
                      const SizedBox(height: SkSpacing.md),
                    ],
                  ),
                ),
              );
            },
        ),
      ),
    ),
      bottomNavigationBar: TechnicianBottomNavigation(
        currentIndex: 0,
        onTap: _onBottomNavTapped,
      ),
    ),
  );
  }

  Widget _buildPodiumAvatarChip(
    Map<String, dynamic> tech,
    String rank,
    Color col,
    bool isDark,
    NumberFormat currency, {
    bool isChampion = false,
  }) {
    final avatar = tech['avatar'] as String? ?? '';
    final name = (tech['name'] as String? ?? '').toUpperCase();
    final earnings = (tech['earnings'] as num?)?.toDouble() ?? 0.0;
    final initials = name.isNotEmpty
        ? name.split(' ').map((s) => s.isNotEmpty ? s[0] : '').take(2).join()
        : 'TK';

    return Container(
      width: isChampion ? 104 : 96,
      padding: EdgeInsets.symmetric(horizontal: 6, vertical: isChampion ? 8 : 6),
      decoration: BoxDecoration(
        color: isChampion
            ? col.withValues(alpha: isDark ? 0.15 : 0.10)
            : (isDark ? Colors.white.withValues(alpha: 0.04) : const Color(0xFFF8FAFC)),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isChampion ? col : (isDark ? Colors.white12 : const Color(0xFFE2E8F0)),
          width: isChampion ? 1.5 : 1,
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Stack(
            clipBehavior: Clip.none,
            children: [
              CircleAvatar(
                radius: isChampion ? 20 : 17,
                backgroundColor: col.withValues(alpha: 0.25),
                backgroundImage: avatar.isNotEmpty ? NetworkImage(avatar) : null,
                child: avatar.isEmpty
                    ? Text(
                        initials,
                        style: TextStyle(
                          color: col,
                          fontWeight: FontWeight.bold,
                          fontSize: isChampion ? 13 : 11,
                        ),
                      )
                    : null,
              ),
              Positioned(
                bottom: -2,
                right: -4,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
                  decoration: BoxDecoration(
                    color: col,
                    shape: BoxShape.circle,
                  ),
                  child: Text(
                    rank.replaceAll('#', ''),
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 9,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 5),
          Text(
            name,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: isDark ? Colors.white : const Color(0xFF0F172A),
              fontSize: 10.5,
              fontWeight: FontWeight.bold,
            ),
          ),
          Text(
            currency.format(earnings),
            style: TextStyle(
              color: col,
              fontSize: 10,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }
}
