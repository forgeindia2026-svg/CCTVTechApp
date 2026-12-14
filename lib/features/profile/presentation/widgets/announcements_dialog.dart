import 'package:flutter/material.dart';
import '../../../../core/theme/sk_colors.dart';
import '../../../../core/theme/sk_radius.dart';
import '../../../../core/theme/sk_spacing.dart';

class AnnouncementsDialog extends StatelessWidget {
  const AnnouncementsDialog({super.key});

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
                        color: SkColors.primary.withValues(alpha: 0.15),
                        borderRadius: SkRadius.borderSm,
                      ),
                      child: const Icon(Icons.campaign_rounded, color: SkColors.primary, size: 22),
                    ),
                    const SizedBox(width: 10),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: const [
                        Text(
                          'Announcements',
                          style: TextStyle(color: Colors.white, fontSize: 17, fontWeight: FontWeight.bold),
                        ),
                        Text(
                          'SK Technology Official Notices',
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

            // Announcements List
            _buildNoticeCard(
              title: 'Diwali Festive Bonus & Overtime Rates',
              message: 'Technicians completing installations during festive days will receive 1.5x payout per job plus festival hamper.',
              date: '23 Oct 2026',
              tag: 'IMPORTANT',
              tagColor: SkColors.warning,
            ),
            const SizedBox(height: 8),
            _buildNoticeCard(
              title: 'Mandatory Safety Protocol on Site',
              message: 'Safety helmets, rubber-insulated footwear, and harness must be worn during ladder mounting. Spot audits will take place.',
              date: '21 Oct 2026',
              tag: 'SAFETY',
              tagColor: SkColors.error,
            ),
            const SizedBox(height: 8),
            _buildNoticeCard(
              title: 'New Hikvision & CP Plus Stock Dispatched',
              message: 'New batch of 4MP ColorVu cameras, NVRs, and Cat6 cable rolls are available at the Hosur depot for job pickup.',
              date: '19 Oct 2026',
              tag: 'WAREHOUSE',
              tagColor: SkColors.primary,
            ),

            const SizedBox(height: 14),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () => Navigator.of(context).pop(),
                style: ElevatedButton.styleFrom(
                  backgroundColor: SkColors.primary,
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  shape: RoundedRectangleBorder(borderRadius: SkRadius.borderSm),
                ),
                child: const Text('Mark as Read', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNoticeCard({
    required String title,
    required String message,
    required String date,
    required String tag,
    required Color tagColor,
  }) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: SkColors.surfaceVariant.withValues(alpha: 0.4),
        borderRadius: SkRadius.borderSm,
        border: Border.all(color: SkColors.outlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: tagColor.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Text(
                  tag,
                  style: TextStyle(color: tagColor, fontSize: 9.5, fontWeight: FontWeight.bold),
                ),
              ),
              Text(date, style: const TextStyle(color: SkColors.secondary, fontSize: 10)),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            title,
            style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 3),
          Text(
            message,
            style: const TextStyle(color: SkColors.secondary, fontSize: 11),
          ),
        ],
      ),
    );
  }
}
