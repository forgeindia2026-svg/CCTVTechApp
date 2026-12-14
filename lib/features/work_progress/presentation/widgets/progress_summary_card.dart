import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../../core/theme/sk_colors.dart';
import '../../../../core/theme/sk_radius.dart';
import '../../../../core/theme/sk_spacing.dart';
import '../../../../shared/widgets/order_priority_chip.dart';
import '../../domain/entities/work_progress_data.dart';

class ProgressSummaryCard extends StatelessWidget {
  final WorkProgressData data;

  const ProgressSummaryCard({super.key, required this.data});

  Future<void> _makePhoneCall(BuildContext context, String phoneNumber) async {
    final cleanPhone = phoneNumber.replaceAll(RegExp(r'[^0-9+]'), '');
    if (cleanPhone.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No phone number available for this customer.')),
      );
      return;
    }
    final Uri launchUri = Uri(
      scheme: 'tel',
      path: cleanPhone,
    );
    try {
      final launched = await launchUrl(launchUri, mode: LaunchMode.externalApplication);
      if (!launched) {
        await launchUrl(launchUri);
      }
    } catch (_) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Could not launch dialer for $cleanPhone')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final hasPhone = data.customerPhone.trim().isNotEmpty;

    return Container(
      padding: SkSpacing.paddingMd,
      decoration: BoxDecoration(
        color: SkColors.surface,
        borderRadius: SkRadius.borderLg,
        border: Border.all(color: SkColors.outlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                data.orderId,
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: SkColors.primary,
                    ),
              ),
              OrderPriorityChip(priority: data.priority),
            ],
          ),
          const SizedBox(height: SkSpacing.xs),
          Text(
            data.title,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
          ),
          const SizedBox(height: SkSpacing.sm),
          const Divider(height: 1, color: SkColors.outlineVariant),
          const SizedBox(height: SkSpacing.sm),

          // Customer Name
          Row(
            children: [
              const Icon(Icons.person_rounded, size: 16, color: SkColors.primary),
              const SizedBox(width: SkSpacing.xs),
              Expanded(
                child: Text(
                  data.customerName,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                        color: SkColors.onSurface,
                      ),
                ),
              ),
            ],
          ),
          const SizedBox(height: SkSpacing.xs),

          // Customer Phone & Call Button
          if (hasPhone) ...[
            Row(
              children: [
                const Icon(Icons.phone_rounded, size: 16, color: SkColors.success),
                const SizedBox(width: SkSpacing.xs),
                Expanded(
                  child: Text(
                    data.customerPhone,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: SkColors.onSurface,
                          fontWeight: FontWeight.w500,
                        ),
                  ),
                ),
                InkWell(
                  onTap: () => _makePhoneCall(context, data.customerPhone),
                  borderRadius: BorderRadius.circular(20),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: SkColors.success.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: SkColors.success.withValues(alpha: 0.4)),
                    ),
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.call_rounded, size: 15, color: SkColors.success),
                        SizedBox(width: 4),
                        Text(
                          'Call',
                          style: TextStyle(
                            color: SkColors.success,
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: SkSpacing.xs),
          ],

          // Full Customer Location (No truncation)
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Padding(
                padding: EdgeInsets.only(top: 2),
                child: Icon(Icons.location_on_rounded, size: 16, color: SkColors.onSurfaceVariant),
              ),
              const SizedBox(width: SkSpacing.xs),
              Expanded(
                child: Text(
                  data.location,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: SkColors.onSurfaceVariant,
                        height: 1.35,
                      ),
                ),
              ),
            ],
          ),

          // Sub-Technician Notification Banner
          if (data.isSubTechnician) ...[
            const SizedBox(height: SkSpacing.md),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xFF3B82F6).withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: const Color(0xFF3B82F6).withValues(alpha: 0.3)),
              ),
              child: Row(
                children: [
                  const Icon(Icons.info_outline_rounded, color: Color(0xFF3B82F6), size: 20),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Assigned as Sub-Technician',
                          style: TextStyle(
                            color: Color(0xFF3B82F6),
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          data.reportStatus.isNotEmpty
                              ? 'Main Tech (${data.mainTechnicianName}) has submitted report: ${data.reportStatus}'
                              : 'Main Tech (${data.mainTechnicianName}) will submit the daily work report. Once submitted, it will appear here automatically.',
                          style: TextStyle(
                            color: Colors.white.withValues(alpha: 0.8),
                            fontSize: 11,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}
