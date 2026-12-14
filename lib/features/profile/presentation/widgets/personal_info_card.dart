import 'package:flutter/material.dart';
import '../../../../core/theme/sk_colors.dart';
import '../../../../core/theme/sk_spacing.dart';
import '../../../../core/widgets/sk_glass_card.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/entities/technician_profile.dart';

class PersonalInfoCard extends StatelessWidget {
  final PersonalInfo info;

  const PersonalInfoCard({
    super.key,
    required this.info,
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
              const Icon(Icons.person_outline_rounded, color: SkColors.primary),
              const SizedBox(width: SkSpacing.xs),
              Text(
                l10n.personalInfoSection,
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: SkColors.primary,
                    ),
              ),
            ],
          ),
          const SizedBox(height: SkSpacing.sm),
          Divider(height: 1, color: SkColors.outlineVariant.withValues(alpha: 0.5)),
          const SizedBox(height: SkSpacing.sm),
          _buildInfoRow(
            context,
            icon: Icons.badge_outlined,
            label: 'Technician Name',
            value: info.fullName,
          ),
          const SizedBox(height: SkSpacing.xs),
          _buildInfoRow(
            context,
            icon: Icons.tag_rounded,
            label: 'Technician ID',
            value: info.id,
          ),
          const SizedBox(height: SkSpacing.xs),
          _buildInfoRow(
            context,
            icon: Icons.email_outlined,
            label: 'Email',
            value: info.email,
          ),
          const SizedBox(height: SkSpacing.xs),
          _buildInfoRow(
            context,
            icon: Icons.phone_outlined,
            label: 'Phone',
            value: info.phone,
          ),
          const SizedBox(height: SkSpacing.xs),
          _buildInfoRow(
            context,
            icon: Icons.map_outlined,
            label: l10n.assignedServiceAreaLabel,
            value: info.assignedServiceArea,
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
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 16, color: SkColors.onSurfaceVariant),
          const SizedBox(width: SkSpacing.xs),
          Text(
            '$label: ',
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: SkColors.onSurfaceVariant,
                ),
          ),
          Expanded(
            child: Text(
              value,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    fontWeight: FontWeight.w600,
                    color: SkColors.onSurface,
                  ),
            ),
          ),
        ],
      ),
    );
  }
}
