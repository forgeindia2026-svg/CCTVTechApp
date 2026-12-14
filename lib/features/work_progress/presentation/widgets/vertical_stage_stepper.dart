import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/routes/app_routes.dart';
import '../../../../core/theme/sk_colors.dart';
import '../../../../core/theme/sk_radius.dart';
import '../../../../core/theme/sk_spacing.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/entities/work_progress_data.dart';

class VerticalStageStepper extends StatelessWidget {
  final InstallationStage currentStage;
  final String? orderId;
  final VoidCallback? onReturn;

  const VerticalStageStepper({
    super.key,
    required this.currentStage,
    this.orderId,
    this.onReturn,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    final stages = [
      _StageInfo('Before Installation', InstallationStage.beforeInstallation, AppRoutes.beforePhotos),
      _StageInfo('After Installation', InstallationStage.afterInstallation, AppRoutes.afterPhotos),
      _StageInfo('Work Status', InstallationStage.workStatus, AppRoutes.workStatus),
    ];

    final currentIdx = _getStageIndex(currentStage);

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
                l10n.installationStagesTitle,
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
              ),
              Text(
                'Tap stage to open',
                style: TextStyle(
                  color: SkColors.primary.withValues(alpha: 0.8),
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const SizedBox(height: SkSpacing.md),
          ListView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: stages.length,
            itemBuilder: (context, index) {
              final stage = stages[index];
              final isPassed = index < currentIdx;
              final isCurrent = index == currentIdx;
              final isLast = index == stages.length - 1;

              return InkWell(
                onTap: () async {
                  await context.push(stage.route, extra: orderId ?? '#ORD-88241');
                  onReturn?.call();
                },
                borderRadius: BorderRadius.circular(8),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 4),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Column(
                        children: [
                          Container(
                            width: 28,
                            height: 28,
                            decoration: BoxDecoration(
                              color: isPassed
                                  ? SkColors.success
                                  : isCurrent
                                      ? SkColors.primary
                                      : SkColors.surface,
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: isPassed
                                    ? SkColors.success
                                    : isCurrent
                                        ? SkColors.primary
                                        : SkColors.outline,
                                width: 2,
                              ),
                            ),
                            child: Center(
                              child: isPassed
                                  ? const Icon(Icons.check, size: 16, color: SkColors.onPrimary)
                                  : Text(
                                      '${index + 1}',
                                      style: TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.bold,
                                        color: isCurrent ? SkColors.onPrimary : SkColors.onSurfaceVariant,
                                      ),
                                    ),
                            ),
                          ),
                          if (!isLast)
                            Container(
                              width: 2,
                              height: 32,
                              color: isPassed ? SkColors.success : SkColors.outlineVariant,
                            ),
                        ],
                      ),
                      const SizedBox(width: SkSpacing.md),
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.only(top: 4),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                stage.title,
                                style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                                      fontWeight: isCurrent ? FontWeight.bold : FontWeight.normal,
                                      color: isCurrent
                                          ? SkColors.primary
                                          : isPassed
                                              ? SkColors.onSurface
                                              : SkColors.onSurfaceVariant,
                                    ),
                              ),
                              Row(
                                children: [
                                  if (isCurrent)
                                    Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                      decoration: BoxDecoration(
                                        color: SkColors.primary.withValues(alpha: 0.15),
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                      child: const Text(
                                        'Active',
                                        style: TextStyle(
                                          color: SkColors.primary,
                                          fontSize: 10,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ),
                                  const SizedBox(width: 4),
                                  const Icon(
                                    Icons.chevron_right_rounded,
                                    color: SkColors.onSurfaceVariant,
                                    size: 20,
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  int _getStageIndex(InstallationStage stage) {
    switch (stage) {
      case InstallationStage.beforeInstallation:
        return 0;
      case InstallationStage.installation:
      case InstallationStage.afterInstallation:
      case InstallationStage.testing:
        return 1;
      case InstallationStage.workStatus:
      case InstallationStage.completion:
      case InstallationStage.inspection:
        return 2;
    }
  }
}

class _StageInfo {
  final String title;
  final InstallationStage stage;
  final String route;

  const _StageInfo(this.title, this.stage, this.route);
}
