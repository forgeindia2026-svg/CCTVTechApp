import 'package:flutter/material.dart';
import '../../../../core/theme/sk_colors.dart';
import '../../../../core/theme/sk_radius.dart';
import '../../../../core/theme/sk_spacing.dart';
import '../../../../core/widgets/sk_glass_card.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/entities/notification_item.dart';
import '../../domain/entities/notification_type.dart';

class NotificationCard extends StatelessWidget {
  final NotificationItem item;
  final VoidCallback onTap;
  final VoidCallback onMarkAsRead;
  final VoidCallback onDelete;

  const NotificationCard({
    super.key,
    required this.item,
    required this.onTap,
    required this.onMarkAsRead,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final iconData = _getNotificationIcon(item.type);
    final iconColor = _getNotificationColor(item.type);
    final typeLabel = _getNotificationTypeLabel(l10n, item.type);
    final timeStr = _formatTimestamp(l10n, item.timestamp);

    return SkGlassCard(
      padding: SkSpacing.paddingSm,
      child: InkWell(
        onTap: onTap,
        borderRadius: SkRadius.borderSm,
        child: Padding(
          padding: const EdgeInsets.all(4.0),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 1. Icon Avatar with Type Color
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: iconColor.withValues(alpha: 0.12),
                  shape: BoxShape.circle,
                  border: Border.all(color: iconColor.withValues(alpha: 0.3)),
                ),
                child: Icon(
                  iconData,
                  color: iconColor,
                  size: 22,
                ),
              ),
              const SizedBox(width: SkSpacing.sm),

              // 2. Notification Content
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        // Type Badge
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(
                            color: iconColor.withValues(alpha: 0.1),
                            borderRadius: SkRadius.borderSm,
                          ),
                          child: Text(
                            typeLabel,
                            style: Theme.of(context).textTheme.labelSmall?.copyWith(
                                  color: iconColor,
                                  fontSize: 10,
                                  fontWeight: FontWeight.bold,
                                ),
                          ),
                        ),
                        const Spacer(),
                        // Unread Dot
                        if (!item.isRead) ...[
                          Container(
                            width: 8,
                            height: 8,
                            decoration: const BoxDecoration(
                              color: SkColors.primary,
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: 6),
                        ],
                        // Timestamp
                        Text(
                          timeStr,
                          style: Theme.of(context).textTheme.labelSmall?.copyWith(
                                color: SkColors.onSurfaceVariant,
                                fontSize: 11,
                              ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      item.title,
                      style: Theme.of(context).textTheme.titleSmall?.copyWith(
                            fontWeight: item.isRead ? FontWeight.w600 : FontWeight.bold,
                            color: SkColors.onSurface,
                          ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      item.message,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: item.isRead
                                ? SkColors.onSurfaceVariant
                                : SkColors.onSurface,
                            height: 1.3,
                          ),
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),

              // 3. Overflow Menu Actions
              PopupMenuButton<String>(
                icon: const Icon(
                  Icons.more_vert_rounded,
                  size: 18,
                  color: SkColors.onSurfaceVariant,
                ),
                shape: const RoundedRectangleBorder(borderRadius: SkRadius.borderSm),
                onSelected: (value) {
                  if (value == 'read') {
                    onMarkAsRead();
                  } else if (value == 'delete') {
                    onDelete();
                  } else if (value == 'open') {
                    onTap();
                  }
                },
                itemBuilder: (context) => [
                  if (item.targetRoute != null)
                    PopupMenuItem(
                      value: 'open',
                      child: Row(
                        children: [
                          const Icon(Icons.open_in_new_rounded, size: 16, color: SkColors.primary),
                          const SizedBox(width: 8),
                          Text(l10n.openNotificationAction),
                        ],
                      ),
                    ),
                  if (!item.isRead)
                    PopupMenuItem(
                      value: 'read',
                      child: Row(
                        children: [
                          const Icon(Icons.mark_email_read_outlined, size: 16, color: SkColors.success),
                          const SizedBox(width: 8),
                          Text(l10n.markAsReadAction),
                        ],
                      ),
                    ),
                  PopupMenuItem(
                    value: 'delete',
                    child: Row(
                      children: [
                        const Icon(Icons.delete_outline_rounded, size: 16, color: SkColors.error),
                        const SizedBox(width: 8),
                        Text(l10n.deleteNotificationAction),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  IconData _getNotificationIcon(NotificationType type) {
    switch (type) {
      case NotificationType.newJob:
        return Icons.add_task_rounded;
      case NotificationType.jobAssignment:
        return Icons.assignment_ind_rounded;
      case NotificationType.jobUpdate:
        return Icons.update_rounded;
      case NotificationType.scheduleUpdate:
        return Icons.event_repeat_rounded;
      case NotificationType.dailyReport:
        return Icons.assessment_rounded;
      case NotificationType.adminMessage:
        return Icons.support_agent_rounded;
      case NotificationType.verificationUpdate:
        return Icons.verified_user_rounded;
      case NotificationType.systemNotification:
        return Icons.notifications_active_rounded;
    }
  }

  Color _getNotificationColor(NotificationType type) {
    switch (type) {
      case NotificationType.newJob:
      case NotificationType.jobAssignment:
        return SkColors.primary;
      case NotificationType.jobUpdate:
        return SkColors.info;
      case NotificationType.scheduleUpdate:
        return SkColors.warning;
      case NotificationType.dailyReport:
        return SkColors.tertiary;
      case NotificationType.adminMessage:
        return SkColors.secondary;
      case NotificationType.verificationUpdate:
        return SkColors.success;
      case NotificationType.systemNotification:
        return SkColors.onSurfaceVariant;
    }
  }

  String _getNotificationTypeLabel(AppLocalizations l10n, NotificationType type) {
    switch (type) {
      case NotificationType.newJob:
        return l10n.notificationTypeNewJob;
      case NotificationType.jobAssignment:
        return l10n.notificationTypeJobAssignment;
      case NotificationType.jobUpdate:
        return l10n.notificationTypeJobUpdate;
      case NotificationType.scheduleUpdate:
        return l10n.notificationTypeScheduleUpdate;
      case NotificationType.dailyReport:
        return l10n.notificationTypeDailyReport;
      case NotificationType.adminMessage:
        return l10n.notificationTypeAdminMessage;
      case NotificationType.verificationUpdate:
        return l10n.notificationTypeVerificationUpdate;
      case NotificationType.systemNotification:
        return l10n.notificationTypeSystemNotification;
    }
  }

  String _formatTimestamp(AppLocalizations l10n, DateTime timestamp) {
    final now = DateTime.now();
    final difference = now.difference(timestamp);

    if (difference.inMinutes < 1) {
      return l10n.justNow;
    } else if (difference.inMinutes < 60) {
      return l10n.minutesAgo(difference.inMinutes);
    } else if (difference.inHours < 24) {
      return l10n.hoursAgo(difference.inHours);
    } else {
      return l10n.daysAgo(difference.inDays);
    }
  }
}
