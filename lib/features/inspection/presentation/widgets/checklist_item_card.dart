import 'package:flutter/material.dart';
import '../../../../core/widgets/sk_local_image.dart';
import '../../../../core/theme/sk_colors.dart';
import '../../../../core/theme/sk_radius.dart';
import '../../../../core/theme/sk_spacing.dart';
import '../../../../core/widgets/sk_glass_card.dart';
import '../../../../core/widgets/sk_text_field.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/entities/inspection_data.dart';

class ChecklistItemCard extends StatefulWidget {
  final ChecklistItem item;
  final ValueChanged<ChecklistStatus> onStatusChanged;
  final ValueChanged<String> onIssueDescriptionChanged;
  final ValueChanged<bool> onMarkForReviewChanged;
  final VoidCallback onCapturePhoto;
  final VoidCallback onPickGalleryPhoto;
  final VoidCallback onRemovePhoto;

  const ChecklistItemCard({
    super.key,
    required this.item,
    required this.onStatusChanged,
    required this.onIssueDescriptionChanged,
    required this.onMarkForReviewChanged,
    required this.onCapturePhoto,
    required this.onPickGalleryPhoto,
    required this.onRemovePhoto,
  });

  @override
  State<ChecklistItemCard> createState() => _ChecklistItemCardState();
}

class _ChecklistItemCardState extends State<ChecklistItemCard> {
  late final TextEditingController _issueController;

  @override
  void initState() {
    super.initState();
    _issueController = TextEditingController(text: widget.item.issueDescription ?? '');
  }

