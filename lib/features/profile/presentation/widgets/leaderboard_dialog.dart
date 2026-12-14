import 'package:flutter/material.dart';
import '../../../../core/theme/sk_colors.dart';
import '../../../../core/theme/sk_radius.dart';
import '../../../../core/theme/sk_spacing.dart';

class LeaderboardDialog extends StatelessWidget {
  const LeaderboardDialog({super.key});

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
      child: Container(
        padding: SkSpacing.paddingMd,
        decoration: BoxDecoration(
          color: const Color(0xFF111723),
          borderRadius: SkRadius.borderLg,
          border: Border.all(color: SkColors.outline),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.6),
              blurRadius: 20,
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(6),
                      decoration: BoxDecoration(
                        color: SkColors.warning.withValues(alpha: 0.2),
                        borderRadius: SkRadius.borderSm,
                      ),
                      child: const Icon(Icons.emoji_events_rounded, color: SkColors.warning, size: 22),
                    ),
                    const SizedBox(width: 10),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: const [
                        Text(
                          'Leadership Board',
                          style: TextStyle(color: Colors.white, fontSize: 17, fontWeight: FontWeight.bold),
                        ),
                        Text(
                          'October 2026 • Top Technicians',
                          style: TextStyle(color: SkColors.secondary, fontSize: 11),
                        ),
                      ],
                    ),
                  ],
                ),
                IconButton(
                  icon: const Icon(Icons.close_rounded, color: Colors.white70),
                  onPressed: () => Navigator.of(context).pop(),
                ),
              ],
            ),
            const Divider(color: Colors.white12, height: 20),

            // Top 3 Podium Cards Banner
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    SkColors.warning.withValues(alpha: 0.15),
                    SkColors.primary.withValues(alpha: 0.08),
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: SkRadius.borderMd,
                border: Border.all(color: SkColors.warning.withValues(alpha: 0.3)),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: const [
                      Text('🥇', style: TextStyle(fontSize: 28)),
                      SizedBox(width: 8),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('You are #1 on the Board!', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 13)),
                          Text('980 Points • 52 Completed Jobs', style: TextStyle(color: SkColors.warning, fontSize: 11, fontWeight: FontWeight.w600)),
                        ],
                      ),
                    ],
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: SkColors.warning.withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Text('Top Tech', style: TextStyle(color: SkColors.warning, fontSize: 10, fontWeight: FontWeight.bold)),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),

            // Ranking List
            const Text(
              'RANKINGS THIS MONTH',
              style: TextStyle(color: SkColors.secondary, fontSize: 10, fontWeight: FontWeight.w700, letterSpacing: 1.0),
            ),
            const SizedBox(height: 8),

            _buildRankItem(rank: 1, name: 'GOPINATH.M', points: 980, jobs: 52, isCurrentUser: true, medal: '🥇'),
            _buildRankItem(rank: 2, name: 'Ramesh Kumar', points: 915, jobs: 48, isCurrentUser: false, medal: '🥈'),
            _buildRankItem(rank: 3, name: 'Suresh V', points: 870, jobs: 45, isCurrentUser: false, medal: '🥉'),
            _buildRankItem(rank: 4, name: 'Karthik S', points: 810, jobs: 40, isCurrentUser: false),
            _buildRankItem(rank: 5, name: 'Prakash R', points: 760, jobs: 38, isCurrentUser: false),

            const SizedBox(height: 12),
            Center(
              child: Text(
                'Rankings update daily at 12:00 AM based on jobs & ratings',
                style: TextStyle(color: SkColors.secondary.withValues(alpha: 0.7), fontSize: 10),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRankItem({
    required int rank,
    required String name,
    required int points,
    required int jobs,
    required bool isCurrentUser,
    String? medal,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 6),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: isCurrentUser
            ? SkColors.primary.withValues(alpha: 0.12)
            : SkColors.surfaceVariant.withValues(alpha: 0.35),
        borderRadius: SkRadius.borderSm,
        border: Border.all(
          color: isCurrentUser ? SkColors.primary.withValues(alpha: 0.5) : SkColors.outlineVariant,
        ),
      ),
      child: Row(
        children: [
          SizedBox(
            width: 24,
            child: medal != null
                ? Text(medal, style: const TextStyle(fontSize: 16))
                : Text(
                    '#$rank',
                    style: const TextStyle(color: SkColors.secondary, fontSize: 12, fontWeight: FontWeight.bold),
                  ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Row(
              children: [
                Text(
                  name,
                  style: TextStyle(
                    color: isCurrentUser ? SkColors.primary : Colors.white,
                    fontSize: 13,
                    fontWeight: isCurrentUser ? FontWeight.bold : FontWeight.w600,
                  ),
                ),
                if (isCurrentUser) ...[
                  const SizedBox(width: 6),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
                    decoration: BoxDecoration(
                      color: SkColors.primary.withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: const Text('You', style: TextStyle(color: SkColors.primary, fontSize: 9, fontWeight: FontWeight.bold)),
                  ),
                ],
              ],
            ),
          ),
          Text(
            '$jobs Jobs',
            style: const TextStyle(color: SkColors.secondary, fontSize: 11),
          ),
          const SizedBox(width: 12),
          Text(
            '$points pts',
            style: TextStyle(
              color: isCurrentUser ? SkColors.primary : Colors.white70,
              fontSize: 12,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}
