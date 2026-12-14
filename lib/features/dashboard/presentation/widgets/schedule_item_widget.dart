import 'package:flutter/material.dart';
import '../../../../core/theme/sk_colors.dart';
import '../../../../core/theme/sk_spacing.dart';
import '../../../../core/widgets/sk_glass_card.dart';
import '../../domain/entities/dashboard_data.dart';

class ScheduleItemWidget extends StatelessWidget {
  final ScheduleItemData item;

  const ScheduleItemWidget({super.key, required this.item});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: SkSpacing.sm),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 72,
            child: Text(
              item.time,
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: SkColors.primary,
                  ),
            ),
          ),
          Container(
            width: 12,
            height: 12,
            margin: const EdgeInsets.only(top: 2, right: SkSpacing.sm),
            decoration: const BoxDecoration(
              color: SkColors.primary,
              shape: BoxShape.circle,
            ),
          ),
          Expanded(
            child: SkGlassCard(
              padding: SkSpacing.paddingSm,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.title,
                    style: Theme.of(context).textTheme.labelLarge?.copyWith(
                          color: SkColors.onSurface,
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                  const SizedBox(height: SkSpacing.xxs),
                  Text(
                    item.location,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: SkColors.onSurfaceVariant,
                        ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
