import 'package:flutter/material.dart';
import '../../../../core/theme/sk_colors.dart';
import '../../../../core/theme/sk_radius.dart';
import '../../../../core/theme/sk_spacing.dart';
import '../../../../core/widgets/sk_glass_card.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/entities/installation_data.dart';

class MaterialsUsedCard extends StatelessWidget {
  final List<MaterialUsedItem> materials;
  final Function(String materialId, bool isUsed) onToggleUsed;

  const MaterialsUsedCard({
    super.key,
    required this.materials,
    required this.onToggleUsed,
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
              const Icon(Icons.inventory_2_outlined, color: SkColors.tertiary),
              const SizedBox(width: SkSpacing.xs),
              Text(
                l10n.materialsUsedTitle,
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: SkColors.primary,
                    ),
              ),
            ],
          ),
          const SizedBox(height: SkSpacing.sm),
          Divider(height: 1, color: SkColors.outlineVariant.withValues(alpha: 0.6)),
          const SizedBox(height: SkSpacing.sm),
          ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: materials.length,
            separatorBuilder: (context, index) => Divider(height: 1, color: SkColors.outlineVariant.withValues(alpha: 0.5)),
            itemBuilder: (context, index) {
              final mat = materials[index];

              return InkWell(
                onTap: () => onToggleUsed(mat.id, !mat.isUsed),
                borderRadius: SkRadius.borderSm,
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8.0),
                  child: Row(
                    children: [
                      Checkbox(
                        value: mat.isUsed,
                        onChanged: (val) => onToggleUsed(mat.id, val ?? false),
                        activeColor: SkColors.success,
                      ),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              mat.name,
                              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                    fontWeight: FontWeight.w600,
                                    color: SkColors.onSurface,
                                    decoration: mat.isUsed ? TextDecoration.lineThrough : null,
                                  ),
                            ),
                            Text(
                              'Required Qty: ${mat.requiredQuantity}',
                              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                                    color: SkColors.onSurfaceVariant,
                                  ),
                            ),
                          ],
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: mat.isUsed ? SkColors.success.withValues(alpha: 0.15) : SkColors.surfaceVariant.withValues(alpha: 0.6),
                          borderRadius: SkRadius.borderSm,
                          border: Border.all(
                            color: mat.isUsed ? SkColors.success.withValues(alpha: 0.4) : SkColors.outlineVariant,
                          ),
                        ),
                        child: Text(
                          mat.isUsed ? l10n.materialUsedMark : l10n.statusPending,
                          style: Theme.of(context).textTheme.labelSmall?.copyWith(
                                color: mat.isUsed ? SkColors.success : SkColors.onSurfaceVariant,
                                fontWeight: mat.isUsed ? FontWeight.bold : FontWeight.normal,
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
}
