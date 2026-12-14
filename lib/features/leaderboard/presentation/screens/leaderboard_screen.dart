import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../../core/di/injection_container.dart';
import '../../../../core/network/api_client.dart';
import '../../../../core/routes/app_routes.dart';
import '../../../../shared/widgets/technician_bottom_navigation.dart';

class LeaderboardScreen extends StatefulWidget {
  const LeaderboardScreen({super.key});

  @override
  State<LeaderboardScreen> createState() => _LeaderboardScreenState();
}

class _LeaderboardScreenState extends State<LeaderboardScreen> {
  bool _isLoading = true;
  List<Map<String, dynamic>> _technicians = [];

  @override
  void initState() {
    super.initState();
    _loadLeaderboard();
  }

  Future<void> _loadLeaderboard() async {
    setState(() => _isLoading = true);

    try {
      final apiClient = sl<ApiClient>();

      // ⚡ Fetch live bulk technician earnings statement from backend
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

          // Find avatar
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

      // Sort strictly by CURRENT MONTH EARNINGS descending (with totalEarnings as tiebreaker)
      parsedTechs.sort((a, b) {
        final cmp = (b['earnings'] as double).compareTo(a['earnings'] as double);
        if (cmp != 0) return cmp;
        return (b['totalEarnings'] as double).compareTo(a['totalEarnings'] as double);
      });

      // Assign sequential ranks based on earnings
      for (int i = 0; i < parsedTechs.length; i++) {
        parsedTechs[i]['rank'] = i + 1;
      }

      if (mounted) {
        setState(() {
          _technicians = parsedTechs;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final currency = NumberFormat.currency(locale: 'en_IN', symbol: '₹', decimalDigits: 0);

    final currentMonthYear = DateFormat('MMMM yyyy').format(DateTime.now());
    final currentMonthShort = DateFormat('MMM yyyy').format(DateTime.now());

    final top1 = _technicians.isNotEmpty ? _technicians[0] : null;
    final top2 = _technicians.length > 1 ? _technicians[1] : null;
    final top3 = _technicians.length > 2 ? _technicians[2] : null;
    final standings = _technicians.length > 3 ? _technicians.sublist(3) : <Map<String, dynamic>>[];

    final bgColor = isDark ? const Color(0xFF0F172A) : const Color(0xFFF8FAFC);
    final appBarBg = isDark ? const Color(0xFF1E293B) : Colors.white;
    final textColor = isDark ? Colors.white : const Color(0xFF0F172A);
    final textMuted = isDark ? Colors.white60 : const Color(0xFF64748B);

    return Scaffold(
      backgroundColor: bgColor,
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
              'Leadership Board',
              style: TextStyle(color: textColor, fontSize: 18, fontWeight: FontWeight.bold),
            ),
            Text(
              'Live Earnings Rankings • $currentMonthYear',
              style: TextStyle(color: textMuted, fontSize: 11),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: Icon(Icons.refresh_rounded, color: isDark ? const Color(0xFF38BDF8) : const Color(0xFF0284C7)),
            onPressed: _loadLeaderboard,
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
              onRefresh: _loadLeaderboard,
              color: const Color(0xFF38BDF8),
              child: ListView(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 16),
                children: [
                  // Header Bar
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          const Icon(Icons.emoji_events_rounded, color: Color(0xFFF59E0B), size: 20),
                          const SizedBox(width: 8),
                          Text(
                            'TOP 3 PERFORMERS PODIUM',
                            style: TextStyle(
                              color: textColor,
                              fontSize: 13.5,
                              fontWeight: FontWeight.w900,
                              letterSpacing: 0.5,
                            ),
                          ),
                        ],
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF59E0B).withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: const Color(0xFFF59E0B).withValues(alpha: 0.4)),
                        ),
                        child: Text(
                          'Top Earners • $currentMonthShort',
                          style: const TextStyle(
                            color: Color(0xFFFBBF24),
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),

                  // TOP 3 PODIUM ARENA
                  if (top1 != null && top2 != null && top3 != null)
                    _buildPodiumArena(top1, top2, top3, currency, isDark),

                  const SizedBox(height: 24),

                  // Section Title: ALL STANDINGS
                  Row(
                    children: [
                      const Icon(Icons.groups_rounded, color: Color(0xFF38BDF8), size: 18),
                      const SizedBox(width: 8),
                      Text(
                        'TEAM STANDINGS',
                        style: TextStyle(
                          color: textColor,
                          fontSize: 13,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 0.5,
                        ),
                      ),
                      const Spacer(),
                      Text(
                        'This Month Earnings',
                        style: TextStyle(color: textMuted, fontSize: 11, fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),

                  // Standings List
                  ...standings.map((tech) => _buildStandingRow(tech, currency, isDark)),
                ],
              ),
            ),
    );
  }

  Widget _buildPodiumArena(
    Map<String, dynamic> top1,
    Map<String, dynamic> top2,
    Map<String, dynamic> top3,
    NumberFormat currency,
    bool isDark,
  ) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        // #2 Performer (Silver)
        Expanded(child: _buildPodiumColumn(top2, 2, currency, const Color(0xFF94A3B8), 190, isDark)),
        const SizedBox(width: 8),
        // #1 Champion (Gold)
        Expanded(child: _buildPodiumColumn(top1, 1, currency, const Color(0xFFF59E0B), 220, isDark)),
        const SizedBox(width: 8),
        // #3 Performer (Bronze)
        Expanded(child: _buildPodiumColumn(top3, 3, currency, const Color(0xFFF97316), 175, isDark)),
      ],
    );
  }

  Widget _buildPodiumColumn(
    Map<String, dynamic> tech,
    int rank,
    NumberFormat currency,
    Color medalColor,
    double height,
    bool isDark,
  ) {
    final isTop1 = rank == 1;
    final earn = (tech['earnings'] as num?)?.toDouble() ?? 0.0;
    final name = tech['name']?.toString() ?? 'Technician';
    final cardBg = isDark ? const Color(0xFF1E293B) : Colors.white;
    final nameColor = isDark ? Colors.white : const Color(0xFF0F172A);

    return Container(
      height: height,
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isTop1 ? medalColor : (isDark ? Colors.white10 : Colors.black12),
          width: isTop1 ? 2 : 1,
        ),
        boxShadow: [
          if (isTop1)
            BoxShadow(
              color: medalColor.withValues(alpha: 0.25),
              blurRadius: 16,
              offset: const Offset(0, 4),
            )
          else if (!isDark)
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.04),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
        ],
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // Crown / Medal Badge
          if (isTop1)
            const Text('👑', style: TextStyle(fontSize: 22))
          else
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              decoration: BoxDecoration(
                color: medalColor.withValues(alpha: 0.2),
                borderRadius: BorderRadius.circular(6),
              ),
              child: Text(
                '#$rank PERFORMER',
                style: TextStyle(color: medalColor, fontSize: 8, fontWeight: FontWeight.bold),
              ),
            ),

          if (isTop1)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              decoration: BoxDecoration(
                color: medalColor,
                borderRadius: BorderRadius.circular(6),
              ),
              child: const Text(
                '🥇 #1 CHAMPION',
                style: TextStyle(color: Colors.black, fontSize: 8, fontWeight: FontWeight.w900),
              ),
            ),

          // Avatar / Initials
          Stack(
            clipBehavior: Clip.none,
            children: [
              CircleAvatar(
                radius: isTop1 ? 28 : 24,
                backgroundColor: isDark ? const Color(0xFF334155) : const Color(0xFFE2E8F0),
                backgroundImage: (tech['avatar'] != null && tech['avatar'].toString().isNotEmpty)
                    ? NetworkImage(tech['avatar'])
                    : null,
                child: (tech['avatar'] == null || tech['avatar'].toString().isEmpty)
                    ? Text(
                        _getInitials(name),
                        style: TextStyle(
                          color: isDark ? Colors.white : const Color(0xFF0F172A),
                          fontWeight: FontWeight.bold,
                          fontSize: isTop1 ? 14 : 12,
                        ),
                      )
                    : null,
              ),
              Positioned(
                bottom: -2,
                right: -2,
                child: Container(
                  width: 18,
                  height: 18,
                  decoration: BoxDecoration(
                    color: medalColor,
                    shape: BoxShape.circle,
                    border: Border.all(color: cardBg, width: 2),
                  ),
                  child: Center(
                    child: Text(
                      '$rank',
                      style: const TextStyle(color: Colors.black, fontSize: 9, fontWeight: FontWeight.bold),
                    ),
                  ),
                ),
              ),
            ],
          ),

          // Name
          Text(
            name,
            style: TextStyle(
              color: nameColor,
              fontWeight: FontWeight.bold,
              fontSize: isTop1 ? 11.5 : 10.5,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
          ),

          // Amount Badge
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 4),
            decoration: BoxDecoration(
              color: isTop1 ? const Color(0xFFFEF3C7) : (isDark ? const Color(0xFF0F172A) : const Color(0xFFF1F5F9)),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Column(
              children: [
                Text(
                  currency.format(earn),
                  style: TextStyle(
                    color: isTop1 ? const Color(0xFFB45309) : (isDark ? const Color(0xFF38BDF8) : const Color(0xFF0284C7)),
                    fontWeight: FontWeight.w900,
                    fontSize: isTop1 ? 12 : 11,
                  ),
                ),
                Text(
                  'THIS MONTH',
                  style: TextStyle(
                    color: isTop1 ? const Color(0xFF92400E) : (isDark ? Colors.white38 : Colors.black38),
                    fontSize: 8,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStandingRow(Map<String, dynamic> tech, NumberFormat currency, bool isDark) {
    final rank = tech['rank'] ?? 4;
    final name = tech['name']?.toString() ?? 'Technician';
    final earn = (tech['earnings'] as num?)?.toDouble() ?? 0.0;
    final rowBg = isDark ? const Color(0xFF1E293B) : Colors.white;
    final nameColor = isDark ? Colors.white : const Color(0xFF0F172A);

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: rowBg,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: isDark ? Colors.white.withValues(alpha: 0.06) : Colors.black.withValues(alpha: 0.06)),
      ),
      child: Row(
        children: [
          Container(
            width: 26,
            height: 26,
            decoration: BoxDecoration(
              color: isDark ? const Color(0xFF334155) : const Color(0xFFE2E8F0),
              borderRadius: BorderRadius.circular(6),
            ),
            child: Center(
              child: Text(
                '#$rank',
                style: TextStyle(
                  color: isDark ? Colors.white70 : const Color(0xFF64748B),
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
          const SizedBox(width: 10),
          CircleAvatar(
            radius: 16,
            backgroundColor: isDark ? const Color(0xFF334155) : const Color(0xFFE2E8F0),
            backgroundImage: (tech['avatar'] != null && tech['avatar'].toString().isNotEmpty)
                ? NetworkImage(tech['avatar'])
                : null,
            child: (tech['avatar'] == null || tech['avatar'].toString().isEmpty)
                ? Text(
                    _getInitials(name),
                    style: TextStyle(
                      color: isDark ? Colors.white : const Color(0xFF0F172A),
                      fontWeight: FontWeight.bold,
                      fontSize: 10,
                    ),
                  )
                : null,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              name,
              style: TextStyle(color: nameColor, fontWeight: FontWeight.bold, fontSize: 13),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          Text(
            currency.format(earn),
            style: const TextStyle(
              color: Color(0xFF10B981),
              fontWeight: FontWeight.bold,
              fontSize: 13,
            ),
          ),
        ],
      ),
    );
  }

  String _getInitials(String name) {
    if (name.isEmpty) return 'T';
    final parts = name.trim().split(RegExp(r'[\s._]+')).where((p) => p.isNotEmpty).toList();
    if (parts.length >= 2) {
      return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
    }
    return parts[0].substring(0, parts[0].length >= 2 ? 2 : 1).toUpperCase();
  }
}
