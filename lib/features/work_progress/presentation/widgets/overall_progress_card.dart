import 'package:flutter/material.dart';
import '../../../../core/theme/sk_colors.dart';
import '../../../../core/theme/sk_radius.dart';
import '../../../../core/theme/sk_spacing.dart';
import '../../domain/entities/work_progress_data.dart';

class OverallProgressCard extends StatelessWidget {
  final WorkProgressData data;

  const OverallProgressCard({super.key, required this.data});

  @override
  Widget build(BuildContext context) {
    final percentInt = (data.overallProgress * 100).toInt();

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
                'Overall Progress',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
              ),
              Text(
                '$percentInt%',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: SkColors.primary,
                    ),
              ),
            ],
          ),
          const SizedBox(height: SkSpacing.sm),
          LinearProgressIndicator(
            value: data.overallProgress,
            minHeight: 10,
            borderRadius: SkRadius.borderSm,
            backgroundColor: SkColors.surfaceVariant,
            color: SkColors.primary,
          ),
          const SizedBox(height: SkSpacing.sm),
          Text(
            'Stage: ${_getStageLabel(data.currentStage)}',
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  fontWeight: FontWeight.w600,
                  color: SkColors.tertiary,
                ),
          ),
        ],
      ),
    );
  }

  String _getStageLabel(InstallationStage stage) {
    switch (stage) {
      case InstallationStage.beforeInstallation:
        return 'Before Installation';
      case InstallationStage.installation:
        return 'Installation Work';
      case InstallationStage.afterInstallation:
      case InstallationStage.testing:
        return 'After Installation';
      case InstallationStage.workStatus:
      case InstallationStage.completion:
      case InstallationStage.inspection:
        return 'Work Status';
    }
  }
}
