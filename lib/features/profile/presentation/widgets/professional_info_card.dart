import 'package:flutter/material.dart';
import '../../../../core/theme/sk_colors.dart';
import '../../../../core/theme/sk_radius.dart';
import '../../../../core/theme/sk_spacing.dart';
import '../../../../core/widgets/sk_glass_card.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/entities/technician_profile.dart';

class ProfessionalInfoCard extends StatelessWidget {
  final ProfessionalInfo info;

  const ProfessionalInfoCard({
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
              const Icon(Icons.work_outline_rounded, color: SkColors.primary),
              const SizedBox(width: SkSpacing.xs),
              Text(
                l10n.professionalInfoSection,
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
          _buildTextMetric(
            context,
            label: l10n.experienceLabel,
            value: info.experience,
            icon: Icons.history_edu_rounded,
          ),
          const SizedBox(height: SkSpacing.xs),
          _buildTextMetric(
            context,
            label: l10n.workloadStatusLabel,
            value: info.currentWorkloadStatus,
            icon: Icons.work_history_outlined,
          ),
          const SizedBox(height: SkSpacing.md),
          Text(
            l10n.skillsLabel,
            style: Theme.of(context).textTheme.labelMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                  color: SkColors.onSurfaceVariant,
                ),
          ),
          const SizedBox(height: 6),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: info.skills.map((skill) {
              return Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  color: SkColors.primary.withValues(alpha: 0.08),
                  borderRadius: SkRadius.borderSm,
                  border: Border.all(color: SkColors.primary.withValues(alpha: 0.25)),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.build_rounded, size: 12, color: SkColors.primary),
                    const SizedBox(width: 6),
                    Text(
                      skill,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: SkColors.primary,
                          ),
                    ),
                  ],
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: SkSpacing.md),
          Text(
            l10n.certificationsLabel,
            style: Theme.of(context).textTheme.labelMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                  color: SkColors.onSurfaceVariant,
                ),
          ),
          const SizedBox(height: 6),
          Column(
            children: info.certifications.map((cert) {
              return Padding(
                padding: const EdgeInsets.symmetric(vertical: 3),
                child: Row(
                  children: [
                    const Icon(Icons.verified_rounded, size: 14, color: SkColors.success),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        cert,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              fontWeight: FontWeight.w600,
                              color: SkColors.onSurface,
                            ),
                      ),
                    ),
                  ],
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  Widget _buildTextMetric(
    BuildContext context, {
    required String label,
    required String value,
    required IconData icon,
  }) {
    return Row(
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
                  fontWeight: FontWeight.bold,
                  color: SkColors.onSurface,
                ),
          ),
        ),
      ],
    );
  }
}
