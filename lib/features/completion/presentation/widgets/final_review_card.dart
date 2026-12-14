import 'package:flutter/material.dart';
import '../../../../core/theme/sk_colors.dart';
import '../../../../core/theme/sk_radius.dart';
import '../../../../core/theme/sk_spacing.dart';
import '../../../../core/widgets/sk_glass_card.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/entities/completion_data.dart';

class FinalReviewCard extends StatelessWidget {
  final FinalReviewSummary reviewSummary;
  final String technicianSummary;

  const FinalReviewCard({
    super.key,
    required this.reviewSummary,
    required this.technicianSummary,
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
              const Icon(Icons.rate_review_outlined, color: SkColors.primary),
              const SizedBox(width: SkSpacing.xs),
              Text(
                l10n.finalReviewTitle,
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
                child: _buildMetricTile(
                  context,
                  icon: Icons.photo_library_outlined,
                  label: l10n.reviewBeforePhotos,
                  value: '${reviewSummary.beforePhotosCount} photos',
                  color: SkColors.secondary,
                ),
              ),
              const SizedBox(width: SkSpacing.sm),
              Expanded(
                child: _buildMetricTile(
                  context,
                  icon: Icons.add_a_photo_outlined,
                  label: l10n.reviewAfterPhotos,
                  value: '${reviewSummary.afterPhotosCount} photos',
                  color: SkColors.success,
                ),
              ),
            ],
          ),
          const SizedBox(height: SkSpacing.sm),
          Row(
            children: [
              Expanded(
                child: _buildMetricTile(
                  context,
                  icon: Icons.task_alt_rounded,
                  label: l10n.reviewCompletedTasks,
                  value: '${reviewSummary.completedTasksCount}/${reviewSummary.totalTasksCount}',
                  color: SkColors.primary,
                ),
              ),
              const SizedBox(width: SkSpacing.sm),
              Expanded(
                child: _buildMetricTile(
                  context,
                  icon: Icons.verified_user_outlined,
                  label: l10n.reviewInspectionResult,
                  value: reviewSummary.inspectionResult,
                  color: SkColors.success,
                ),
              ),
            ],
          ),
          const SizedBox(height: SkSpacing.md),
          Text(
            l10n.reviewMaterialsUsed,
            style: Theme.of(context).textTheme.labelMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                  color: SkColors.onSurfaceVariant,
                ),
          ),
          const SizedBox(height: 6),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: reviewSummary.materialsUsed.map((m) {
              return Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  color: SkColors.surfaceVariant.withValues(alpha: 0.6),
                  borderRadius: SkRadius.borderSm,
                  border: Border.all(color: SkColors.outlineVariant.withValues(alpha: 0.4)),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.check_circle, size: 12, color: SkColors.primary),
                    const SizedBox(width: 6),
                    Text(
                      m,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            fontSize: 12,
                            color: SkColors.onSurface,
                          ),
                    ),
                  ],
                ),
              );
            }).toList(),
          ),
          if (technicianSummary.trim().isNotEmpty) ...[
            const SizedBox(height: SkSpacing.md),
            Text(
              l10n.reviewTechnicianNotes,
              style: Theme.of(context).textTheme.labelMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                    color: SkColors.onSurfaceVariant,
                  ),
            ),
            const SizedBox(height: 6),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: SkColors.surfaceVariant.withValues(alpha: 0.5),
                borderRadius: SkRadius.borderSm,
                border: Border.all(color: SkColors.outlineVariant.withValues(alpha: 0.4)),
              ),
              child: Text(
                technicianSummary,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: SkColors.onSurface,
                    ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildMetricTile(
    BuildContext context, {
    required IconData icon,
    required String label,
    required String value,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
        borderRadius: SkRadius.borderSm,
        border: Border.all(color: color.withValues(alpha: 0.25)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 16, color: color),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  label,
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        color: SkColors.onSurfaceVariant,
                        fontSize: 11,
                      ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: color,
                ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}
