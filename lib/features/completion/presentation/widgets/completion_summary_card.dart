import 'package:flutter/material.dart';
import '../../../../core/theme/sk_colors.dart';
import '../../../../core/theme/sk_radius.dart';
import '../../../../core/theme/sk_spacing.dart';
import '../../../../core/widgets/sk_glass_card.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/entities/completion_data.dart';

class CompletionSummaryCard extends StatelessWidget {
  final CompletionSummaryInfo summary;

  const CompletionSummaryCard({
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
              const Icon(Icons.assignment_turned_in_rounded, color: SkColors.primary),
              const SizedBox(width: SkSpacing.xs),
              Expanded(
                child: Text(
                  l10n.completionSummaryTitle,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: SkColors.primary,
                      ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: SkColors.primary.withValues(alpha: 0.1),
                  borderRadius: SkRadius.borderSm,
                ),
                child: Text(
                  '${(summary.progressPercentage * 100).toInt()}% ${l10n.overallProgress}',
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        color: SkColors.primary,
                        fontWeight: FontWeight.bold,
                      ),
                ),
              ),
            ],
          ),
          const SizedBox(height: SkSpacing.sm),
          Divider(height: 1, color: SkColors.outlineVariant.withValues(alpha: 0.5)),
          const SizedBox(height: SkSpacing.sm),
          Text(
            summary.title,
            style: Theme.of(context).textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: SkColors.onSurface,
                ),
          ),
          const SizedBox(height: SkSpacing.xs),
          _buildDetailRow(
            context,
            icon: Icons.person_outline_rounded,
            label: l10n.customerNameLabel,
            value: summary.customerName,
          ),
          const SizedBox(height: SkSpacing.xs),
          _buildDetailRow(
            context,
            icon: Icons.location_on_outlined,
            label: l10n.locationLabel,
            value: summary.location,
          ),
          const SizedBox(height: SkSpacing.xs),
          _buildDetailRow(
            context,
            icon: Icons.timer_outlined,
            label: l10n.workDurationLabel,
            value: summary.totalWorkDuration,
          ),
          const SizedBox(height: SkSpacing.sm),
          Row(
            children: [
              Expanded(
                child: _buildMetricTile(
                  context,
                  icon: Icons.task_alt_rounded,
                  label: l10n.completedTasksLabel,
                  value: '${summary.completedTasksCount} / ${summary.totalTasksCount}',
                ),
              ),
              const SizedBox(width: SkSpacing.sm),
              Expanded(
                child: _buildMetricTile(
                  context,
                  icon: Icons.inventory_2_outlined,
                  label: l10n.materialsUsedTitle,
                  value: '${summary.materialsCount} items',
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildDetailRow(
    BuildContext context, {
    required IconData icon,
    required String label,
    required String value,
  }) {
    return Row(
      children: [
        Icon(icon, size: 16, color: SkColors.onSurfaceVariant),
        const SizedBox(width: SkSpacing.xs),
        Text(
          '$label: ',
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: SkColors.onSurfaceVariant,
              ),
        ),
        Expanded(
          child: Text(
            value,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  fontWeight: FontWeight.w600,
                  color: SkColors.onSurface,
                ),
          ),
        ),
      ],
    );
  }

  Widget _buildMetricTile(
    BuildContext context, {
    required IconData icon,
    required String label,
    required String value,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: SkColors.surfaceVariant.withValues(alpha: 0.5),
        borderRadius: SkRadius.borderSm,
        border: Border.all(color: SkColors.outlineVariant.withValues(alpha: 0.4)),
      ),
      child: Row(
        children: [
          Icon(icon, size: 18, color: SkColors.primary),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        color: SkColors.onSurfaceVariant,
                        fontSize: 10,
                      ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                Text(
                  value,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: SkColors.onSurface,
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
