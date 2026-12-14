import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../../core/routes/app_routes.dart';
import '../../../../core/theme/sk_colors.dart';
import '../../../../shared/widgets/technician_bottom_navigation.dart';
import '../../../chat/data/services/call_signaling_service.dart';
import '../../domain/entities/job_item.dart';
import '../bloc/jobs_bloc.dart';
import '../widgets/job_card.dart';
import '../widgets/jobs_kpi_grid.dart';

class JobsScreen extends StatefulWidget {
  const JobsScreen({super.key});

  @override
  State<JobsScreen> createState() => _JobsScreenState();
}

class _JobsScreenState extends State<JobsScreen> {
  final List<String> _categories = [
    'All Jobs',
    'Orders',
    'Client Visits',
    'Tasks',
    'Service Requests',
  ];

  String _dateFilter = 'ALL'; // 'ALL', 'THIS_MONTH', 'TODAY', 'LAST_MONTH', 'CUSTOM'
  DateTimeRange? _customRange;
  StreamSubscription? _subOrderApproved;
  StreamSubscription? _subJobAssigned;

  @override
  void initState() {
    super.initState();
    context.read<JobsBloc>().add(LoadJobsEvent());
    _subOrderApproved = CallSignalingService().orderApprovedStream.listen((_) {
      debugPrint('⚡ Realtime job approved event received, reloading jobs immediately!');
      if (mounted) {
        context.read<JobsBloc>().add(LoadJobsEvent());
      }
    });
    _subJobAssigned = CallSignalingService().jobAssignedStream.listen((_) {
      debugPrint('⚡ Realtime job assigned event received, reloading jobs immediately!');
      if (mounted) {
        context.read<JobsBloc>().add(LoadJobsEvent());
      }
    });
  }

  @override
  void dispose() {
    _subOrderApproved?.cancel();
    _subJobAssigned?.cancel();
    super.dispose();
  }

  bool _matchesDateFilter(JobItem job) {
    if (_dateFilter == 'ALL') return true;

    final now = DateTime.now();
    final todayStr = DateFormat('yyyy-MM-dd').format(now);
    final thisMonthStr = DateFormat('yyyy-MM').format(now); // e.g. '2026-10'
    final lastMonth = DateTime(now.year, now.month - 1, 1);
    final lastMonthStr = DateFormat('yyyy-MM').format(lastMonth); // e.g. '2026-09'

    final raw = job.scheduledDate.trim();
    if (raw.isEmpty) return true;

    if (_dateFilter == 'TODAY') {
      return raw.startsWith(todayStr);
    }
    if (_dateFilter == 'THIS_MONTH') {
      return raw.startsWith(thisMonthStr) || raw.toLowerCase().contains('oct');
    }
    if (_dateFilter == 'LAST_MONTH') {
      return raw.startsWith(lastMonthStr) || raw.toLowerCase().contains('sep');
    }
    if (_dateFilter == 'CUSTOM' && _customRange != null) {
      try {
        DateTime? dt;
        if (raw.contains('-')) {
          dt = DateTime.tryParse(raw.split('T')[0]);
        }
        if (dt != null) {
          final start = DateTime(_customRange!.start.year, _customRange!.start.month, _customRange!.start.day);
          final end = DateTime(_customRange!.end.year, _customRange!.end.month, _customRange!.end.day, 23, 59, 59);
          return (dt.isAfter(start) || dt.isAtSameMomentAs(start)) &&
              (dt.isBefore(end) || dt.isAtSameMomentAs(end));
        }
      } catch (_) {}
    }
    return true;
  }

