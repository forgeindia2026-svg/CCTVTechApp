import 'package:flutter/material.dart';
import '../../../../core/theme/sk_colors.dart';
import '../../../../core/theme/sk_radius.dart';
import '../../../../core/theme/sk_spacing.dart';
import '../../../../core/widgets/sk_glass_card.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/entities/installation_data.dart';

class InstallationProgressCard extends StatelessWidget {
  final InstallationData data;

  const InstallationProgressCard({
    super.key,
    required this.data,
  });

  String _getStageName(BuildContext context, InstallationStage stage) {
    final l10n = AppLocalizations.of(context);
    switch (stage) {
      case InstallationStage.inspection:
        return l10n.stageInspection;
      case InstallationStage.preparation:
        return l10n.stagePreparation;
      case InstallationStage.installation:
        return l10n.stageInstallation;
      case InstallationStage.configuration:
        return l10n.stageConfiguration;
      case InstallationStage.testing:
        return l10n.stageTesting;
      case InstallationStage.readyForCompletion:
        return l10n.stageReadyForCompletion;
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final progressPct = (data.progressPercentage * 100).toInt();
    final currentStage = data.computedStage;
    final stageName = _getStageName(context, currentStage);

    final stages = [
      InstallationStage.inspection,
      InstallationStage.preparation,
      InstallationStage.installation,
      InstallationStage.configuration,
      InstallationStage.testing,
      InstallationStage.readyForCompletion,
    ];

    return SkGlassCard(
      padding: SkSpacing.paddingMd,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  const Icon(Icons.speed_rounded, color: SkColors.success),
                  const SizedBox(width: SkSpacing.xs),
                  Text(
                    l10n.installationProgressTitle,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: SkColors.primary,
                        ),
                  ),
                ],
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: SkColors.success.withValues(alpha: 0.15),
                  borderRadius: SkRadius.borderSm,
                  border: Border.all(color: SkColors.success.withValues(alpha: 0.35)),
                ),
                child: Text(
                  '$progressPct% ${l10n.overallProgress}',
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        color: SkColors.success,
                        fontWeight: FontWeight.bold,
                      ),
                ),
              ),
            ],
          ),
          const SizedBox(height: SkSpacing.xs),

          // Current Stage Badge & Task Count
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '${l10n.currentStageLabel}: $stageName',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      fontWeight: FontWeight.w600,
                      color: SkColors.onSurface,
                    ),
              ),
              Text(
                '${data.completedTasksCount}/${data.totalTasksCount} Tasks Completed',
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                      color: SkColors.onSurfaceVariant,
                    ),
              ),
            ],
          ),
          const SizedBox(height: SkSpacing.sm),

          // Linear Progress Bar with subtle green accent
          ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: LinearProgressIndicator(
              value: data.progressPercentage,
              minHeight: 10,
              backgroundColor: SkColors.surfaceVariant.withValues(alpha: 0.8),
              valueColor: const AlwaysStoppedAnimation<Color>(SkColors.success),
            ),
          ),
          const SizedBox(height: SkSpacing.md),

          // Horizontal Stage Indicator Stepper
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: stages.map((stg) {
                final isCurrent = stg == currentStage;
                final isPassed = stages.indexOf(stg) < stages.indexOf(currentStage);

                return Container(
                  margin: const EdgeInsets.only(right: 6),
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: isCurrent
                        ? SkColors.success.withValues(alpha: 0.2)
                        : isPassed
                            ? SkColors.primary.withValues(alpha: 0.1)
                            : SkColors.surfaceVariant.withValues(alpha: 0.4),
                    borderRadius: SkRadius.borderSm,
                    border: Border.all(
                      color: isCurrent
                          ? SkColors.success
                          : isPassed
                              ? SkColors.primary.withValues(alpha: 0.4)
                              : Colors.transparent,
                    ),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        isPassed ? Icons.check_circle_rounded : (isCurrent ? Icons.play_circle_fill_rounded : Icons.radio_button_unchecked_rounded),
                        size: 14,
                        color: isCurrent ? SkColors.success : (isPassed ? SkColors.primary : SkColors.onSurfaceVariant),
                      ),
                      const SizedBox(width: 4),
                      Text(
                        _getStageName(context, stg),
                        style: Theme.of(context).textTheme.labelSmall?.copyWith(
                              fontSize: 10,
                              fontWeight: isCurrent ? FontWeight.bold : FontWeight.normal,
                              color: isCurrent ? SkColors.success : SkColors.onSurface,
                            ),
                      ),
                    ],
                  ),
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }
}
