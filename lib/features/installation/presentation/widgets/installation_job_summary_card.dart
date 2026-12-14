import 'package:flutter/material.dart';
import '../../../../core/theme/sk_colors.dart';
import '../../../../core/theme/sk_spacing.dart';
import '../../../../core/widgets/sk_glass_card.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/entities/installation_data.dart';

class InstallationJobSummaryCard extends StatelessWidget {
  final InstallationJobSummary summary;

  const InstallationJobSummaryCard({
    super.key,
    required this.summary,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return SkGlassCard(
      padding: SkSpacing.paddingMd,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.receipt_long_rounded, color: SkColors.primary),
              const SizedBox(width: SkSpacing.xs),
              Expanded(
                child: Text(
                  summary.title,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: SkColors.primary,
                      ),
                ),
              ),
            ],
          ),
          const SizedBox(height: SkSpacing.sm),
          Divider(height: 1, color: SkColors.outlineVariant.withValues(alpha: 0.6)),
          const SizedBox(height: SkSpacing.sm),
          _buildSummaryRow(
            context,
            icon: Icons.person_rounded,
            label: l10n.customerNameLabel,
            value: summary.customerName.isNotEmpty ? summary.customerName : 'Customer',
          ),
          if (summary.phone.isNotEmpty) ...[
            const SizedBox(height: SkSpacing.xs),
            _buildSummaryRow(
              context,
              icon: Icons.phone_rounded,
              label: 'Phone Number',
              value: summary.phone,
            ),
          ],
          const SizedBox(height: SkSpacing.xs),
          _buildSummaryRow(
            context,
            icon: Icons.location_on_outlined,
            label: l10n.locationLabel,
            value: summary.location.isNotEmpty ? summary.location : 'Service Location',
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryRow(
    BuildContext context, {
    required IconData icon,
    required String label,
    required String value,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 16, color: SkColors.onSurfaceVariant),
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
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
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
