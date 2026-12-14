import 'package:flutter/material.dart';
import '../../../../core/theme/sk_colors.dart';
import '../../../../core/theme/sk_spacing.dart';
import '../../../../core/widgets/sk_glass_card.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/entities/inspection_data.dart';

class MaterialsCheckCard extends StatelessWidget {
  final List<MaterialItem> materials;
  final Function(String materialId, MaterialStatus status) onStatusChanged;

  const MaterialsCheckCard({
    super.key,
    required this.materials,
    required this.onStatusChanged,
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
                l10n.materialsCheckTitle,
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
              final isAvailable = mat.status == MaterialStatus.available;

              return Padding(
                padding: const EdgeInsets.symmetric(vertical: 8.0),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            mat.name,
                            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                  fontWeight: FontWeight.w600,
                                  color: SkColors.onSurface,
                                ),
                          ),
                          Text(
                            'Qty: ${mat.quantity}',
                            style: Theme.of(context).textTheme.labelSmall?.copyWith(
                                  color: SkColors.onSurfaceVariant,
                                ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: SkSpacing.xs),
                    ChoiceChip(
                      selected: isAvailable,
                      label: Text(l10n.statusAvailable),
                      selectedColor: SkColors.success,
                      backgroundColor: SkColors.surfaceVariant.withValues(alpha: 0.6),
                      labelStyle: TextStyle(
                        color: isAvailable ? Colors.white : SkColors.onSurfaceVariant,
                        fontSize: 12,
                        fontWeight: isAvailable ? FontWeight.bold : FontWeight.normal,
                      ),
                      onSelected: (_) => onStatusChanged(mat.id, MaterialStatus.available),
                    ),
                    const SizedBox(width: 4),
                    ChoiceChip(
                      selected: !isAvailable,
                      label: Text(l10n.statusMissing),
                      selectedColor: SkColors.error,
                      backgroundColor: SkColors.surfaceVariant.withValues(alpha: 0.6),
                      labelStyle: TextStyle(
                        color: !isAvailable ? Colors.white : SkColors.onSurfaceVariant,
                        fontSize: 12,
                        fontWeight: !isAvailable ? FontWeight.bold : FontWeight.normal,
                      ),
                      onSelected: (_) => onStatusChanged(mat.id, MaterialStatus.missing),
                    ),
                  ],
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}
