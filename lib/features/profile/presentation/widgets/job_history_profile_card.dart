import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/routes/app_routes.dart';
import '../../../../core/theme/sk_colors.dart';
import '../../../../core/theme/sk_radius.dart';
import '../../../../core/theme/sk_spacing.dart';
import '../../../../core/widgets/sk_glass_card.dart';

class JobHistoryProfileCard extends StatelessWidget {
  final int completedJobsCount;

  const JobHistoryProfileCard({
    super.key,
    required this.completedJobsCount,
  });

  @override
  Widget build(BuildContext context) {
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
                      color: SkColors.tertiary.withValues(alpha: 0.15),
                      borderRadius: SkRadius.borderSm,
                    ),
                    child: const Icon(
                      Icons.history_rounded,
                      color: SkColors.tertiary,
                      size: 20,
                    ),
                  ),
                  const SizedBox(width: SkSpacing.xs),
                  Text(
                    'Job History',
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
                  color: SkColors.success.withValues(alpha: 0.15),
                  borderRadius: SkRadius.borderSm,
                  border: Border.all(color: SkColors.success.withValues(alpha: 0.3)),
                ),
                child: Text(
                  '$completedJobsCount Completed',
                  style: const TextStyle(
                    color: SkColors.success,
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: SkSpacing.md),

          // List of Recent Completed Jobs
          _buildJobHistoryItem(
            orderId: '#SK-ORD-67930',
            client: 'Rajesh Kumar - Residence',
            service: '4x Hikvision HD Camera Installation',
            date: 'Today, 02:30 PM',
          ),
          const SizedBox(height: SkSpacing.xs),
          _buildJobHistoryItem(
            orderId: '#SK-ORD-45129',
            client: 'Apex Supermarket',
            service: '8x IP Dome Camera Setup & DVR',
            date: '22 Oct 2026, 05:45 PM',
          ),
          const SizedBox(height: SkSpacing.xs),
          _buildJobHistoryItem(
            orderId: '#SK-ORD-38910',
            client: 'Sri Lakshmi Jewelers',
            service: 'CCTV Wiring Maintenance & Angle Adjustment',
            date: '20 Oct 2026, 01:15 PM',
          ),
          const SizedBox(height: SkSpacing.sm),

          // View All Button
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: () {
                context.push(AppRoutes.jobs);
              },
              icon: const Icon(Icons.business_center_outlined, size: 16, color: SkColors.primary),
              label: const Text(
                'View All Assigned & Completed Jobs',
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

  Widget _buildJobHistoryItem({
    required String orderId,
    required String client,
    required String service,
    required String date,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: SkColors.surfaceVariant.withValues(alpha: 0.4),
        borderRadius: SkRadius.borderSm,
        border: Border.all(color: SkColors.outlineVariant),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: SkColors.success.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(6),
            ),
            child: const Icon(Icons.task_alt_rounded, color: SkColors.success, size: 16),
          ),
          const SizedBox(width: SkSpacing.xs),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      orderId,
                      style: const TextStyle(color: SkColors.primary, fontSize: 12, fontWeight: FontWeight.bold),
                    ),
                    Text(
                      date,
                      style: const TextStyle(color: SkColors.secondary, fontSize: 10),
                    ),
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  client,
                  style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w600),
                ),
                Text(
                  service,
                  style: const TextStyle(color: SkColors.secondary, fontSize: 10),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
