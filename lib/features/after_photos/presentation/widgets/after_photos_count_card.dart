import 'package:flutter/material.dart';
import '../../../../core/theme/sk_colors.dart';
import '../../../../core/theme/sk_radius.dart';
import '../../../../core/theme/sk_spacing.dart';
import '../../../../core/widgets/sk_glass_card.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/entities/after_photos_data.dart';

class AfterPhotosCountCard extends StatelessWidget {
  final AfterPhotosData data;

  const AfterPhotosCountCard({
    super.key,
    required this.data,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final captured = data.requiredCapturedCount;
    final required = data.requiredCount;
    final progress = required > 0 ? (captured / required) : 0.0;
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
                  const Icon(Icons.photo_library_outlined, color: SkColors.success),
                  const SizedBox(width: SkSpacing.xs),
                  Text(
                    l10n.photoRequirementsTitle,
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: SkColors.primary,
                        ),
                  ),
                ],
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: captured >= required ? SkColors.success.withValues(alpha: 0.15) : SkColors.warning.withValues(alpha: 0.15),
                  borderRadius: SkRadius.borderSm,
                  border: Border.all(
                    color: captured >= required ? SkColors.success.withValues(alpha: 0.4) : SkColors.warning.withValues(alpha: 0.4),
                  ),
                ),
                child: Text(
                  l10n.photoCountLabel(captured, required),
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        color: captured >= required ? SkColors.success : SkColors.warning,
                        fontWeight: FontWeight.bold,
                      ),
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
              valueColor: AlwaysStoppedAnimation<Color>(
                captured >= required ? SkColors.success : SkColors.tertiary,
              ),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            '$percentage% Required Photos Captured',
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  color: SkColors.onSurfaceVariant,
                ),
          ),
        ],
      ),
    );
  }
}
