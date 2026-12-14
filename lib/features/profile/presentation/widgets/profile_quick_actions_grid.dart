import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/routes/app_routes.dart';
import '../../../../core/theme/sk_colors.dart';
import '../../../../core/theme/sk_radius.dart';
import '../../../../core/theme/sk_spacing.dart';
import '../../../../core/widgets/sk_glass_card.dart';

class ProfileQuickActionsGrid extends StatelessWidget {
  const ProfileQuickActionsGrid({super.key});

  @override
  Widget build(BuildContext context) {
    return SkGlassCard(
      padding: SkSpacing.paddingMd,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: const [
              Icon(Icons.dashboard_customize_rounded, color: SkColors.primary, size: 20),
              SizedBox(width: SkSpacing.xs),
              Text(
                'Quick Services & Tools',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: SkSpacing.md),

          // 2x2 Grid of Actions
          Row(
            children: [
              // 1. QR Scanner / Repository
              Expanded(
                child: _buildActionTile(
                  context,
                  title: 'QR Codes',
                  subtitle: 'Equipment & Payments',
                  icon: Icons.qr_code_scanner_rounded,
                  color: SkColors.primary,
                  onTap: () => context.push(AppRoutes.qrCodes),
                ),
              ),
              const SizedBox(width: SkSpacing.xs),
              // 2. Leaderboard
              Expanded(
                child: _buildActionTile(
                  context,
                  title: 'Leaderboard',
                  subtitle: 'Rank #1 • Top Tech',
                  icon: Icons.emoji_events_rounded,
                  color: SkColors.warning,
                  badge: '#1',
                  onTap: () => context.push(AppRoutes.leaderboard),
                ),
              ),
            ],
          ),
          const SizedBox(height: SkSpacing.xs),
          Row(
            children: [
              // 3. Announcements
              Expanded(
                child: _buildActionTile(
                  context,
                  title: 'Announcements',
                  subtitle: 'Live Broadcasts',
                  icon: Icons.campaign_rounded,
                  color: SkColors.tertiary,
                  onTap: () => context.push(AppRoutes.announcements),
                ),
              ),
              const SizedBox(width: SkSpacing.xs),
              // 4. Notifications
              Expanded(
                child: _buildActionTile(
                  context,
                  title: 'Notifications',
                  subtitle: 'System Alerts',
                  icon: Icons.notifications_active_rounded,
                  color: const Color(0xFF818CF8), // Violet accent
                  onTap: () {
                    context.push(AppRoutes.notifications);
                  },
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildActionTile(
    BuildContext context, {
    required String title,
    required String subtitle,
    required IconData icon,
    required Color color,
    required VoidCallback onTap,
    String? badge,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: SkRadius.borderMd,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
        decoration: BoxDecoration(
          color: SkColors.surfaceVariant.withValues(alpha: 0.45),
          borderRadius: SkRadius.borderMd,
          border: Border.all(color: SkColors.outlineVariant),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(icon, color: color, size: 20),
                ),
                if (badge != null)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                    decoration: BoxDecoration(
                      color: color.withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: color.withValues(alpha: 0.4)),
                    ),
                    child: Text(
                      badge,
                      style: TextStyle(color: color, fontSize: 10, fontWeight: FontWeight.bold),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 10),
            Text(
              title,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 13,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              subtitle,
              style: const TextStyle(
                color: SkColors.secondary,
                fontSize: 10.5,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }
}