  Widget _buildDateFilterBar() {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    String customLabel = 'Custom Range';
    if (_customRange != null) {
      customLabel = '${DateFormat('dd MMM').format(_customRange!.start)} - ${DateFormat('dd MMM').format(_customRange!.end)}';
    }

    return Container(
      color: isDark ? const Color(0xFF131B2E) : Colors.white,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: [
            _buildDateChip('ALL', 'All Time', Icons.all_inclusive_rounded),
            const SizedBox(width: 8),
            _buildDateChip('THIS_MONTH', 'This Month', Icons.calendar_month_rounded),
            const SizedBox(width: 8),
            _buildDateChip('TODAY', 'Today', Icons.bolt_rounded),
            const SizedBox(width: 8),
            _buildDateChip('LAST_MONTH', 'Last Month', Icons.history_rounded),
            const SizedBox(width: 8),
            _buildCustomDateChip(customLabel),
          ],
        ),
      ),
    );
  }

  Widget _buildDateChip(String key, String label, IconData icon) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isSelected = _dateFilter == key;
    return InkWell(
      onTap: () => setState(() => _dateFilter = key),
      borderRadius: BorderRadius.circular(18),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFF0284C7) : (isDark ? const Color(0xFF1E293B) : const Color(0xFFF1F5F9)),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: isSelected ? const Color(0xFF38BDF8) : (isDark ? Colors.white12 : const Color(0xFFE2E8F0)),
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: 14,
              color: isSelected ? Colors.white : (isDark ? Colors.white60 : const Color(0xFF64748B)),
            ),
            const SizedBox(width: 5),
            Text(
              label,
              style: TextStyle(
                color: isSelected ? Colors.white : (isDark ? Colors.white70 : const Color(0xFF475569)),
                fontSize: 12,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCustomDateChip(String label) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isSelected = _dateFilter == 'CUSTOM';
    return InkWell(
      onTap: () async {
        final now = DateTime.now();
        final picked = await showDateRangePicker(
          context: context,
          firstDate: DateTime(2024),
          lastDate: DateTime(2030),
          initialDateRange: _customRange ??
              DateTimeRange(
                start: DateTime(now.year, now.month, 1),
                end: now,
              ),
          builder: (context, child) {
            return Theme(
              data: ThemeData.dark().copyWith(
                colorScheme: const ColorScheme.dark(
                  primary: Color(0xFF38BDF8),
                  onPrimary: Colors.black,
                  surface: Color(0xFF1E293B),
                  onSurface: Colors.white,
                ),
                dialogTheme: const DialogThemeData(backgroundColor: Color(0xFF0F172A)),
              ),
              child: child!,
            );
          },
        );
        if (picked != null) {
          setState(() {
            _customRange = picked;
            _dateFilter = 'CUSTOM';
          });
        }
      },
      borderRadius: BorderRadius.circular(18),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFF0284C7) : (isDark ? const Color(0xFF1E293B) : const Color(0xFFF1F5F9)),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: isSelected ? const Color(0xFF38BDF8) : (isDark ? Colors.white12 : const Color(0xFFE2E8F0)),
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.date_range_rounded,
              size: 14,
              color: isSelected ? Colors.white : (isDark ? Colors.white60 : const Color(0xFF64748B)),
            ),
            const SizedBox(width: 5),
            Text(
              label,
              style: TextStyle(
                color: isSelected ? Colors.white : (isDark ? Colors.white70 : const Color(0xFF475569)),
                fontSize: 12,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: isDark ? SkColors.background : const Color(0xFFF1F5F9),
      appBar: AppBar(
        backgroundColor: isDark ? const Color(0xFF1E2638) : Colors.white,
        elevation: 0,
        title: Text(
          'My Assigned Jobs',
          style: TextStyle(
            color: isDark ? Colors.white : const Color(0xFF0F172A),
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        actions: [
          IconButton(
            icon: Icon(Icons.refresh, color: isDark ? Colors.white : const Color(0xFF0F172A)),
            onPressed: () {
              context.read<JobsBloc>().add(LoadJobsEvent());
            },
          ),
        ],
      ),
      bottomNavigationBar: TechnicianBottomNavigation(
        currentIndex: 1, // Jobs Tab
        onTap: (index) {
          if (index == 0) {
            context.go(AppRoutes.home);
          } else if (index == 1) {
            // Already on Jobs
          } else if (index == 2) {
            context.go(AppRoutes.chat);
          } else if (index == 3) {
            context.go(AppRoutes.reports);
          } else if (index == 4) {
            context.go(AppRoutes.profile);
          }
        },
      ),
      body: BlocBuilder<JobsBloc, JobsState>(
        builder: (context, state) {
          final List<JobItem> all = (state is JobsLoadedState) ? state.allJobs : [];
          final List<JobItem> filtered = (state is JobsLoadedState) ? state.filteredJobs : [];
          final int selectedIdx = (state is JobsLoadedState) ? state.selectedCategoryIndex : 0;
          final String activeKpi = (state is JobsLoadedState) ? state.activeKpiFilter : 'ALL';
          final bool isLoading = state is JobsLoadingState || state is JobsInitialState;

          // Apply date/period filtering
          final dateFilteredAll = all.where(_matchesDateFilter).toList();
          final displayList = filtered.where(_matchesDateFilter).toList();

          // Calculate KPI counts from date-filtered jobs
          final totalAssigned = dateFilteredAll.length;
          final pendingToStart = dateFilteredAll.where((j) => (j.status == JobItemStatus.pending || j.status == JobItemStatus.assigned) && j.acceptanceStatus != 'DECLINED').length;
          final accepted = dateFilteredAll.where((j) => j.acceptanceStatus == 'ACCEPTED' || j.status == JobItemStatus.inProgress || j.status == JobItemStatus.completed).length;
          final declined = dateFilteredAll.where((j) => j.acceptanceStatus == 'DECLINED' || j.status == JobItemStatus.cancelled).length;
          final inProgress = dateFilteredAll.where((j) => j.status == JobItemStatus.inProgress).length;
          final completed = dateFilteredAll.where((j) => j.status == JobItemStatus.completed || j.adminApproved).length;
          final adminApproved = dateFilteredAll.where((j) => j.adminApproved).length;

          return Column(
            children: [
              // 0. Date & Custom Period Filter Bar (Above KPI Grid)
              _buildDateFilterBar(),

              // 1. KPI Cards Grid - ALWAYS VISIBLE INSTANTLY
              JobsKpiGrid(
                totalAssigned: totalAssigned,
                pendingToStart: pendingToStart,
                accepted: accepted,
                declined: declined,
                inProgress: inProgress,
                completed: completed,
                adminApproved: adminApproved,
                activeKpi: activeKpi,
                onKpiSelected: (kpi) {
                  context.read<JobsBloc>().add(FilterJobsKpiEvent(kpi));
                },
              ),

              // 2. Category Filter Tabs - ALWAYS VISIBLE INSTANTLY
              Container(
                color: isDark ? const Color(0xFF1E2638) : Colors.white,
                height: 52,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  itemCount: _categories.length,
                  separatorBuilder: (_, __) => const SizedBox(width: 8),
                  itemBuilder: (context, index) {
                    final isSelected = selectedIdx == index;
                    return ChoiceChip(
                      label: Text(
                        _categories[index],
                        style: TextStyle(
                          color: isSelected ? Colors.white : (isDark ? Colors.white70 : const Color(0xFF475569)),
                          fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                          fontSize: 13,
                        ),
                      ),
                      selected: isSelected,
                      selectedColor: SkColors.primary,
                      backgroundColor: isDark ? const Color(0xFF1E2430) : const Color(0xFFF1F5F9),
                      side: BorderSide(
                        color: isSelected ? SkColors.primary : (isDark ? Colors.white12 : const Color(0xFFE2E8F0)),
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(20),
                      ),
                      onSelected: (val) {
                        if (val) {
                          context.read<JobsBloc>().add(FilterJobsCategoryEvent(index));
                        }
                      },
                    );
                  },
                ),
              ),

              // 3. Jobs List or Loading inside List only
              Expanded(
                child: isLoading
                    ? const Center(
                        child: Padding(
                          padding: EdgeInsets.all(32),
                          child: CircularProgressIndicator(color: SkColors.primary),
                        ),
                      )
                    : displayList.isEmpty
                        ? Center(
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.work_outline_rounded,
                                  size: 54,
                                  color: Colors.white.withValues(alpha: 0.2),
                                ),
                                const SizedBox(height: 12),
                                Text(
                                  'No ${selectedIdx == 0 ? "jobs" : _categories[selectedIdx]} found for this period',
                                  style: const TextStyle(
                                    color: Colors.white54,
                                    fontSize: 15,
                                  ),
                                ),
                              ],
                            ),
                          )
                        : RefreshIndicator(
                            color: SkColors.primary,
                            onRefresh: () async {
                              context.read<JobsBloc>().add(LoadJobsEvent());
                            },
                            child: ListView.builder(
                              padding: const EdgeInsets.all(16),
                              itemCount: displayList.length,
                              itemBuilder: (context, index) {
                                final job = displayList[index];
                                return JobCard(
                                  job: job,
                                  onAccept: () {
                                    context.read<JobsBloc>().add(AcceptJobEvent(job.id));
                                  },
                                  onDecline: () {
                                    context.read<JobsBloc>().add(DeclineJobEvent(job.id));
                                  },
                                  onStartWork: () {
                                    context.read<JobsBloc>().add(StartJobEvent(job.id));
                                    final encoded = Uri.encodeComponent(job.code);
                                    context.push('${AppRoutes.workProgress}?orderId=$encoded', extra: job.code);
                                  },
                                  onTap: () {
                                    final encoded = Uri.encodeComponent(job.code);
                                    context.push('${AppRoutes.workProgress}?orderId=$encoded', extra: job.code);
                                  },
                                );
                              },
                            ),
                          ),
              ),
            ],
          );
        },
      ),
    );
  }
}