  @override
  void didUpdateWidget(covariant ChecklistItemCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.item.issueDescription != _issueController.text) {
      _issueController.text = widget.item.issueDescription ?? '';
    }
  }

  @override
  void dispose() {
    _issueController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final isFailed = widget.item.status == ChecklistStatus.failed;

    return SkGlassCard(
      borderColor: isFailed ? SkColors.error.withValues(alpha: 0.5) : Colors.white.withValues(alpha: 0.5),
      borderWidth: isFailed ? 1.5 : 1.0,
      padding: SkSpacing.paddingMd,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Title & Status Indicator Icon
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildStatusIcon(widget.item.status),
              const SizedBox(width: SkSpacing.xs),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.item.title,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                            color: SkColors.primary,
                          ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      widget.item.description,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: SkColors.onSurfaceVariant,
                          ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: SkSpacing.md),

          // Status Buttons Row (Pending, Passed, Failed, N/A)
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                _buildStatusChip(
                  context,
                  status: ChecklistStatus.passed,
                  label: l10n.statusPassed,
                  icon: Icons.check_circle_outline_rounded,
                  activeColor: SkColors.success,
                ),
                const SizedBox(width: SkSpacing.xs),
                _buildStatusChip(
                  context,
                  status: ChecklistStatus.failed,
                  label: l10n.statusFailed,
                  icon: Icons.cancel_outlined,
                  activeColor: SkColors.error,
                ),
                const SizedBox(width: SkSpacing.xs),
                _buildStatusChip(
                  context,
                  status: ChecklistStatus.notApplicable,
                  label: l10n.statusNotApplicable,
                  icon: Icons.do_not_disturb_on_outlined,
                  activeColor: SkColors.secondary,
                ),
                const SizedBox(width: SkSpacing.xs),
                _buildStatusChip(
                  context,
                  status: ChecklistStatus.pending,
                  label: l10n.statusPending,
                  icon: Icons.hourglass_empty_rounded,
                  activeColor: SkColors.warning,
                ),
              ],
            ),
          ),

          // Issue Reporting Section (Visible when Failed)
          if (isFailed) ...[
            const SizedBox(height: SkSpacing.md),
            Divider(height: 1, color: SkColors.outlineVariant.withValues(alpha: 0.6)),
            const SizedBox(height: SkSpacing.md),
            Container(
              padding: SkSpacing.paddingSm,
              decoration: BoxDecoration(
                color: SkColors.error.withValues(alpha: 0.05),
                borderRadius: SkRadius.borderSm,
                border: Border.all(color: SkColors.error.withValues(alpha: 0.3)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.report_problem_outlined, size: 18, color: SkColors.error),
                      const SizedBox(width: SkSpacing.xs),
                      Text(
                        l10n.issueReportingTitle,
                        style: Theme.of(context).textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.bold,
                              color: SkColors.error,
                            ),
                      ),
                    ],
                  ),
                  const SizedBox(height: SkSpacing.xs),
                  SkTextField(
                    labelText: l10n.issueDescriptionLabel,
                    hintText: l10n.issueDescriptionHint,
                    controller: _issueController,
                    onChanged: widget.onIssueDescriptionChanged,
                  ),

                  const SizedBox(height: SkSpacing.sm),

                  // Optional Photo Attachment
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: widget.onCapturePhoto,
                          icon: const Icon(Icons.camera_alt_outlined, size: 18),
                          label: Text(l10n.takePhoto),
                          style: OutlinedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 8),
                          ),
                        ),
                      ),
                      const SizedBox(width: SkSpacing.xs),
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: widget.onPickGalleryPhoto,
                          icon: const Icon(Icons.photo_library_outlined, size: 18),
                          label: Text(l10n.chooseFromGallery),
                          style: OutlinedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 8),
                          ),
                        ),
                      ),
                    ],
                  ),

                  if (widget.item.issuePhoto != null) ...[
                    const SizedBox(height: SkSpacing.xs),
                    Stack(
                      children: [
                        ClipRRect(
                          borderRadius: SkRadius.borderSm,
                          child: SkLocalImage(
                            path: widget.item.issuePhoto!.path,
                            height: 120,
                            width: double.infinity,
                            fit: BoxFit.cover,
                          ),
                        ),
                        Positioned(
                          top: 4,
                          right: 4,
                          child: IconButton(
                            onPressed: widget.onRemovePhoto,
                            icon: const Icon(Icons.delete_forever_rounded),
                            color: Colors.white,
                            style: IconButton.styleFrom(
                              backgroundColor: Colors.black.withValues(alpha: 0.6),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],

                  const SizedBox(height: SkSpacing.xs),
                  // Checkbox for Marking for Review
                  InkWell(
                    onTap: () => widget.onMarkForReviewChanged(!widget.item.isMarkedForReview),
                    borderRadius: SkRadius.borderSm,
                    child: Row(
                      children: [
                        Checkbox(
                          value: widget.item.isMarkedForReview,
                          onChanged: (val) => widget.onMarkForReviewChanged(val ?? false),
                          activeColor: SkColors.error,
                        ),
                        Text(
                          l10n.markForReview,
                          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                fontWeight: FontWeight.w600,
                                color: SkColors.onSurface,
                              ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildStatusIcon(ChecklistStatus status) {
    switch (status) {
      case ChecklistStatus.passed:
        return const Icon(Icons.check_circle_rounded, color: SkColors.success, size: 22);
      case ChecklistStatus.failed:
        return const Icon(Icons.cancel_rounded, color: SkColors.error, size: 22);
      case ChecklistStatus.notApplicable:
        return const Icon(Icons.remove_circle_outline_rounded, color: SkColors.secondary, size: 22);
      case ChecklistStatus.pending:
        return const Icon(Icons.hourglass_bottom_rounded, color: SkColors.warning, size: 22);
    }
  }

  Widget _buildStatusChip(
    BuildContext context, {
    required ChecklistStatus status,
    required String label,
    required IconData icon,
    required Color activeColor,
  }) {
    final isSelected = widget.item.status == status;

    return ChoiceChip(
      selected: isSelected,
      label: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            icon,
            size: 16,
            color: isSelected ? Colors.white : SkColors.onSurfaceVariant,
          ),
          const SizedBox(width: 4),
          Text(label),
        ],
      ),
      selectedColor: activeColor,
      backgroundColor: SkColors.surfaceVariant.withValues(alpha: 0.6),
      labelStyle: TextStyle(
        color: isSelected ? Colors.white : SkColors.onSurfaceVariant,
        fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
        fontSize: 12,
      ),
      onSelected: (_) => widget.onStatusChanged(status),
    );
  }
}
