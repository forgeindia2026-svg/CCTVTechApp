import 'package:flutter/material.dart';
import '../../../../core/theme/sk_colors.dart';
import '../../../../core/theme/sk_radius.dart';
import '../../../../core/theme/sk_spacing.dart';
import '../../../../core/widgets/sk_glass_card.dart';
import '../../../../l10n/app_localizations.dart';

class CompletionHeader extends StatelessWidget {
  final String orderId;
  final String status;
  final VoidCallback onBackTap;

  const CompletionHeader({
    super.key,
    required this.orderId,
    required this.status,
    required this.onBackTap,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final isPendingVerification = status == 'Pending Verification' || status == l10n.statusPendingVerification;

    return SkGlassCard(
      padding: const EdgeInsets.symmetric(
        horizontal: SkSpacing.md,
        vertical: SkSpacing.sm,
      ),
      child: Row(
        children: [
          IconButton(
            onPressed: onBackTap,
            icon: const Icon(Icons.arrow_back_rounded, color: SkColors.primary),
            tooltip: 'Back',
          ),
          const SizedBox(width: SkSpacing.xs),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.completeInstallationTitle,
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: SkColors.onSurface,
                      ),
                ),
                const SizedBox(height: 2),
                Text(
                  orderId,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: SkColors.primary,
                        fontWeight: FontWeight.w600,
                      ),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: isPendingVerification
                  ? SkColors.warning.withValues(alpha: 0.15)
                  : SkColors.success.withValues(alpha: 0.15),
              borderRadius: SkRadius.borderSm,
              border: Border.all(
                color: isPendingVerification
                    ? SkColors.warning.withValues(alpha: 0.4)
                    : SkColors.success.withValues(alpha: 0.4),
              ),
            ),
            child: Text(
              status,
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    color: isPendingVerification ? SkColors.warning : SkColors.success,
                    fontWeight: FontWeight.bold,
                  ),
            ),
          ),
        ],
      ),
    );
  }
}
