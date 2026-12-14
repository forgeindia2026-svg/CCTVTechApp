import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/routes/app_routes.dart';
import '../../../../core/theme/sk_colors.dart';
import '../../../../core/theme/sk_radius.dart';
import '../../../../core/theme/sk_spacing.dart';
import '../../../../core/widgets/sk_glass_background.dart';
import '../../../../core/widgets/sk_glass_card.dart';
import '../../../../core/widgets/sk_section_header.dart';
import '../../../../shared/widgets/sk_sidebar_drawer.dart';
import '../../../../shared/widgets/technician_bottom_navigation.dart';

class PerformanceAnalyticsScreen extends StatelessWidget {
  const PerformanceAnalyticsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (didPop) return;
        if (context.canPop()) {
          context.pop();
        } else {
          context.go(AppRoutes.home);
        }
      },
      child: Scaffold(
        drawer: const SkSidebarDrawer(),
        appBar: AppBar(
          title: const Text('Performance & Analytics'),
          leading: Builder(
            builder: (context) {
              if (Navigator.of(context).canPop()) {
                return IconButton(
                  icon: const Icon(Icons.arrow_back_rounded),
                  onPressed: () => Navigator.of(context).pop(),
                );
              }
              return IconButton(
                icon: const Icon(Icons.menu_rounded),
                onPressed: () => Scaffold.of(context).openDrawer(),
              );
            },
          ),
          actions: [
            IconButton(
              icon: const Icon(Icons.notifications_none_rounded),
              onPressed: () => context.push(AppRoutes.notifications),
            ),
          ],
        ),
        body: SkGlassBackground(
          child: SafeArea(
            child: SingleChildScrollView(
              padding: SkSpacing.paddingMd,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // 1. Header Banner Card
                  _buildHeaderBanner(context),
                  const SizedBox(height: SkSpacing.md),

                  // 2. Key Metrics Grid
                  const SkSectionHeader(title: 'Key Performance Indicators'),
                  const SizedBox(height: SkSpacing.xs),
                  _buildKpiGrid(context),
                  const SizedBox(height: SkSpacing.lg),

                  // 3. Weekly Completion Activity Chart
                  const SkSectionHeader(title: 'Weekly Work Activity'),
                  const SizedBox(height: SkSpacing.xs),
                  _buildWeeklyActivityChart(context),
                  const SizedBox(height: SkSpacing.lg),

                  // 4. Quality & Compliance Ratings
                  const SkSectionHeader(title: 'Service Quality Metrics'),
                  const SizedBox(height: SkSpacing.xs),
                  _buildQualityMetrics(context),
                  const SizedBox(height: SkSpacing.lg),

                  // 5. Badges & Recognitions
                  const SkSectionHeader(title: 'Badges & Achievements'),
                  const SizedBox(height: SkSpacing.xs),
                  _buildAchievementsList(context),
                  const SizedBox(height: SkSpacing.md),
                ],
              ),
            ),
          ),
        ),
        bottomNavigationBar: TechnicianBottomNavigation(
          currentIndex: 3,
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
                break; // Already on Reports
              case 4:
                context.go(AppRoutes.profile);
                break;
            }
          },
        ),
      ),
    );
  }

  Widget _buildHeaderBanner(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF0F172A), Color(0xFF1E293B)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: SkRadius.borderLg,
        border: Border.all(color: SkColors.primary.withValues(alpha: 0.3)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.2),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 58,
            height: 58,
            decoration: BoxDecoration(
              color: SkColors.primary.withValues(alpha: 0.2),
              shape: BoxShape.circle,
              border: Border.all(color: SkColors.primary, width: 2),
            ),
            child: const Icon(
              Icons.analytics_rounded,
              color: SkColors.primary,
              size: 30,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      'Technician',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                    ),
                    const SizedBox(width: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                      decoration: BoxDecoration(
                        color: SkColors.success.withValues(alpha: 0.2),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: const Text(
                        'TOP 5%',
                        style: TextStyle(
                          color: SkColors.success,
                          fontSize: 9,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 3),
                Text(
                  'CCTV & Network Specialist • ID: SK-TECH',
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.7),
                    fontSize: 11,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildKpiGrid(BuildContext context) {
    return GridView.count(
      crossAxisCount: 2,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisSpacing: SkSpacing.sm,
      mainAxisSpacing: SkSpacing.sm,
      childAspectRatio: 1.6,
      children: const [
        _KpiCard(
          label: 'Jobs Completed',
          value: '48',
          subtext: '↑ 12% vs last month',
          icon: Icons.task_alt_rounded,
          accentColor: SkColors.success,
        ),
        _KpiCard(
          label: 'Customer Rating',
          value: '4.9 ★',
          subtext: 'Based on 42 reviews',
          icon: Icons.star_rounded,
          accentColor: Color(0xFFF59E0B),
        ),
        _KpiCard(
          label: 'On-Time Arrival',
          value: '98.2%',
          subtext: '47/48 Dispatches',
          icon: Icons.timer_outlined,
          accentColor: SkColors.primary,
        ),
        _KpiCard(
          label: 'First-Time Fix Rate',
          value: '96.5%',
          subtext: 'Zero re-work returns',
          icon: Icons.build_circle_outlined,
          accentColor: Color(0xFF06B6D4),
        ),
      ],
    );
  }

  Widget _buildWeeklyActivityChart(BuildContext context) {
    final days = [
      {'day': 'Mon', 'count': 8, 'pct': 0.8},
      {'day': 'Tue', 'count': 10, 'pct': 1.0},
      {'day': 'Wed', 'count': 7, 'pct': 0.7},
      {'day': 'Thu', 'count': 9, 'pct': 0.9},
      {'day': 'Fri', 'count': 8, 'pct': 0.8},
      {'day': 'Sat', 'count': 4, 'pct': 0.4},
      {'day': 'Sun', 'count': 2, 'pct': 0.2},
    ];

    return SkGlassCard(
      padding: SkSpacing.paddingMd,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'This Week\'s Dispatches (48 Jobs)',
                style: Theme.of(context).textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
              ),
              const Icon(Icons.bar_chart_rounded, color: SkColors.primary, size: 20),
            ],
          ),
          const SizedBox(height: SkSpacing.md),
          SizedBox(
            height: 120,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: days.map((item) {
                final pct = item['pct'] as double;
                final count = item['count'] as int;
                final day = item['day'] as String;

                return Column(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    Text(
                      '$count',
                      style: const TextStyle(
                        color: Colors.white70,
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Container(
                      width: 22,
                      height: 80 * pct,
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            SkColors.primary,
                            SkColors.primary.withValues(alpha: 0.5),
                          ],
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                        ),
                        borderRadius: BorderRadius.circular(6),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      day,
                      style: const TextStyle(
                        color: Colors.white54,
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildQualityMetrics(BuildContext context) {
    return SkGlassCard(
      padding: SkSpacing.paddingMd,
      child: Column(
        children: const [
          _QualityRow(
            label: 'Customer Satisfaction Score',
            pctValue: 0.98,
            percentageText: '98%',
            color: SkColors.success,
          ),
          SizedBox(height: SkSpacing.sm),
          _QualityRow(
            label: 'Installation & Wiring Compliance',
            pctValue: 0.96,
            percentageText: '96%',
            color: SkColors.primary,
          ),
          SizedBox(height: SkSpacing.sm),
          _QualityRow(
            label: 'Safety Standard Audit',
            pctValue: 1.0,
            percentageText: '100%',
            color: Color(0xFF10B981),
          ),
          SizedBox(height: SkSpacing.sm),
          _QualityRow(
            label: 'Turnaround Time Efficiency',
            pctValue: 0.94,
            percentageText: '94%',
            color: Color(0xFF06B6D4),
          ),
        ],
      ),
    );
  }

  Widget _buildAchievementsList(BuildContext context) {
    return Column(
      children: const [
        _BadgeTile(
          title: 'Top Technician of the Month',
          subtitle: 'Awarded for zero customer complaints & 4.9 rating.',
          icon: Icons.emoji_events_rounded,
          badgeColor: Color(0xFFF59E0B),
        ),
        SizedBox(height: SkSpacing.xs),
        _BadgeTile(
          title: 'CCTV Master Specialist',
          subtitle: 'Completed 50+ IP Camera & NVR Network Setups.',
          icon: Icons.verified_rounded,
          badgeColor: SkColors.primary,
        ),
        SizedBox(height: SkSpacing.xs),
        _BadgeTile(
          title: '100+ Jobs Milestone',
          subtitle: 'Successfully resolved over 100 field dispatches.',
          icon: Icons.workspace_premium_rounded,
          badgeColor: SkColors.success,
        ),
      ],
    );
  }
}

class _KpiCard extends StatelessWidget {
  final String label;
  final String value;
  final String subtext;
  final IconData icon;
  final Color accentColor;

  const _KpiCard({
    required this.label,
    required this.value,
    required this.subtext,
    required this.icon,
    required this.accentColor,
  });

  @override
  Widget build(BuildContext context) {
    return SkGlassCard(
      padding: SkSpacing.paddingSm,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Icon(icon, size: 20, color: accentColor),
              Text(
                value,
                style: TextStyle(
                  color: accentColor,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                subtext,
                style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.6),
                  fontSize: 10,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _QualityRow extends StatelessWidget {
  final String label;
  final double pctValue;
  final String percentageText;
  final Color color;

  const _QualityRow({
    required this.label,
    required this.pctValue,
    required this.percentageText,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              label,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
            Text(
              percentageText,
              style: TextStyle(
                color: color,
                fontSize: 12,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        ClipRRect(
          borderRadius: BorderRadius.circular(4),
          child: LinearProgressIndicator(
            value: pctValue,
            minHeight: 6,
            backgroundColor: Colors.white.withValues(alpha: 0.1),
            valueColor: AlwaysStoppedAnimation<Color>(color),
          ),
        ),
      ],
    );
  }
}

class _BadgeTile extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final Color badgeColor;

  const _BadgeTile({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.badgeColor,
  });

  @override
  Widget build(BuildContext context) {
    return SkGlassCard(
      padding: SkSpacing.paddingSm,
      child: Row(
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: badgeColor.withValues(alpha: 0.2),
              shape: BoxShape.circle,
              border: Border.all(color: badgeColor.withValues(alpha: 0.5)),
            ),
            child: Icon(icon, color: badgeColor, size: 22),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.6),
                    fontSize: 11,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
