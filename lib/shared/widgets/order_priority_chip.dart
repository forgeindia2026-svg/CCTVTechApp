import 'package:flutter/material.dart';
import '../../core/theme/sk_colors.dart';
import '../../core/theme/sk_radius.dart';
import '../../core/theme/sk_spacing.dart';
import '../enums/order_priority.dart';

class OrderPriorityChip extends StatelessWidget {
  final OrderPriority priority;

  const OrderPriorityChip({super.key, required this.priority});

  @override
  Widget build(BuildContext context) {
    final config = _getPriorityConfig(priority);

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: SkSpacing.xs,
        vertical: SkSpacing.xxs,
      ),
      decoration: BoxDecoration(
        color: config.backgroundColor,
        borderRadius: SkRadius.borderXs,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.flag_rounded, size: 12, color: config.textColor),
          const SizedBox(width: 2),
          Text(
            config.label,
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  color: config.textColor,
                  fontWeight: FontWeight.bold,
                ),
          ),
        ],
      ),
    );
  }

  _PriorityConfig _getPriorityConfig(OrderPriority priority) {
    switch (priority) {
      case OrderPriority.high:
        return _PriorityConfig(
          label: 'High',
          backgroundColor: SkColors.error.withValues(alpha: 0.1),
          textColor: SkColors.error,
        );
      case OrderPriority.medium:
        return _PriorityConfig(
          label: 'Medium',
          backgroundColor: SkColors.warning.withValues(alpha: 0.1),
          textColor: SkColors.warning,
        );
      case OrderPriority.low:
        return _PriorityConfig(
          label: 'Low',
          backgroundColor: SkColors.secondaryContainer,
          textColor: SkColors.secondary,
        );
    }
  }
}

class _PriorityConfig {
  final String label;
  final Color backgroundColor;
  final Color textColor;

  const _PriorityConfig({
    required this.label,
    required this.backgroundColor,
    required this.textColor,
  });
}
