import 'package:flutter/material.dart';
import '../../../../core/theme/sk_colors.dart';
import '../../../../core/theme/sk_radius.dart';
import '../../../../core/theme/sk_spacing.dart';
import '../../../../core/widgets/sk_glass_card.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/entities/installation_data.dart';

class InstallationTaskCard extends StatelessWidget {
  final InstallationTask task;
  final ValueChanged<InstallationTaskStatus> onStatusChanged;

  const InstallationTaskCard({
    super.key,
    required this.task,
    required this.onStatusChanged,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final isCompleted = task.status == InstallationTaskStatus.completed;
    final isBlocked = task.status == InstallationTaskStatus.blocked;

    return SkGlassCard(
      borderColor: isCompleted
          ? SkColors.success.withValues(alpha: 0.4)
          : isBlocked
              ? SkColors.error.withValues(alpha: 0.4)
              : Colors.white.withValues(alpha: 0.5),
      padding: SkSpacing.paddingMd,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildStatusIcon(task.status),
              const SizedBox(width: SkSpacing.xs),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            task.title,
                            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.bold,
                                  color: SkColors.primary,
                                  decoration: isCompleted ? TextDecoration.lineThrough : null,
                                ),
                          ),
                        ),
                        if (task.isRequired)
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                            decoration: BoxDecoration(
                              color: SkColors.primary.withValues(alpha: 0.08),
                              borderRadius: SkRadius.borderSm,
                            ),
                            child: Text(
                              'Required',
                              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                                    fontSize: 10,
                                    color: SkColors.primary,
                                    fontWeight: FontWeight.w600,
                                  ),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(
                      task.description,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: SkColors.onSurfaceVariant,
                          ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: SkSpacing.md),

          // Status Choice Pills (Pending, In Progress, Completed, Blocked)
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                _buildChoiceChip(
                  context,
                  status: InstallationTaskStatus.completed,
                  label: l10n.taskStatusCompleted,
                  icon: Icons.check_circle_outline_rounded,
                  activeColor: SkColors.success,
                ),
                const SizedBox(width: SkSpacing.xs),
                _buildChoiceChip(
                  context,
                  status: InstallationTaskStatus.inProgress,
                  label: l10n.taskStatusInProgress,
                  icon: Icons.play_circle_outline_rounded,
                  activeColor: SkColors.info,
                ),
                const SizedBox(width: SkSpacing.xs),
                _buildChoiceChip(
                  context,
                  status: InstallationTaskStatus.pending,
                  label: l10n.taskStatusPending,
                  icon: Icons.hourglass_empty_rounded,
                  activeColor: SkColors.warning,
                ),
                const SizedBox(width: SkSpacing.xs),
                _buildChoiceChip(
                  context,
                  status: InstallationTaskStatus.blocked,
                  label: l10n.taskStatusBlocked,
                  icon: Icons.block_rounded,
                  activeColor: SkColors.error,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatusIcon(InstallationTaskStatus status) {
    switch (status) {
      case InstallationTaskStatus.completed:
        return const Icon(Icons.check_circle_rounded, color: SkColors.success, size: 22);
      case InstallationTaskStatus.inProgress:
        return const Icon(Icons.play_circle_fill_rounded, color: SkColors.info, size: 22);
      case InstallationTaskStatus.blocked:
        return const Icon(Icons.error_rounded, color: SkColors.error, size: 22);
      case InstallationTaskStatus.pending:
        return const Icon(Icons.hourglass_bottom_rounded, color: SkColors.warning, size: 22);
    }
  }

  Widget _buildChoiceChip(
    BuildContext context, {
    required InstallationTaskStatus status,
    required String label,
    required IconData icon,
    required Color activeColor,
  }) {
    final isSelected = task.status == status;

    return ChoiceChip(
      selected: isSelected,
      label: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            icon,
            size: 15,
            color: isSelected ? Colors.white : SkColors.onSurfaceVariant,
          ),
          const SizedBox(width: 4),
          Text(label),
        ],
      ),
      selectedColor: activeColor,
      backgroundColor: SkColors.surfaceVariant.withValues(alpha: 0.6),
      labelStyle: TextStyle(
        color: isSelected ? Colors.white : SkColors.onSurfaceVariant,
        fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
        fontSize: 12,
      ),
      onSelected: (_) => onStatusChanged(status),
    );
  }
}
