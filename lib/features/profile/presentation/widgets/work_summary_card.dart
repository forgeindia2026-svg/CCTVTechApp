import 'package:flutter/material.dart';
import '../../../../core/theme/sk_colors.dart';
import '../../../../core/theme/sk_radius.dart';
import '../../../../core/theme/sk_spacing.dart';
import '../../../../core/widgets/sk_glass_card.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/entities/technician_profile.dart';

class WorkSummaryCard extends StatelessWidget {
  final WorkSummary summary;

  const WorkSummaryCard({
    super.key,
    required this.summary,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return SkGlassCard(
      padding: SkSpacing.paddingMd,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.analytics_outlined, color: SkColors.primary),
              const SizedBox(width: SkSpacing.xs),
              Text(
                l10n.workSummarySection,
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: SkColors.primary,
                    ),
              ),
            ],
          ),
          const SizedBox(height: SkSpacing.sm),
          Divider(height: 1, color: SkColors.outlineVariant.withValues(alpha: 0.5)),
          const SizedBox(height: SkSpacing.sm),
          Row(
            children: [
              Expanded(
                child: _buildMetricBox(
                  context,
                  label: l10n.totalJobsLabel,
                  value: '${summary.totalJobs}',
                  icon: Icons.assignment_outlined,
                  color: SkColors.primary,
                ),
              ),
              const SizedBox(width: SkSpacing.xs),
              Expanded(
                child: _buildMetricBox(
                  context,
                  label: l10n.completedJobsLabel,
                  value: '${summary.completedJobs}',
                  icon: Icons.task_alt_rounded,
                  color: SkColors.success,
                ),
              ),
              const SizedBox(width: SkSpacing.xs),
              Expanded(
                child: _buildMetricBox(
                  context,
                  label: l10n.pendingJobsLabel,
                  value: '${summary.pendingJobs}',
                  icon: Icons.pending_actions_rounded,
                  color: SkColors.warning,
                ),
              ),
            ],
          ),
          const SizedBox(height: SkSpacing.sm),
          Row(
            children: [
              Expanded(
                child: _buildMetricBox(
                  context,
                  label: l10n.completionRateLabel,
                  value: '${summary.completionRate}%',
                  icon: Icons.percent_rounded,
                  color: SkColors.tertiary,
                ),
              ),
              const SizedBox(width: SkSpacing.xs),
              Expanded(
                child: _buildMetricBox(
                  context,
                  label: l10n.averageRatingLabel,
                  value: '${summary.averageRating} ★',
                  icon: Icons.star_rounded,
                  color: const Color(
                    0xFFEAB308,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildMetricBox(
    BuildContext context, {
    required String label,
    required String value,
    required IconData icon,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
        borderRadius: SkRadius.borderSm,
        border: Border.all(color: color.withValues(alpha: 0.25)),
      ),
      child: Column(
        children: [
          Icon(icon, size: 18, color: color),
          const SizedBox(height: 4),
          Text(
            value,
            style: Theme.of(context).textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: color,
                ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  color: SkColors.onSurfaceVariant,
                  fontSize: 10,
                ),
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}
