import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../../../core/routes/app_routes.dart';
import '../../../../core/theme/sk_colors.dart';
import '../../../../core/theme/sk_radius.dart';
import '../../../../core/theme/sk_spacing.dart';
import '../../../../core/widgets/sk_glass_card.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/entities/completion_data.dart';

class CompletionSuccessScreen extends StatelessWidget {
  final CompletionData completionData;

  const CompletionSuccessScreen({
    super.key,
    required this.completionData,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final timestamp = completionData.submissionTimestamp ?? DateTime.now();
    final formattedTime = DateFormat('yyyy-MM-dd HH:mm:ss').format(timestamp);

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: SkSpacing.paddingLg,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  width: 90,
                  height: 90,
                  decoration: BoxDecoration(
                    color: SkColors.success.withValues(alpha: 0.15),
                    shape: BoxShape.circle,
                    border: Border.all(color: SkColors.success.withValues(alpha: 0.3), width: 2),
                  ),
                  child: const Icon(
                    Icons.check_circle_rounded,
                    size: 54,
                    color: SkColors.success,
                  ),
                ),
                const SizedBox(height: SkSpacing.md),
                Text(
                  l10n.submissionSuccessTitle,
                  style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: SkColors.onSurface,
                      ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: SkSpacing.xs),
                Text(
                  l10n.submissionSuccessMessage,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: SkColors.onSurfaceVariant,
                      ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: SkSpacing.lg),
                SkGlassCard(
                  padding: SkSpacing.paddingMd,
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            l10n.orderIdLabel,
                            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                  color: SkColors.onSurfaceVariant,
                                ),
                          ),
                          Text(
                            completionData.orderId,
                            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                  fontWeight: FontWeight.bold,
                                  color: SkColors.primary,
                                ),
                          ),
                        ],
                      ),
                      const SizedBox(height: SkSpacing.xs),
                      Divider(height: 1, color: SkColors.outlineVariant.withValues(alpha: 0.4)),
                      const SizedBox(height: SkSpacing.xs),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            l10n.completionHeaderStatus,
                            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                  color: SkColors.onSurfaceVariant,
                                ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                            decoration: BoxDecoration(
                              color: SkColors.warning.withValues(alpha: 0.15),
                              borderRadius: SkRadius.borderSm,
                              border: Border.all(color: SkColors.warning.withValues(alpha: 0.35)),
                            ),
                            child: Text(
                              completionData.summary.status,
                              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                                    color: SkColors.warning,
                                    fontWeight: FontWeight.bold,
                                  ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: SkSpacing.xs),
                      Divider(height: 1, color: SkColors.outlineVariant.withValues(alpha: 0.4)),
                      const SizedBox(height: SkSpacing.xs),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            l10n.submissionTimestampLabel,
                            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                  color: SkColors.onSurfaceVariant,
                                ),
                          ),
                          Text(
                            formattedTime,
                            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                  fontWeight: FontWeight.w600,
                                  color: SkColors.onSurface,
                                ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: SkSpacing.xl),
                SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: SkColors.primary,
                      foregroundColor: Colors.white,
                      shape: const RoundedRectangleBorder(borderRadius: SkRadius.borderSm),
                    ),
                    onPressed: () => context.go(AppRoutes.home),
                    icon: const Icon(Icons.dashboard_rounded),
                    label: Text(
                      l10n.backToWorkButton,
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ),
                ),
                const SizedBox(height: SkSpacing.sm),
                SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                      foregroundColor: SkColors.primary,
                      side: const BorderSide(color: SkColors.primary),
                      shape: const RoundedRectangleBorder(borderRadius: SkRadius.borderSm),
                    ),
                    onPressed: () => context.go(AppRoutes.home),
                    icon: const Icon(Icons.home_outlined),
                    label: Text(
                      l10n.navHome,
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
