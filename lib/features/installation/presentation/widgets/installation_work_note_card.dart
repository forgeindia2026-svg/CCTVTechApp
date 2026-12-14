import 'package:flutter/material.dart';
import '../../../../core/theme/sk_colors.dart';
import '../../../../core/theme/sk_spacing.dart';
import '../../../../core/widgets/sk_glass_card.dart';
import '../../../../core/widgets/sk_text_field.dart';
import '../../../../l10n/app_localizations.dart';

class InstallationWorkNoteCard extends StatefulWidget {
  final String initialNote;
  final ValueChanged<String> onNoteChanged;
  final VoidCallback onSaveProgress;
  final bool isSaving;

  const InstallationWorkNoteCard({
    super.key,
    required this.initialNote,
    required this.onNoteChanged,
    required this.onSaveProgress,
    this.isSaving = false,
  });

  @override
  State<InstallationWorkNoteCard> createState() => _InstallationWorkNoteCardState();
}

class _InstallationWorkNoteCardState extends State<InstallationWorkNoteCard> {
  late final TextEditingController _noteController;

  @override
  void initState() {
    super.initState();
    _noteController = TextEditingController(text: widget.initialNote);
  }

  @override
  void didUpdateWidget(covariant InstallationWorkNoteCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.initialNote != _noteController.text) {
      _noteController.text = widget.initialNote;
    }
  }

  @override
  void dispose() {
    _noteController.dispose();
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
              const Icon(Icons.edit_note_rounded, color: SkColors.primary),
              const SizedBox(width: SkSpacing.xs),
              Text(
                l10n.workNotesLabel,
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: SkColors.primary,
                    ),
              ),
            ],
          ),
          const SizedBox(height: SkSpacing.xs),
          SkTextField(
            hintText: l10n.workNotesHint,
            controller: _noteController,
            onChanged: widget.onNoteChanged,
          ),
          const SizedBox(height: SkSpacing.md),
          Align(
            alignment: Alignment.centerRight,
            child: OutlinedButton.icon(
              onPressed: widget.isSaving ? null : widget.onSaveProgress,
              icon: widget.isSaving
                  ? const SizedBox(
                      width: 14,
                      height: 14,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.save_outlined, size: 18),
              label: Text(l10n.saveProgressButton),
            ),
          ),
        ],
      ),
    );
  }
}
