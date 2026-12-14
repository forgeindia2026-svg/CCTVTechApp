import 'package:flutter/material.dart';
import '../../../../core/theme/sk_colors.dart';
import '../../../../core/theme/sk_radius.dart';
import '../../../../core/theme/sk_spacing.dart';
import '../../../../core/widgets/sk_glass_card.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/entities/inspection_data.dart';

class SiteInfoCard extends StatelessWidget {
  final SiteInfo siteInfo;

  const SiteInfoCard({
    super.key,
    required this.siteInfo,
  });

  Color _getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'passed':
        return SkColors.success;
      case 'requires attention':
        return SkColors.error;
      case 'in progress':
      default:
        return SkColors.info;
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final statusColor = _getStatusColor(siteInfo.inspectionStatus);

    return SkGlassCard(
      padding: SkSpacing.paddingMd,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                l10n.siteInfoTitle,
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: SkColors.primary,
                    ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: statusColor.withValues(alpha: 0.15),
                  borderRadius: SkRadius.borderSm,
                  border: Border.all(color: statusColor.withValues(alpha: 0.35)),
                ),
                child: Text(
                  siteInfo.inspectionStatus,
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        color: statusColor,
                        fontWeight: FontWeight.bold,
                      ),
                ),
              ),
            ],
          ),
          const SizedBox(height: SkSpacing.sm),
          Divider(height: 1, color: SkColors.outlineVariant.withValues(alpha: 0.6)),
          const SizedBox(height: SkSpacing.sm),
          _buildInfoRow(
            context,
            icon: Icons.business_rounded,
            label: l10n.customerNameLabel,
            value: siteInfo.customerName,
          ),
          const SizedBox(height: SkSpacing.xs),
          _buildInfoRow(
            context,
            icon: Icons.build_outlined,
            label: l10n.installationTypeLabel,
            value: siteInfo.installationType,
          ),
          const SizedBox(height: SkSpacing.xs),
          _buildInfoRow(
            context,
            icon: Icons.location_on_outlined,
            label: l10n.siteAddressLabel,
            value: siteInfo.siteAddress,
          ),
        ],
      ),
    );
  }

  Widget _buildInfoRow(
    BuildContext context, {
    required IconData icon,
    required String label,
    required String value,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 18, color: SkColors.onSurfaceVariant),
        const SizedBox(width: SkSpacing.xs),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                      color: SkColors.onSurfaceVariant,
                    ),
              ),
              Text(
                value,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                      color: SkColors.onSurface,
                    ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
