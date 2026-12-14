import 'package:flutter/material.dart';
import '../../../../core/widgets/sk_local_image.dart';
import '../../../../core/theme/sk_colors.dart';
import '../../../../core/theme/sk_radius.dart';
import '../../../../core/theme/sk_spacing.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/entities/after_photos_data.dart';

class AfterPhotoRequirementCard extends StatelessWidget {
  final AfterPhotoRequirement requirement;
  final VoidCallback onCapture;
  final VoidCallback onPickGallery;
  final VoidCallback onDelete;

  const AfterPhotoRequirementCard({
    super.key,
    required this.requirement,
    required this.onCapture,
    required this.onPickGallery,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final hasCaptured = requirement.hasCaptured;

    return Container(
      padding: SkSpacing.paddingSm,
      decoration: BoxDecoration(
        color: SkColors.surface,
        borderRadius: SkRadius.borderLg,
        border: Border.all(
          color: hasCaptured ? SkColors.success : SkColors.outlineVariant,
          width: hasCaptured ? 1.5 : 1.0,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Row(
                  children: [
                    Flexible(
                      child: Text(
                        requirement.title,
                        style: Theme.of(context).textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                      decoration: BoxDecoration(
                        color: requirement.isRequired
                            ? SkColors.primary.withValues(alpha: 0.12)
                            : SkColors.outlineVariant.withValues(alpha: 0.4),
                        borderRadius: BorderRadius.circular(4),
                        border: Border.all(
                          color: requirement.isRequired ? SkColors.primary : SkColors.outlineVariant,
                          width: 0.8,
                        ),
                      ),
                      child: Text(
                        requirement.isRequired ? 'Required' : 'Optional',
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                          color: requirement.isRequired ? SkColors.primary : SkColors.onSurfaceVariant,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              if (hasCaptured)
                const Icon(Icons.check_circle_rounded, color: SkColors.success, size: 20),
            ],
          ),
          const SizedBox(height: SkSpacing.xs),
          Container(
            height: 140,
            width: double.infinity,
            decoration: BoxDecoration(
              color: SkColors.surfaceVariant,
              borderRadius: SkRadius.borderMd,
              border: Border.all(color: SkColors.outlineVariant),
            ),
            child: hasCaptured
                ? ClipRRect(
                    borderRadius: SkRadius.borderMd,
                    child: SkLocalImage(
                      path: requirement.imagePath!,
                      fit: BoxFit.cover,
                      width: double.infinity,
                      height: 140,
                    ),
                  )
                : Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(
                          Icons.add_a_photo_outlined,
                          size: 32,
                          color: SkColors.secondary,
                        ),
                        const SizedBox(height: SkSpacing.xxs),
                        Text(
                          'No photo captured',
                          style: Theme.of(context).textTheme.labelSmall?.copyWith(
                                color: SkColors.onSurfaceVariant,
                              ),
                        ),
                      ],
                    ),
                  ),
          ),
          const SizedBox(height: SkSpacing.xs),
          Row(
            children: [
              if (!hasCaptured) ...[
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: onCapture,
                    icon: const Icon(Icons.camera_alt_outlined, size: 16),
                    label: Text(l10n.takePhoto, style: const TextStyle(fontSize: 11)),
                  ),
                ),
                const SizedBox(width: SkSpacing.xs),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: onPickGallery,
                    icon: const Icon(Icons.photo_library_outlined, size: 16),
                    label: Text(l10n.chooseFromGallery, style: const TextStyle(fontSize: 11)),
                  ),
                ),
              ] else ...[
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: onCapture,
                    icon: const Icon(Icons.refresh_rounded, size: 16),
                    label: Text(l10n.retakePhoto),
                  ),
                ),
                const SizedBox(width: SkSpacing.xs),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: onDelete,
                    icon: const Icon(Icons.delete_outline_rounded, size: 16, color: SkColors.error),
                    label: Text(l10n.deletePhoto, style: const TextStyle(color: SkColors.error)),
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}
