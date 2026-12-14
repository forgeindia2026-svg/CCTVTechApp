import 'package:flutter/material.dart';
import '../../../../core/theme/sk_colors.dart';
import '../../../../core/theme/sk_radius.dart';
import '../../../../core/theme/sk_spacing.dart';
import '../../../../core/widgets/sk_button.dart';
import '../../../../core/widgets/sk_glass_card.dart';
import '../../domain/entities/dashboard_data.dart';

class ActiveJobCard extends StatelessWidget {
  final ActiveJob job;
  final VoidCallback? onContinueTap;
  final VoidCallback? onViewDetailsTap;

  const ActiveJobCard({
    super.key,
    required this.job,
    this.onContinueTap,
    this.onViewDetailsTap,
  });

  @override
  Widget build(BuildContext context) {
    return SkGlassCard(
      padding: SkSpacing.paddingMd,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: SkSpacing.xs,
                  vertical: SkSpacing.xxs,
                ),
                decoration: BoxDecoration(
                  color: SkColors.surfaceVariant.withValues(alpha: 0.6),
                  borderRadius: SkRadius.borderXs,
                ),
                child: Text(
                  job.orderId,
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        color: SkColors.onSurface,
                        fontWeight: FontWeight.bold,
                      ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: SkSpacing.xs,
                  vertical: SkSpacing.xxs,
                ),
                decoration: BoxDecoration(
                  color: SkColors.tertiary.withValues(alpha: 0.15),
                  borderRadius: SkRadius.borderXs,
                  border: Border.all(color: SkColors.tertiary.withValues(alpha: 0.3)),
                ),
                child: Text(
                  job.status,
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        color: SkColors.tertiary,
                        fontWeight: FontWeight.bold,
                      ),
                ),
              ),
            ],
          ),
          const SizedBox(height: SkSpacing.sm),
          Text(
            job.title,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: SkColors.onSurface,
                ),
          ),
          const SizedBox(height: SkSpacing.xxs),
          Row(
            children: [
              const Icon(Icons.business_rounded, size: 16, color: SkColors.onSurfaceVariant),
              const SizedBox(width: SkSpacing.xxs),
              Text(
                job.customer,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: SkColors.onSurfaceVariant,
                    ),
              ),
            ],
          ),
          const SizedBox(height: SkSpacing.xxs),
          Row(
            children: [
              const Icon(Icons.location_on_outlined, size: 16, color: SkColors.onSurfaceVariant),
              const SizedBox(width: SkSpacing.xxs),
              Expanded(
                child: Text(
                  job.location,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: SkColors.onSurfaceVariant,
                      ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          const SizedBox(height: SkSpacing.md),
          LinearProgressIndicator(
            value: job.progress,
            backgroundColor: SkColors.surfaceVariant.withValues(alpha: 0.5),
            color: SkColors.primary,
            minHeight: 6,
            borderRadius: BorderRadius.circular(3),
          ),
          const SizedBox(height: SkSpacing.xs),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '${(job.progress * 100).toInt()}% Progress',
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                      color: SkColors.onSurface,
                      fontWeight: FontWeight.w600,
                    ),
              ),
              Text(
                'Est. Remaining: ${job.estimatedRemainingTime}',
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                      color: SkColors.onSurfaceVariant,
                    ),
              ),
            ],
          ),
          const SizedBox(height: SkSpacing.md),
          Row(
            children: [
              Expanded(
                child: SkButton(
                  text: 'Continue Work',
                  onPressed: onContinueTap,
                ),
              ),
              const SizedBox(width: SkSpacing.sm),
              Expanded(
                child: SkButton(
                  text: 'View Details',
                  isOutlined: true,
                  onPressed: onViewDetailsTap,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
