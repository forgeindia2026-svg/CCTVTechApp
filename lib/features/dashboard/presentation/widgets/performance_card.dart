import 'package:flutter/material.dart';
import '../../../../core/theme/sk_colors.dart';
import '../../../../core/theme/sk_spacing.dart';
import '../../../../core/widgets/sk_glass_card.dart';
import '../../domain/entities/dashboard_data.dart';

class PerformanceCard extends StatelessWidget {
  final PerformanceSummaryData performance;

  const PerformanceCard({super.key, required this.performance});

  @override
  Widget build(BuildContext context) {
    return SkGlassCard(
      padding: SkSpacing.paddingMd,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _buildItem(
            context,
            label: 'Completion Rate',
            value: '${performance.completionRate}%',
            icon: Icons.check_circle_outline_rounded,
            color: SkColors.success,
          ),
          Container(
            width: 1,
            height: 40,
            color: SkColors.outlineVariant.withValues(alpha: 0.5),
          ),
          _buildItem(
            context,
            label: 'Average Rating',
            value: '${performance.averageRating} ★',
            icon: Icons.star_outline_rounded,
            color: SkColors.warning,
          ),
          Container(
            width: 1,
            height: 40,
            color: SkColors.outlineVariant.withValues(alpha: 0.5),
          ),
          _buildItem(
            context,
            label: 'Hours Worked',
            value: '${performance.hoursWorked}h',
            icon: Icons.access_time_rounded,
            color: SkColors.info,
          ),
        ],
      ),
    );
  }

  Widget _buildItem(
    BuildContext context, {
    required String label,
    required String value,
    required IconData icon,
    required Color color,
  }) {
    return Column(
      children: [
        Icon(icon, color: color, size: 22),
        const SizedBox(height: SkSpacing.xxs),
        Text(
          value,
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
                color: SkColors.onSurface,
              ),
        ),
        const SizedBox(height: SkSpacing.xxs),
        Text(
          label,
          style: Theme.of(context).textTheme.labelSmall?.copyWith(
                color: SkColors.onSurfaceVariant,
              ),
        ),
      ],
    );
  }
}
