import 'package:flutter/material.dart';

class JobsKpiGrid extends StatelessWidget {
  final int totalAssigned;
  final int pendingToStart;
  final int accepted;
  final int declined;
  final int inProgress;
  final int completed;
  final int adminApproved;
  final String activeKpi;
  final ValueChanged<String>? onKpiSelected;

  const JobsKpiGrid({
    super.key,
    required this.totalAssigned,
    required this.pendingToStart,
    required this.accepted,
    required this.declined,
    required this.inProgress,
    required this.completed,
    required this.adminApproved,
    this.activeKpi = 'ALL',
    this.onKpiSelected,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Column(
        children: [
          // Row 1: Total Assigned, Pending to Start, In Progress
          Row(
            children: [
              Expanded(
                child: _buildKpiCard(
                  context,
                  title: 'Total Assigned',
                  keyName: 'ALL',
                  count: totalAssigned,
                  color: const Color(0xFF38BDF8),
                  icon: Icons.assignment_outlined,
                  bgGradient: [const Color(0xFF0C4A6E).withValues(alpha: 0.5), const Color(0xFF075985).withValues(alpha: 0.2)],
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _buildKpiCard(
                  context,
                  title: 'Pending to Start',
                  keyName: 'PENDING_START',
                  count: pendingToStart,
                  color: const Color(0xFFFB923C),
                  icon: Icons.schedule_rounded,
                  bgGradient: [const Color(0xFF7C2D12).withValues(alpha: 0.5), const Color(0xFF9A3412).withValues(alpha: 0.2)],
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _buildKpiCard(
                  context,
                  title: 'In Progress',
                  keyName: 'IN_PROGRESS',
                  count: inProgress,
                  color: const Color(0xFFF59E0B),
                  icon: Icons.pending_actions_rounded,
                  bgGradient: [const Color(0xFF78350F).withValues(alpha: 0.5), const Color(0xFF92400E).withValues(alpha: 0.2)],
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          // Row 2: Accepted, Declined, Completed, Admin Approved
          Row(
            children: [
              Expanded(
                child: _buildKpiCard(
                  context,
                  title: 'Accepted',
                  keyName: 'ACCEPTED',
                  count: accepted,
                  color: const Color(0xFF10B981),
                  icon: Icons.check_circle_outline_rounded,
                  bgGradient: [const Color(0xFF064E3B).withValues(alpha: 0.5), const Color(0xFF047857).withValues(alpha: 0.2)],
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _buildKpiCard(
                  context,
                  title: 'Declined',
                  keyName: 'DECLINED',
                  count: declined,
                  color: const Color(0xFFEF4444),
                  icon: Icons.cancel_outlined,
                  bgGradient: [const Color(0xFF7F1D1D).withValues(alpha: 0.5), const Color(0xFF991B1B).withValues(alpha: 0.2)],
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _buildKpiCard(
                  context,
                  title: 'Completed',
                  keyName: 'COMPLETED',
                  count: completed,
                  color: const Color(0xFF6366F1),
                  icon: Icons.task_alt_rounded,
                  bgGradient: [const Color(0xFF312E81).withValues(alpha: 0.5), const Color(0xFF3730A3).withValues(alpha: 0.2)],
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _buildKpiCard(
                  context,
                  title: 'Approved',
                  keyName: 'APPROVED',
                  count: adminApproved,
                  color: const Color(0xFF14B8A6),
                  icon: Icons.verified_user_outlined,
                  bgGradient: [const Color(0xFF134E4A).withValues(alpha: 0.5), const Color(0xFF115E59).withValues(alpha: 0.2)],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildKpiCard(
    BuildContext context, {
    required String title,
    required String keyName,
    required int count,
    required Color color,
    required IconData icon,
    required List<Color> bgGradient,
  }) {
    final isSelected = activeKpi == keyName;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final effectiveGradient = isDark
        ? bgGradient
        : [color.withValues(alpha: 0.12), color.withValues(alpha: 0.04)];

    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: effectiveGradient,
        ),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isSelected ? (isDark ? Colors.white : color) : color.withValues(alpha: isDark ? 0.3 : 0.2),
          width: isSelected ? 2 : 1,
        ),
        boxShadow: [
          BoxShadow(
            color: isSelected ? color.withValues(alpha: 0.3) : (isDark ? Colors.black.withValues(alpha: 0.2) : Colors.black.withValues(alpha: 0.04)),
            blurRadius: isSelected ? 8 : 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: () => onKpiSelected?.call(keyName),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(4),
                      decoration: BoxDecoration(
                        color: color.withValues(alpha: 0.2),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(icon, size: 13, color: color),
                    ),
                    Text(
                      count.toString(),
                      style: TextStyle(
                        color: color,
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        letterSpacing: -0.5,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: isSelected ? (isDark ? Colors.white : color) : (isDark ? Colors.white70 : const Color(0xFF475569)),
                    fontSize: 10,
                    fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
