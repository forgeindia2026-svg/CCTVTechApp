import 'package:flutter/material.dart';
import '../../../../core/theme/sk_colors.dart';
import '../../../../core/theme/sk_radius.dart';
import '../../../../core/theme/sk_spacing.dart';
import '../../../../core/widgets/sk_glass_card.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/entities/installation_data.dart';

class WorkTimerCard extends StatelessWidget {
  final WorkTimerData timerData;
  final VoidCallback onStart;
  final VoidCallback onPause;
  final VoidCallback onResume;

  const WorkTimerCard({
    super.key,
    required this.timerData,
    required this.onStart,
    required this.onPause,
    required this.onResume,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final isRunning = timerData.status == WorkTimerStatus.running;
    final isPaused = timerData.status == WorkTimerStatus.paused;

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
                  const Icon(Icons.timer_outlined, color: SkColors.tertiary),
                  const SizedBox(width: SkSpacing.xs),
                  Text(
                    l10n.workTimerTitle,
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
                  color: isRunning
                      ? SkColors.success.withValues(alpha: 0.15)
                      : isPaused
                          ? SkColors.warning.withValues(alpha: 0.15)
                          : SkColors.secondaryContainer,
                  borderRadius: SkRadius.borderSm,
                  border: Border.all(
                    color: isRunning
                        ? SkColors.success.withValues(alpha: 0.4)
                        : isPaused
                            ? SkColors.warning.withValues(alpha: 0.4)
                            : SkColors.outlineVariant,
                  ),
                ),
                child: Text(
                  isRunning
                      ? l10n.kpiInProgress
                      : isPaused
                          ? l10n.statusPaused
                          : l10n.statusNotStarted,
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        color: isRunning
                            ? SkColors.success
                            : isPaused
                                ? SkColors.warning
                                : SkColors.onSurfaceVariant,
                        fontWeight: FontWeight.bold,
                      ),
                ),
              ),
            ],
          ),
          const SizedBox(height: SkSpacing.sm),
          Divider(height: 1, color: SkColors.outlineVariant.withValues(alpha: 0.6)),
          const SizedBox(height: SkSpacing.md),

          // Digital Timer Display
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              if (timerData.startTime.isNotEmpty)
                Column(
                  children: [
                    Text(
                      l10n.startTime,
                      style: Theme.of(context).textTheme.labelSmall?.copyWith(
                            color: SkColors.onSurfaceVariant,
                          ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      timerData.startTime,
                      style: Theme.of(context).textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.bold,
                            color: SkColors.onSurface,
                          ),
                    ),
                  ],
                ),
              Column(
                children: [
                  Text(
                    'Time Spent on this Job',
                    style: Theme.of(context).textTheme.labelSmall?.copyWith(
                          color: SkColors.onSurfaceVariant,
                          fontWeight: FontWeight.w600,
                        ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    timerData.formattedElapsedTime,
                    style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: isRunning ? SkColors.success : SkColors.primary,
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: SkSpacing.md),

          // Timer Actions (Start / Pause / Resume)
          Row(
            children: [
              if (timerData.status == WorkTimerStatus.notStarted)
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: onStart,
                    icon: const Icon(Icons.play_arrow_rounded, color: Colors.white),
                    label: Text(l10n.actionStartWork),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: SkColors.success,
                      foregroundColor: Colors.white,
                    ),
                  ),
                ),
              if (isRunning)
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: onPause,
                    icon: const Icon(Icons.pause_rounded, color: Colors.white),
                    label: Text(l10n.actionPauseWork),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: SkColors.warning,
                      foregroundColor: Colors.white,
                    ),
                  ),
                ),
              if (isPaused)
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: onResume,
                    icon: const Icon(Icons.play_arrow_rounded, color: Colors.white),
                    label: Text(l10n.actionResumeWork),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: SkColors.success,
                      foregroundColor: Colors.white,
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
