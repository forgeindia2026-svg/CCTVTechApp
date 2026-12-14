import 'package:flutter/material.dart';
import '../../../../core/theme/sk_colors.dart';
import '../../../../core/theme/sk_radius.dart';
import '../../../../core/theme/sk_spacing.dart';
import '../../../../core/widgets/sk_glass_card.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/entities/completion_notes.dart';

class FinalNotesSection extends StatefulWidget {
  final CompletionNotes notes;
  final Function({
    String? summary,
    String? issues,
    String? notes,
    String? followUp,
  }) onChanged;
  final bool readOnly;

  const FinalNotesSection({
    super.key,
    required this.notes,
    required this.onChanged,
    this.readOnly = false,
  });

  @override
  State<FinalNotesSection> createState() => _FinalNotesSectionState();
}

class _FinalNotesSectionState extends State<FinalNotesSection> {
  late TextEditingController _summaryController;
  late TextEditingController _issuesController;
  late TextEditingController _notesController;
  late TextEditingController _followUpController;

  @override
  void initState() {
    super.initState();
    _summaryController = TextEditingController(text: widget.notes.summary);
    _issuesController = TextEditingController(text: widget.notes.issuesEncountered);
    _notesController = TextEditingController(text: widget.notes.additionalNotes);
    _followUpController = TextEditingController(text: widget.notes.recommendedFollowUp);
  }

  @override
  void didUpdateWidget(covariant FinalNotesSection oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.notes.summary != _summaryController.text) {
      _summaryController.text = widget.notes.summary;
    }
    if (widget.notes.issuesEncountered != _issuesController.text) {
      _issuesController.text = widget.notes.issuesEncountered;
    }
    if (widget.notes.additionalNotes != _notesController.text) {
      _notesController.text = widget.notes.additionalNotes;
    }
    if (widget.notes.recommendedFollowUp != _followUpController.text) {
      _followUpController.text = widget.notes.recommendedFollowUp;
    }
  }

  @override
  void dispose() {
    _summaryController.dispose();
    _issuesController.dispose();
    _notesController.dispose();
    _followUpController.dispose();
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
              const Icon(Icons.note_alt_outlined, color: SkColors.primary),
              const SizedBox(width: SkSpacing.xs),
              Text(
                l10n.finalNotesTitle,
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
          _buildTextField(
            context,
            controller: _summaryController,
            label: l10n.completionSummaryInputLabel,
            hint: l10n.completionSummaryInputHint,
            maxLines: 3,
            isRequired: true,
            onChanged: (val) => widget.onChanged(summary: val),
          ),
          const SizedBox(height: SkSpacing.sm),
          _buildTextField(
            context,
            controller: _issuesController,
            label: l10n.issuesEncounteredLabel,
            hint: l10n.issuesEncounteredHint,
            maxLines: 2,
            onChanged: (val) => widget.onChanged(issues: val),
          ),
          const SizedBox(height: SkSpacing.sm),
          _buildTextField(
            context,
            controller: _notesController,
            label: l10n.additionalNotesLabel,
            hint: l10n.additionalNotesHint,
            maxLines: 2,
            onChanged: (val) => widget.onChanged(notes: val),
          ),
          const SizedBox(height: SkSpacing.sm),
          _buildTextField(
            context,
            controller: _followUpController,
            label: l10n.recommendedFollowUpLabel,
            hint: l10n.recommendedFollowUpHint,
            maxLines: 2,
            onChanged: (val) => widget.onChanged(followUp: val),
          ),
        ],
      ),
    );
  }

  Widget _buildTextField(
    BuildContext context, {
    required TextEditingController controller,
    required String label,
    required String hint,
    int maxLines = 1,
    bool isRequired = false,
    required Function(String) onChanged,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: Theme.of(context).textTheme.labelMedium?.copyWith(
                fontWeight: FontWeight.w600,
                color: isRequired ? SkColors.primary : SkColors.onSurfaceVariant,
              ),
        ),
        const SizedBox(height: 6),
        TextField(
          controller: controller,
          readOnly: widget.readOnly,
          maxLines: maxLines,
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: SkColors.onSurface),
          decoration: InputDecoration(
            hintText: hint,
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
          onChanged: onChanged,
        ),
      ],
    );
  }
}
