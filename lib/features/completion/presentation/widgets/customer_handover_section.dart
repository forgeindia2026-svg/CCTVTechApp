import 'package:flutter/material.dart';
import '../../../../core/theme/sk_colors.dart';
import '../../../../core/theme/sk_radius.dart';
import '../../../../core/theme/sk_spacing.dart';
import '../../../../core/widgets/sk_glass_card.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/entities/customer_handover.dart';

class CustomerHandoverSection extends StatefulWidget {
  final CustomerHandoverInfo handoverInfo;
  final Function({
    HandoverStatus? status,
    String? customerRemarks,
  }) onChanged;
  final bool readOnly;

  const CustomerHandoverSection({
    super.key,
    required this.handoverInfo,
    required this.onChanged,
    this.readOnly = false,
  });

  @override
  State<CustomerHandoverSection> createState() => _CustomerHandoverSectionState();
}

class _CustomerHandoverSectionState extends State<CustomerHandoverSection> {
  late TextEditingController _remarksController;

  @override
  void initState() {
    super.initState();
    _remarksController = TextEditingController(text: widget.handoverInfo.customerRemarks);
  }

  @override
  void didUpdateWidget(covariant CustomerHandoverSection oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.handoverInfo.customerRemarks != _remarksController.text) {
      _remarksController.text = widget.handoverInfo.customerRemarks;
    }
  }

  @override
  void dispose() {
    _remarksController.dispose();
    super.dispose();
  }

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
              const Icon(Icons.handshake_outlined, color: SkColors.primary),
              const SizedBox(width: SkSpacing.xs),
              Text(
                l10n.customerHandoverTitle,
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: SkColors.primary,
                    ),
              ),
            ],
          ),
          const SizedBox(height: SkSpacing.sm),
          Divider(height: 1, color: SkColors.outlineVariant.withValues(alpha: 0.5)),
          const SizedBox(height: SkSpacing.md),
          Text(
            l10n.handoverStatusLabel,
            style: Theme.of(context).textTheme.labelMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                  color: SkColors.onSurfaceVariant,
                ),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              _buildStatusOption(
                context,
                status: HandoverStatus.completed,
                label: l10n.handoverCompleted,
                icon: Icons.check_circle_outline_rounded,
                activeColor: SkColors.success,
              ),
              _buildStatusOption(
                context,
                status: HandoverStatus.pending,
                label: l10n.handoverPending,
                icon: Icons.pending_actions_rounded,
                activeColor: SkColors.warning,
              ),
              _buildStatusOption(
                context,
                status: HandoverStatus.customerAbsent,
                label: l10n.handoverCustomerAbsent,
                icon: Icons.person_off_outlined,
                activeColor: SkColors.error,
              ),
            ],
          ),
          const SizedBox(height: SkSpacing.md),
          Text(
            l10n.customerRemarksLabel,
            style: Theme.of(context).textTheme.labelMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                  color: SkColors.onSurfaceVariant,
                ),
          ),
          const SizedBox(height: 6),
          TextField(
            controller: _remarksController,
            readOnly: widget.readOnly,
            maxLines: 2,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: SkColors.onSurface),
            decoration: InputDecoration(
              hintText: l10n.customerRemarksHint,
              hintStyle: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: SkColors.onSurfaceVariant.withValues(alpha: 0.6),
                  ),
              filled: true,
              fillColor: widget.readOnly
                  ? SkColors.surfaceVariant.withValues(alpha: 0.4)
                  : SkColors.surfaceVariant.withValues(alpha: 0.6),
              contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              border: OutlineInputBorder(
                borderRadius: SkRadius.borderSm,
                borderSide: BorderSide(color: SkColors.outlineVariant.withValues(alpha: 0.5)),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: SkRadius.borderSm,
                borderSide: BorderSide(color: SkColors.outlineVariant.withValues(alpha: 0.5)),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: SkRadius.borderSm,
                borderSide: const BorderSide(color: SkColors.primary, width: 1.5),
              ),
            ),
            onChanged: (val) => widget.onChanged(customerRemarks: val),
          ),
        ],
      ),
    );
  }

  Widget _buildStatusOption(
    BuildContext context, {
    required HandoverStatus status,
    required String label,
    required IconData icon,
    required Color activeColor,
  }) {
    final isSelected = widget.handoverInfo.status == status;

    return InkWell(
      onTap: widget.readOnly ? null : () => widget.onChanged(status: status),
      borderRadius: SkRadius.borderSm,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected
              ? activeColor.withValues(alpha: 0.12)
              : SkColors.surfaceVariant.withValues(alpha: 0.5),
          borderRadius: SkRadius.borderSm,
          border: Border.all(
            color: isSelected ? activeColor : SkColors.outlineVariant.withValues(alpha: 0.4),
            width: isSelected ? 1.5 : 1.0,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: 16,
              color: isSelected ? activeColor : SkColors.onSurfaceVariant,
            ),
            const SizedBox(width: 6),
            Text(
              label,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                    color: isSelected ? activeColor : SkColors.onSurfaceVariant,
                  ),
            ),
          ],
        ),
      ),
    );
  }
}
