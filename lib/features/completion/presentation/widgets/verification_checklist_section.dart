import 'package:flutter/material.dart';
import '../../../../core/theme/sk_colors.dart';
import '../../../../core/theme/sk_radius.dart';
import '../../../../core/theme/sk_spacing.dart';
import '../../../../core/widgets/sk_glass_card.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/entities/verification_checklist_item.dart';

class VerificationChecklistSection extends StatelessWidget {
  final List<VerificationChecklistItem> items;
  final Function(String itemId, bool isCompleted) onItemToggled;
  final bool readOnly;

  const VerificationChecklistSection({
    super.key,
    required this.items,
    required this.onItemToggled,
    this.readOnly = false,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final completedCount = items.where((i) => i.isCompleted).length;

    return SkGlassCard(
      padding: SkSpacing.paddingMd,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.fact_check_outlined, color: SkColors.primary),
              const SizedBox(width: SkSpacing.xs),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.verificationChecklistTitle,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                            color: SkColors.primary,
                          ),
                    ),
                    Text(
                      l10n.verificationChecklistSubtitle,
                      style: Theme.of(context).textTheme.labelSmall?.copyWith(
                            color: SkColors.onSurfaceVariant,
                          ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: completedCount == items.length
                      ? SkColors.success.withValues(alpha: 0.15)
                      : SkColors.warning.withValues(alpha: 0.15),
                  borderRadius: SkRadius.borderSm,
                ),
                child: Text(
                  '$completedCount / ${items.length}',
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        color: completedCount == items.length ? SkColors.success : SkColors.warning,
                        fontWeight: FontWeight.bold,
                      ),
                ),
              ),
            ],
          ),
          const SizedBox(height: SkSpacing.sm),
          Divider(height: 1, color: SkColors.outlineVariant.withValues(alpha: 0.5)),
          const SizedBox(height: SkSpacing.xs),
          ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: items.length,
            separatorBuilder: (context, index) => const Divider(
              height: 1,
              indent: 12,
              endIndent: 12,
              color: SkColors.outlineVariant,
            ),
            itemBuilder: (context, index) {
              final item = items[index];
              return _buildChecklistItem(context, l10n, item);
            },
          ),
        ],
      ),
    );
  }

  Widget _buildChecklistItem(
    BuildContext context,
    AppLocalizations l10n,
    VerificationChecklistItem item,
  ) {
    final localizedTitle = _getLocalizedTitle(l10n, item);
    final localizedDesc = _getLocalizedDesc(l10n, item);

    return InkWell(
      onTap: readOnly ? null : () => onItemToggled(item.id, !item.isCompleted),
      borderRadius: SkRadius.borderSm,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Checkbox(
              value: item.isCompleted,
              onChanged: readOnly ? null : (val) => onItemToggled(item.id, val ?? false),
              activeColor: SkColors.primary,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
            ),
            const SizedBox(width: 4),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          localizedTitle,
                          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                fontWeight: FontWeight.bold,
                                color: item.isCompleted ? SkColors.onSurface : SkColors.onSurfaceVariant,
                              ),
                        ),
                      ),
                      if (item.isRequired)
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(
                            color: SkColors.error.withValues(alpha: 0.1),
                            borderRadius: SkRadius.borderSm,
                          ),
                          child: Text(
                            'Required',
                            style: Theme.of(context).textTheme.labelSmall?.copyWith(
                                  color: SkColors.error,
                                  fontSize: 10,
                                  fontWeight: FontWeight.w600,
                                ),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 2),
                  Text(
                    localizedDesc,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: SkColors.onSurfaceVariant,
                          fontSize: 12,
                        ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: item.isCompleted
                    ? SkColors.success.withValues(alpha: 0.1)
                    : SkColors.surfaceVariant,
                borderRadius: SkRadius.borderSm,
              ),
              child: Text(
                item.isCompleted ? l10n.itemCompleted : l10n.itemNotCompleted,
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                      color: item.isCompleted ? SkColors.success : SkColors.onSurfaceVariant,
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                    ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _getLocalizedTitle(AppLocalizations l10n, VerificationChecklistItem item) {
    switch (item.id) {
      case 'installation_completed':
        return l10n.checklistItemInstallationCompleted;
      case 'equipment_tested':
        return l10n.checklistItemEquipmentTested;
      case 'camera_feeds_verified':
        return l10n.checklistItemCameraFeedsVerified;
      case 'recording_verified':
        return l10n.checklistItemRecordingVerified;
      case 'network_checked':
        return l10n.checklistItemNetworkChecked;
      case 'site_cleaned':
        return l10n.checklistItemSiteCleaned;
      case 'customer_handover_completed':
        return l10n.checklistItemCustomerHandoverCompleted;
      default:
        return item.title;
    }
  }

  String _getLocalizedDesc(AppLocalizations l10n, VerificationChecklistItem item) {
    switch (item.id) {
      case 'installation_completed':
        return l10n.checklistItemInstallationCompletedDesc;
      case 'equipment_tested':
        return l10n.checklistItemEquipmentTestedDesc;
      case 'camera_feeds_verified':
        return l10n.checklistItemCameraFeedsVerifiedDesc;
      case 'recording_verified':
        return l10n.checklistItemRecordingVerifiedDesc;
      case 'network_checked':
        return l10n.checklistItemNetworkCheckedDesc;
      case 'site_cleaned':
        return l10n.checklistItemSiteCleanedDesc;
      case 'customer_handover_completed':
        return l10n.checklistItemCustomerHandoverCompletedDesc;
      default:
        return item.description;
    }
  }
}
