import 'package:flutter/material.dart';
import '../../core/theme/sk_colors.dart';
import '../../core/theme/sk_radius.dart';
import '../../core/theme/sk_spacing.dart';
import '../enums/order_status.dart';

class OrderStatusChip extends StatelessWidget {
  final OrderStatus status;

  const OrderStatusChip({super.key, required this.status});

  @override
  Widget build(BuildContext context) {
    final config = _getStatusConfig(status);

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
          Container(
            width: 6,
            height: 6,
            decoration: BoxDecoration(
              color: config.textColor,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: SkSpacing.xxs),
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

  _StatusConfig _getStatusConfig(OrderStatus status) {
    switch (status) {
      case OrderStatus.assigned:
        return _StatusConfig(
          label: 'Assigned',
          backgroundColor: SkColors.info.withValues(alpha: 0.1),
          textColor: SkColors.info,
        );
      case OrderStatus.accepted:
        return _StatusConfig(
          label: 'Accepted',
          backgroundColor: SkColors.primaryContainer,
          textColor: SkColors.primary,
        );
      case OrderStatus.inProgress:
        return _StatusConfig(
          label: 'In Progress',
          backgroundColor: SkColors.warning.withValues(alpha: 0.1),
          textColor: SkColors.warning,
        );
      case OrderStatus.pending:
        return _StatusConfig(
          label: 'Pending',
          backgroundColor: SkColors.secondaryContainer,
          textColor: SkColors.secondary,
        );
      case OrderStatus.completed:
        return _StatusConfig(
          label: 'Completed',
          backgroundColor: SkColors.success.withValues(alpha: 0.1),
          textColor: SkColors.success,
        );
      case OrderStatus.all:
        return _StatusConfig(
          label: 'All',
          backgroundColor: SkColors.surfaceVariant,
          textColor: SkColors.onSurfaceVariant,
        );
    }
  }
}

class _StatusConfig {
  final String label;
  final Color backgroundColor;
  final Color textColor;

  const _StatusConfig({
    required this.label,
    required this.backgroundColor,
    required this.textColor,
  });
}
