import 'package:flutter/material.dart';
import '../../../../core/theme/sk_colors.dart';
import '../../../../core/theme/sk_spacing.dart';
import '../../../../core/widgets/sk_glass_card.dart';
import '../../domain/entities/inspection_data.dart';

class InspectionProgressCard extends StatelessWidget {
  final InspectionSummary summary;

  const InspectionProgressCard({
    super.key,
    required this.summary,
  });

  @override
  Widget build(BuildContext context) {
    final total = summary.totalChecks;
    final completed = summary.passed + summary.failed + summary.notApplicable;
    final progress = total > 0 ? (completed / total) : 0.0;
    final percentage = (progress * 100).toInt();

    return SkGlassCard(
      padding: SkSpacing.paddingMd,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  const Icon(Icons.published_with_changes_rounded, size: 20, color: SkColors.success),
                  const SizedBox(width: SkSpacing.xs),
                  Text(
                    'Inspection Progress',
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: SkColors.primary,
                        ),
                  ),
                ],
              ),
              Text(
                '$percentage% Completed ($completed/$total)',
                style: Theme.of(context).textTheme.labelMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: SkColors.success,
                    ),
              ),
            ],
          ),
          const SizedBox(height: SkSpacing.xs),
          ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 8,
              backgroundColor: SkColors.surfaceVariant.withValues(alpha: 0.8),
              valueColor: const AlwaysStoppedAnimation<Color>(SkColors.success),
            ),
          ),
        ],
      ),
    );
  }
}
