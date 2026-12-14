import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/di/injection_container.dart';
import '../../../../core/network/api_client.dart';
import '../../../../core/routes/app_routes.dart';
import '../../../../core/services/secure_storage_service.dart';
import '../../../../shared/widgets/technician_bottom_navigation.dart';

class EarningsBreakdownScreen extends StatefulWidget {
  final double? initialMonthlyEarnings;
  final double? initialTodayEarnings;

  const EarningsBreakdownScreen({
    super.key,
    this.initialMonthlyEarnings,
    this.initialTodayEarnings,
  });

  @override
  State<EarningsBreakdownScreen> createState() => _EarningsBreakdownScreenState();
}

class _EarningsBreakdownScreenState extends State<EarningsBreakdownScreen> {
  bool _isLoading = true;
  List<Map<String, dynamic>> _jobEarnings = [];
  double _monthlyTotal = 0.0;
  double _todayTotal = 0.0;
  String _filter = 'THIS_MONTH'; // 'THIS_MONTH', 'TODAY', 'ALL'

  @override
  void initState() {
    super.initState();
    if (widget.initialMonthlyEarnings != null) {
      _monthlyTotal = widget.initialMonthlyEarnings!;
    }
    if (widget.initialTodayEarnings != null) {
      _todayTotal = widget.initialTodayEarnings!;
    }
    _loadEarningsData();
  }

