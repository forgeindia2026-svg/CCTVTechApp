import 'package:flutter/material.dart';
import '../../../../core/theme/sk_colors.dart';
import '../../../../core/theme/sk_radius.dart';
import '../../../../core/theme/sk_spacing.dart';
import '../../../../l10n/app_localizations.dart';
import '../bloc/notifications_event.dart';

class NotificationsFilterChips extends StatelessWidget {
  final NotificationFilter currentFilter;
  final Function(NotificationFilter) onFilterSelected;

  const NotificationsFilterChips({
    super.key,
    required this.currentFilter,
    required this.onFilterSelected,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: SkSpacing.md),
      child: Row(
        children: [
          _buildChip(context, filter: NotificationFilter.all, label: l10n.filterAll),
          const SizedBox(width: SkSpacing.xs),
          _buildChip(context, filter: NotificationFilter.unread, label: l10n.filterUnread),
          const SizedBox(width: SkSpacing.xs),
          _buildChip(context, filter: NotificationFilter.jobs, label: l10n.filterJobs),
          const SizedBox(width: SkSpacing.xs),
          _buildChip(context, filter: NotificationFilter.system, label: l10n.filterSystem),
        ],
      ),
    );
  }

  Widget _buildChip(
    BuildContext context, {
    required NotificationFilter filter,
    required String label,
  }) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isSelected = currentFilter == filter;
    final unselectedBg = isDark ? SkColors.surfaceVariant.withValues(alpha: 0.5) : const Color(0xFFE2E8F0);
    final unselectedTextColor = isDark ? SkColors.onSurfaceVariant : const Color(0xFF475569);
    final unselectedBorder = isDark ? SkColors.outlineVariant.withValues(alpha: 0.5) : const Color(0xFFCBD5E1);

    return ChoiceChip(
      label: Text(label),
      selected: isSelected,
      onSelected: (_) => onFilterSelected(filter),
      selectedColor: SkColors.primary,
      backgroundColor: unselectedBg,
      labelStyle: Theme.of(context).textTheme.bodySmall?.copyWith(
            color: isSelected ? Colors.white : unselectedTextColor,
            fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
          ),
      shape: RoundedRectangleBorder(
        borderRadius: SkRadius.borderSm,
        side: BorderSide(
          color: isSelected ? SkColors.primary : unselectedBorder,
        ),
      ),
      showCheckmark: false,
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
    );
  }
}
