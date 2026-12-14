import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/routes/app_routes.dart';
import '../../../../core/theme/sk_colors.dart';
import '../../../../core/theme/sk_radius.dart';
import '../../../../core/theme/sk_spacing.dart';
import '../../../../core/widgets/sk_glass_card.dart';

class AttendanceProfileCard extends StatelessWidget {
  final bool isPunchedIn;
  final String punchInTime;
  final int daysPresent;
  final int totalWorkingDays;

  const AttendanceProfileCard({
    super.key,
    this.isPunchedIn = true,
    this.punchInTime = '09:15 AM',
    this.daysPresent = 22,
    this.totalWorkingDays = 24,
  });

  @override
  Widget build(BuildContext context) {
    final double attendanceRatio = (daysPresent / totalWorkingDays).clamp(0.0, 1.0);

    return SkGlassCard(
      padding: SkSpacing.paddingMd,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header Row
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      color: SkColors.primary.withValues(alpha: 0.15),
                      borderRadius: SkRadius.borderSm,
                    ),
                    child: const Icon(
                      Icons.how_to_reg_rounded,
                      color: SkColors.primary,
                      size: 20,
                    ),
                  ),
                  const SizedBox(width: SkSpacing.xs),
                  Text(
                    'Attendance Status',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                  ),
                ],
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: isPunchedIn
                      ? SkColors.success.withValues(alpha: 0.15)
                      : SkColors.warning.withValues(alpha: 0.15),
                  borderRadius: SkRadius.borderSm,
                  border: Border.all(
                    color: isPunchedIn
                        ? SkColors.success.withValues(alpha: 0.4)
                        : SkColors.warning.withValues(alpha: 0.4),
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 6,
                      height: 6,
                      decoration: BoxDecoration(
                        color: isPunchedIn ? SkColors.success : SkColors.warning,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 4),
                    Text(
                      isPunchedIn ? 'Present Today' : 'Not Punched In',
                      style: TextStyle(
                        color: isPunchedIn ? SkColors.success : SkColors.warning,
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: SkSpacing.md),

          // Attendance Details Container
          Container(
            padding: SkSpacing.paddingSm,
            decoration: BoxDecoration(
              color: SkColors.surfaceVariant.withValues(alpha: 0.5),
              borderRadius: SkRadius.borderMd,
              border: Border.all(color: SkColors.outlineVariant),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'TODAY CHECK-IN',
                        style: TextStyle(color: SkColors.secondary, fontSize: 10, fontWeight: FontWeight.w600),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        isPunchedIn ? punchInTime : '--:--',
                        style: const TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                ),
                Container(height: 30, width: 1, color: SkColors.outlineVariant),
                const SizedBox(width: SkSpacing.sm),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'MONTHLY RECORD',
                        style: TextStyle(color: SkColors.secondary, fontSize: 10, fontWeight: FontWeight.w600),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '$daysPresent / $totalWorkingDays Days',
                        style: const TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                ),
                Container(height: 30, width: 1, color: SkColors.outlineVariant),
                const SizedBox(width: SkSpacing.sm),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'ATTENDANCE',
                        style: TextStyle(color: SkColors.secondary, fontSize: 10, fontWeight: FontWeight.w600),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${(attendanceRatio * 100).toInt()}%',
                        style: const TextStyle(color: SkColors.tertiary, fontSize: 15, fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: SkSpacing.sm),

          // Progress Bar
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: attendanceRatio,
              backgroundColor: SkColors.surfaceVariant,
              valueColor: const AlwaysStoppedAnimation<Color>(SkColors.primary),
              minHeight: 6,
            ),
          ),
          const SizedBox(height: SkSpacing.sm),

          // View History Button
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: () {
                context.push(AppRoutes.reports);
              },
              icon: const Icon(Icons.calendar_month_rounded, size: 16, color: SkColors.primary),
              label: const Text(
                'View Detailed Attendance History',
                style: TextStyle(color: SkColors.primary, fontSize: 12, fontWeight: FontWeight.bold),
              ),
              style: OutlinedButton.styleFrom(
                side: BorderSide(color: SkColors.primary.withValues(alpha: 0.4)),
                padding: const EdgeInsets.symmetric(vertical: 10),
                shape: RoundedRectangleBorder(borderRadius: SkRadius.borderSm),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
