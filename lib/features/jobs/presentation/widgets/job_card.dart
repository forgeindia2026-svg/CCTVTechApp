import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/routes/app_routes.dart';
import '../../../../core/theme/sk_colors.dart';
import '../../domain/entities/job_item.dart';

class JobCard extends StatelessWidget {
  final JobItem job;
  final VoidCallback onTap;
  final VoidCallback? onAccept;
  final VoidCallback? onDecline;
  final VoidCallback? onStartWork;

  const JobCard({
    super.key,
    required this.job,
    required this.onTap,
    this.onAccept,
    this.onDecline,
    this.onStartWork,
  });

  @override
  Widget build(BuildContext context) {
    Color typeColor;
    IconData typeIcon;

    switch (job.jobType) {
      case JobType.order:
        typeColor = const Color(0xFF10B981);
        typeIcon = Icons.shopping_bag_outlined;
        break;
      case JobType.clientVisit:
        typeColor = const Color(0xFF3B82F6);
        typeIcon = Icons.location_on_outlined;
        break;
      case JobType.task:
        typeColor = const Color(0xFFF59E0B);
        typeIcon = Icons.assignment_outlined;
        break;
      case JobType.serviceRequest:
        typeColor = const Color(0xFF8B5CF6);
        typeIcon = Icons.build_circle_outlined;
        break;
    }

    Color statusColor;
    String statusLabel;
    IconData statusIcon;

    if (job.adminApproved) {
      statusColor = const Color(0xFF14B8A6); // Teal / Emerald
      statusLabel = 'Approved';
      statusIcon = Icons.verified_rounded;
    } else {
      switch (job.status) {
        case JobItemStatus.completed:
          statusColor = const Color(0xFF10B981);
          statusLabel = 'Completed';
          statusIcon = Icons.check_circle_outline_rounded;
          break;
        case JobItemStatus.inProgress:
          statusColor = const Color(0xFF3B82F6);
          statusLabel = 'In Progress';
          statusIcon = Icons.pending_actions_rounded;
          break;
        case JobItemStatus.assigned:
          statusColor = const Color(0xFF8B5CF6);
          statusLabel = 'Assigned';
          statusIcon = Icons.assignment_ind_rounded;
          break;
        case JobItemStatus.cancelled:
          statusColor = const Color(0xFFEF4444);
          statusLabel = 'Cancelled';
          statusIcon = Icons.cancel_outlined;
          break;
        case JobItemStatus.pending:
          statusColor = const Color(0xFFF59E0B);
          statusLabel = 'Pending';
          statusIcon = Icons.schedule_rounded;
          break;
      }
    }

    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1E2430) : Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isDark ? Colors.white.withValues(alpha: 0.08) : const Color(0xFFE2E8F0),
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: isDark ? Colors.black.withValues(alpha: 0.2) : Colors.black.withValues(alpha: 0.04),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Top row: ID + Type badge + Status badge
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: typeColor.withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: typeColor.withValues(alpha: 0.3)),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(typeIcon, size: 14, color: typeColor),
                          const SizedBox(width: 4),
                          Text(
                            job.code,
                            style: TextStyle(
                              color: typeColor,
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const Spacer(),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: statusColor.withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: statusColor.withValues(alpha: 0.3)),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(statusIcon, size: 13, color: statusColor),
                          const SizedBox(width: 4),
                          Text(
                            statusLabel,
                            style: TextStyle(
                              color: statusColor,
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),

                // Title / Service Type
                Text(
                  job.title,
                  style: TextStyle(
                    color: isDark ? Colors.white : const Color(0xFF0F172A),
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),

                // Customer Name & Location
                Row(
                  children: [
                    Icon(Icons.person_outline, size: 16, color: isDark ? SkColors.onSurfaceVariant : const Color(0xFF64748B)),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        job.customerName,
                        style: TextStyle(
                          color: isDark ? SkColors.onSurfaceVariant : const Color(0xFF334155),
                          fontSize: 13,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    Icon(Icons.location_on_outlined, size: 16, color: isDark ? SkColors.onSurfaceVariant : const Color(0xFF64748B)),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        job.customerAddress,
                        style: TextStyle(
                          color: isDark ? SkColors.onSurfaceVariant : const Color(0xFF475569),
                          fontSize: 13,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),

                if (job.adminApproved) ...[
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                    decoration: BoxDecoration(
                      color: const Color(0xFF14B8A6).withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(6),
                      border: Border.all(color: const Color(0xFF14B8A6).withValues(alpha: 0.3)),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: const [
                        Icon(Icons.verified_rounded, size: 14, color: Color(0xFF14B8A6)),
                        SizedBox(width: 6),
                        Text(
                          'Approved by Admin',
                          style: TextStyle(
                            color: Color(0xFF2DD4BF),
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                ] else if (job.status == JobItemStatus.completed) ...[
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF59E0B).withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(6),
                      border: Border.all(color: const Color(0xFFF59E0B).withValues(alpha: 0.3)),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: const [
                        Icon(Icons.hourglass_top_rounded, size: 14, color: Color(0xFFF59E0B)),
                        SizedBox(width: 6),
                        Text(
                          'Pending Admin Approval',
                          style: TextStyle(
                            color: Color(0xFFFBBF24),
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],

                const SizedBox(height: 12),
                Divider(color: isDark ? Colors.white12 : const Color(0xFFE2E8F0), height: 1),
                const SizedBox(height: 12),

                // Footer: Date + Dynamic Action Buttons
                Row(
                  children: [
                    Icon(Icons.calendar_today_outlined, size: 14, color: isDark ? Colors.white54 : const Color(0xFF64748B)),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        '${job.scheduledDate} • ${job.scheduledTime}',
                        style: TextStyle(color: isDark ? Colors.white54 : const Color(0xFF64748B), fontSize: 12),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),

                // Action Row based on status
                _buildActionButtons(context),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildActionButtons(BuildContext context) {
    final isNewAssigned = job.status == JobItemStatus.assigned ||
        (job.status == JobItemStatus.pending && job.acceptanceStatus == 'PENDING');
    final isPendingStart = job.acceptanceStatus == 'ACCEPTED' && job.status != JobItemStatus.inProgress && job.status != JobItemStatus.completed;

    if (isNewAssigned && onAccept != null && onDecline != null) {
      return Row(
        children: [
          Expanded(
            child: SizedBox(
              height: 42,
              child: OutlinedButton.icon(
                style: OutlinedButton.styleFrom(
                  foregroundColor: const Color(0xFFEF4444),
                  side: const BorderSide(color: Color(0xFFEF4444)),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                ),
                onPressed: () {
                  debugPrint('👉 Decline button tapped for ${job.code}');
                  onDecline?.call();
                },
                icon: const Icon(Icons.close, size: 18),
                label: const Text('Decline', style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold)),
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: SizedBox(
              height: 42,
              child: ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF10B981),
                  foregroundColor: Colors.white,
                  elevation: 2,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                ),
                onPressed: () {
                  debugPrint('👉 Accept button tapped for ${job.code}');
                  onAccept?.call();
                },
                icon: const Icon(Icons.check, size: 18),
                label: const Text('Accept', style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold)),
              ),
            ),
          ),
        ],
      );
    }

    if (isPendingStart && onStartWork != null) {
      return SizedBox(
        width: double.infinity,
        child: ElevatedButton.icon(
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFFFB923C),
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(vertical: 10),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
          ),
          onPressed: onStartWork,
          icon: const Icon(Icons.play_arrow_rounded, size: 20),
          label: const Text('Work Start', style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold)),
        ),
      );
    }

    if (job.status == JobItemStatus.inProgress) {
      return Row(
        children: [
          Expanded(
            child: ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF3B82F6),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 8),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
              ),
              onPressed: () {
                final encoded = Uri.encodeComponent(job.code);
                context.push('${AppRoutes.workProgress}?orderId=$encoded', extra: job.code);
              },
              icon: const Icon(Icons.play_circle_outline_rounded, size: 16),
              label: const Text('Continue Work', style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold)),
            ),
          ),
          const SizedBox(width: 8),
          InkWell(
            borderRadius: BorderRadius.circular(8),
            onTap: onTap,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
              decoration: BoxDecoration(
                color: SkColors.primary.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: SkColors.primary.withValues(alpha: 0.3)),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: const [
                  Text(
                    'Details',
                    style: TextStyle(
                      color: SkColors.primary,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  SizedBox(width: 4),
                  Icon(Icons.arrow_forward_ios, size: 10, color: SkColors.primary),
                ],
              ),
            ),
          ),
        ],
      );
    }

    // Default (e.g. Completed): View details & stages
    return Row(
      children: [
        const Spacer(),
        InkWell(
          borderRadius: BorderRadius.circular(8),
          onTap: onTap,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            decoration: BoxDecoration(
              color: SkColors.primary.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: SkColors.primary.withValues(alpha: 0.3)),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: const [
                Text(
                  'View Details & Report',
                  style: TextStyle(
                    color: SkColors.primary,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                SizedBox(width: 4),
                Icon(Icons.arrow_forward_ios, size: 10, color: SkColors.primary),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
