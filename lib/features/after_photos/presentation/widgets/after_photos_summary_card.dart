import 'package:flutter/material.dart';
import '../../../../core/theme/sk_colors.dart';
import '../../../../core/theme/sk_radius.dart';
import '../../../../core/theme/sk_spacing.dart';
import '../../../../core/widgets/sk_glass_card.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/entities/after_photos_data.dart';

class AfterPhotosSummaryCard extends StatelessWidget {
  final AfterPhotosSummary summary;

  const AfterPhotosSummaryCard({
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
              const Icon(Icons.verified_rounded, color: SkColors.success),
              const SizedBox(width: SkSpacing.xs),
              Expanded(
                child: Text(
                  summary.title,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: SkColors.primary,
                      ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: SkColors.success.withValues(alpha: 0.15),
                  borderRadius: SkRadius.borderSm,
                  border: Border.all(color: SkColors.success.withValues(alpha: 0.35)),
                ),
                child: Text(
                  summary.status,
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        color: SkColors.success,
                        fontWeight: FontWeight.bold,
                      ),
                ),
              ),
            ],
          ),
          const SizedBox(height: SkSpacing.sm),
          Divider(height: 1, color: SkColors.outlineVariant.withValues(alpha: 0.6)),
          const SizedBox(height: SkSpacing.sm),
          _buildInfoRow(
            context,
            icon: Icons.business_rounded,
            label: l10n.customerNameLabel,
            value: summary.customerName,
          ),
          const SizedBox(height: SkSpacing.xs),
          _buildInfoRow(
            context,
            icon: Icons.location_on_outlined,
            label: l10n.locationLabel,
            value: summary.location,
          ),
          const SizedBox(height: SkSpacing.sm),
          Text(
            l10n.completedStagesLabel,
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  color: SkColors.onSurfaceVariant,
                  fontWeight: FontWeight.w600,
                ),
          ),
          const SizedBox(height: 4),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: summary.completedStages.map((stage) {
              return Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: SkColors.primary.withValues(alpha: 0.08),
                  borderRadius: SkRadius.borderSm,
                  border: Border.all(color: SkColors.primary.withValues(alpha: 0.2)),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.check_rounded, size: 12, color: SkColors.primary),
                    const SizedBox(width: 4),
                    Text(
                      stage,
                      style: Theme.of(context).textTheme.labelSmall?.copyWith(
                            fontSize: 11,
                            color: SkColors.primary,
                          ),
                    ),
                  ],
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoRow(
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
          style: Theme.of(context).textTheme.labelSmall?.copyWith(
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
}
