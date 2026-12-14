import 'package:flutter/material.dart';
import '../../../../core/theme/sk_colors.dart';
import '../../../../core/theme/sk_radius.dart';
import '../../../../core/theme/sk_spacing.dart';
import '../../../../core/widgets/sk_glass_card.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/entities/inspection_data.dart';

class InspectionSummaryCard extends StatelessWidget {
  final InspectionSummary summary;

  const InspectionSummaryCard({
    super.key,
    required this.summary,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final isReady = summary.isReadyForInstallation;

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
                l10n.inspectionSummaryTitle,
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: SkColors.primary,
                    ),
              ),
            ],
          ),
          const SizedBox(height: SkSpacing.sm),
          Divider(height: 1, color: SkColors.outlineVariant.withValues(alpha: 0.6)),
          const SizedBox(height: SkSpacing.md),

          // Overall Result Banner
          Container(
            width: double.infinity,
            padding: SkSpacing.paddingSm,
            decoration: BoxDecoration(
              color: isReady ? SkColors.success.withValues(alpha: 0.15) : SkColors.warning.withValues(alpha: 0.15),
              borderRadius: SkRadius.borderSm,
              border: Border.all(
                color: isReady ? SkColors.success.withValues(alpha: 0.4) : SkColors.warning.withValues(alpha: 0.4),
              ),
            ),
            child: Row(
              children: [
                Icon(
                  isReady ? Icons.check_circle_rounded : Icons.warning_amber_rounded,
                  color: isReady ? SkColors.success : SkColors.warning,
                  size: 24,
                ),
                const SizedBox(width: SkSpacing.xs),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        isReady ? l10n.readyForInstallation : l10n.issuesRequireAttention,
                        style: Theme.of(context).textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.bold,
                              color: isReady ? SkColors.success : SkColors.warning,
                            ),
                      ),
                      Text(
                        isReady
                            ? 'All checklist items verified. Site is ready for equipment installation.'
                            : 'Resolve pending checks, failed items, or missing materials before proceeding.',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: SkColors.onSurface,
                            ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: SkSpacing.md),

          // Breakdown metrics grid
          Row(
            children: [
              _buildMetricTile(
                context,
                label: l10n.totalChecks,
                value: summary.totalChecks.toString(),
                color: SkColors.primary,
              ),
              _buildMetricTile(
                context,
                label: l10n.statusPassed,
                value: summary.passed.toString(),
                color: SkColors.success,
              ),
              _buildMetricTile(
                context,
                label: l10n.statusFailed,
                value: summary.failed.toString(),
                color: SkColors.error,
              ),
              _buildMetricTile(
                context,
                label: l10n.statusNotApplicable,
                value: summary.notApplicable.toString(),
                color: SkColors.secondary,
              ),
              _buildMetricTile(
                context,
                label: l10n.missingMaterials,
                value: summary.missingMaterials.toString(),
                color: summary.missingMaterials > 0 ? SkColors.error : SkColors.success,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildMetricTile(
    BuildContext context, {
    required String label,
    required String value,
    required Color color,
  }) {
    return Expanded(
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 2),
        padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
        decoration: BoxDecoration(
          color: SkColors.surfaceVariant.withValues(alpha: 0.5),
          borderRadius: SkRadius.borderSm,
          border: Border.all(color: Colors.white.withValues(alpha: 0.4)),
        ),
        child: Column(
          children: [
            Text(
              value,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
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
      ),
    );
  }
}