  Future<void> _loadEarningsData() async {
    setState(() {
      _isLoading = true;
    });

    try {
      final apiClient = sl<ApiClient>();
      final secureStorage = sl<SecureStorageService>();
      final storedId = await secureStorage.read(key: AppConstants.userIdKey);
      final storedName = (await secureStorage.read(key: AppConstants.userNameKey) ?? '').trim();

      final res = await apiClient.get('/jobs/technician-earnings-statement', queryParameters: {
        if (storedId != null && storedId.isNotEmpty) 'id': storedId,
        if (storedName.isNotEmpty) 'name': storedName,
      });

      if (res.statusCode == 200 && res.data != null && res.data['success'] == true) {
        final d = res.data['data'] ?? {};
        final rawJobs = d['jobs'] as List<dynamic>? ?? [];
        final List<Map<String, dynamic>> parsedJobs = rawJobs.map((j) {
          final m = Map<String, dynamic>.from(j as Map);
          return {
            'id': m['id']?.toString() ?? '',
            'jobCode': m['jobCode']?.toString() ?? '',
            'customerName': m['customerName']?.toString() ?? 'Customer',
            'location': m['location']?.toString() ?? 'Site Location',
            'date': m['date']?.toString() ?? '',
            'time': '10:30 AM',
            'workDescription': m['roleDisplay']?.toString() ?? 'CCTV Service & Installation Completed',
            'amount': (m['amount'] as num?)?.toDouble() ?? 0.0,
            'role': m['role']?.toString() ?? 'Lead',
            'status': m['status']?.toString() ?? 'COMPLETED',
            'payoutStatus': m['payoutStatus']?.toString() ?? 'Approved',
            'isToday': m['isToday'] == true,
            'isThisMonth': m['isThisMonth'] == true,
            'photosCount': 2,
          };
        }).toList();

        if (mounted) {
          setState(() {
            _jobEarnings = parsedJobs;
            _monthlyTotal = (d['thisMonthEarnings'] as num?)?.toDouble() ?? 0.0;
            _todayTotal = (d['todayEarnings'] as num?)?.toDouble() ?? 0.0;
            _isLoading = false;
          });
        }
      } else {
        if (mounted) setState(() => _isLoading = false);
      }
    } catch (e) {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  List<Map<String, dynamic>> get _filteredList {
    if (_filter == 'TODAY') {
      return _jobEarnings.where((e) => e['isToday'] == true).toList();
    }
    if (_filter == 'THIS_MONTH') {
      return _jobEarnings.where((e) => e['isThisMonth'] == true).toList();
    }
    return _jobEarnings;
  }

  @override
  Widget build(BuildContext context) {
    final currency = NumberFormat.currency(locale: 'en_IN', symbol: '₹', decimalDigits: 0);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final backgroundColor = isDark ? const Color(0xFF0F172A) : const Color(0xFFF8FAFC);
    final appBarBg = isDark ? const Color(0xFF1E293B) : Colors.white;
    final textColor = isDark ? Colors.white : const Color(0xFF0F172A);
    final textMuted = isDark ? Colors.white60 : const Color(0xFF64748B);
    final currentMonthDisplay = DateFormat('MMMM yyyy').format(DateTime.now());

    return Scaffold(
      backgroundColor: backgroundColor,
      appBar: AppBar(
        backgroundColor: appBarBg,
        elevation: isDark ? 0 : 0.5,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios_new_rounded, color: textColor, size: 20),
          onPressed: () => Navigator.of(context).canPop() ? Navigator.of(context).pop() : context.go(AppRoutes.home),
        ),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Earnings & Payouts',
              style: TextStyle(color: textColor, fontSize: 18, fontWeight: FontWeight.bold),
            ),
            Text(
              '$currentMonthDisplay • Real-Time Breakdown',
              style: TextStyle(color: textMuted, fontSize: 11),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: Icon(Icons.refresh_rounded, color: isDark ? const Color(0xFF38BDF8) : const Color(0xFF0284C7)),
            onPressed: _loadEarningsData,
          ),
        ],
      ),
      bottomNavigationBar: TechnicianBottomNavigation(
        currentIndex: 4,
        onTap: (index) {
          switch (index) {
            case 0:
              context.go(AppRoutes.home);
              break;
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
        },
      ),
      body: _isLoading
          ? Center(child: CircularProgressIndicator(color: isDark ? const Color(0xFF38BDF8) : const Color(0xFF0284C7)))
          : RefreshIndicator(
              onRefresh: _loadEarningsData,
              color: isDark ? const Color(0xFF38BDF8) : const Color(0xFF0284C7),
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  // 1. Hero KPI Cards (This Month & Today)
                  _buildEarningsSummaryCards(currency),
                  const SizedBox(height: 20),

                  // 2. Section Header & Filter Tabs
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Completed Job Earnings',
                        style: TextStyle(
                          color: textColor,
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        '${_filteredList.length} Jobs Done',
                        style: TextStyle(color: textMuted, fontSize: 12),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),

                  // Filter Chips
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        _buildFilterChip('THIS_MONTH', 'This Month (${_jobEarnings.where((e) => e['isThisMonth'] == true).length})', isDark),
                        const SizedBox(width: 8),
                        _buildFilterChip('TODAY', "Today's Work (${_jobEarnings.where((e) => e['isToday'] == true).length})", isDark),
                        const SizedBox(width: 8),
                        _buildFilterChip('ALL', 'All Payouts (${_jobEarnings.length})', isDark),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),

                  // 4. Job Breakdown List
                  if (_filteredList.isEmpty)
                    Container(
                      padding: const EdgeInsets.symmetric(vertical: 40),
                      alignment: Alignment.center,
                      child: Column(
                        children: [
                          Icon(Icons.hourglass_empty_rounded, size: 48, color: isDark ? Colors.white24 : const Color(0xFF94A3B8)),
                          const SizedBox(height: 10),
                          Text(
                            'No Approved Earnings Yet',
                            style: TextStyle(color: textColor, fontSize: 15, fontWeight: FontWeight.bold),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            'Completed jobs will appear here once approved by Admin',
                            style: TextStyle(color: textMuted, fontSize: 12),
                            textAlign: TextAlign.center,
                          ),
                        ],
                      ),
                    )
                  else
                    ..._filteredList.map((job) => _buildJobEarningsCard(job, currency, isDark)),

                  const SizedBox(height: 24),
                ],
              ),
            ),
    );
  }

  Widget _buildEarningsSummaryCards(NumberFormat currency) {
    return Row(
      children: [
        // This Month Card (Indigo gradient matching Image 1)
        Expanded(
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF4F46E5), Color(0xFF4338CA)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(20),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFF4F46E5).withValues(alpha: 0.35),
                  blurRadius: 14,
                  offset: const Offset(0, 5),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'THIS MONTH',
                      style: TextStyle(color: Colors.white70, fontSize: 11, fontWeight: FontWeight.w900, letterSpacing: 0.8),
                    ),
                    Container(
                      padding: const EdgeInsets.all(6),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.2),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Icon(Icons.trending_up_rounded, color: Colors.white, size: 16),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Text(
                  currency.format(_monthlyTotal.toInt()),
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 24,
                    fontWeight: FontWeight.w900,
                    letterSpacing: -0.5,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Earned this month (${DateFormat('MMM').format(DateTime.now())})',
                  style: const TextStyle(color: Colors.white70, fontSize: 11),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(width: 12),

        // Today's Earnings Card (Pink gradient matching Image 1)
        Expanded(
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFFEC4899), Color(0xFFDB2777)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(20),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFFEC4899).withValues(alpha: 0.35),
                  blurRadius: 14,
                  offset: const Offset(0, 5),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'TODAY',
                      style: TextStyle(color: Colors.white70, fontSize: 11, fontWeight: FontWeight.w900, letterSpacing: 0.8),
                    ),
                    Container(
                      padding: const EdgeInsets.all(6),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.2),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Icon(Icons.bolt_rounded, color: Colors.white, size: 16),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Text(
                  currency.format(_todayTotal.toInt()),
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 24,
                    fontWeight: FontWeight.w900,
                    letterSpacing: -0.5,
                  ),
                ),
                const SizedBox(height: 4),
                const Text(
                  'Earned today',
                  style: TextStyle(color: Colors.white70, fontSize: 11),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }



  Widget _buildFilterChip(String key, String label, bool isDark) {
    final isSelected = _filter == key;
    return InkWell(
      onTap: () => setState(() => _filter = key),
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
        decoration: BoxDecoration(
          color: isSelected
              ? (isDark ? const Color(0xFF38BDF8) : const Color(0xFF0284C7))
              : (isDark ? const Color(0xFF1E293B) : Colors.white),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected
                ? (isDark ? const Color(0xFF38BDF8) : const Color(0xFF0284C7))
                : (isDark ? Colors.white12 : const Color(0xFFE2E8F0)),
          ),
          boxShadow: isDark || isSelected
              ? []
              : [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.03),
                    blurRadius: 3,
                    offset: const Offset(0, 1),
                  ),
                ],
        ),
        child: Text(
          label,
          style: TextStyle(
            color: isSelected
                ? (isDark ? const Color(0xFF0F172A) : Colors.white)
                : (isDark ? Colors.white70 : const Color(0xFF475569)),
            fontSize: 12,
            fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
          ),
        ),
      ),
    );
  }

  Widget _buildJobEarningsCard(Map<String, dynamic> job, NumberFormat currency, bool isDark) {
    final amount = (job['amount'] as num?)?.toDouble() ?? 500.0;
    final textColor = isDark ? Colors.white : const Color(0xFF0F172A);
    final textMuted = isDark ? Colors.white60 : const Color(0xFF64748B);
    final cardBg = isDark ? const Color(0xFF1E293B) : Colors.white;
    final cardBorder = isDark ? Colors.white10 : const Color(0xFFE2E8F0);

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: cardBorder),
        boxShadow: isDark
            ? []
            : [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.04),
                  blurRadius: 6,
                  offset: const Offset(0, 2),
                ),
              ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: const Color(0xFF0284C7).withValues(alpha: isDark ? 0.2 : 0.1),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  job['jobCode'] ?? '#ORD',
                  style: TextStyle(
                    color: isDark ? const Color(0xFF38BDF8) : const Color(0xFF0284C7),
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: const Color(0xFF10B981).withValues(alpha: isDark ? 0.15 : 0.1),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  '+ ${currency.format(amount.toInt())}',
                  style: TextStyle(
                    color: isDark ? const Color(0xFF34D399) : const Color(0xFF059669),
                    fontSize: 13,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            job['customerName'] ?? 'Customer Site',
            style: TextStyle(
              color: textColor,
              fontSize: 15,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 4),
          Row(
            children: [
              Icon(Icons.location_on_outlined, color: textMuted, size: 14),
              const SizedBox(width: 4),
              Expanded(
                child: Text(
                  (job['location'] != null &&
                          job['location'].toString().isNotEmpty &&
                          job['location'].toString().toLowerCase() != 'local')
                      ? job['location'].toString()
                      : 'Krishnagiri / Hosur Site',
                  style: TextStyle(color: textMuted, fontSize: 12),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            job['workDescription'] ?? '',
            style: TextStyle(color: isDark ? Colors.white70 : const Color(0xFF475569), fontSize: 12),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 10),
          Divider(color: isDark ? Colors.white10 : const Color(0xFFF1F5F9), height: 1),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '${job['date']} • ${job['time']}',
                style: TextStyle(color: isDark ? Colors.white38 : const Color(0xFF94A3B8), fontSize: 11),
              ),
              Row(
                children: [
                  Icon(Icons.check_circle_rounded, color: isDark ? const Color(0xFF34D399) : const Color(0xFF059669), size: 14),
                  const SizedBox(width: 4),
                  Text(
                    job['payoutStatus'] ?? 'Approved',
                    style: TextStyle(
                      color: isDark ? const Color(0xFF34D399) : const Color(0xFF059669),
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }
}
