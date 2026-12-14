import 'package:flutter/material.dart';
import '../../../../core/theme/sk_colors.dart';
import '../../../../core/theme/sk_spacing.dart';
import '../../../../core/widgets/sk_glass_card.dart';
import '../../../../core/widgets/sk_text_field.dart';
import '../../../../l10n/app_localizations.dart';

class CompletionNotesCard extends StatefulWidget {
  final String initialNotes;
  final ValueChanged<String> onNotesChanged;

  const CompletionNotesCard({
    super.key,
    required this.initialNotes,
    required this.onNotesChanged,
  });

  @override
  State<CompletionNotesCard> createState() => _CompletionNotesCardState();
}

class _CompletionNotesCardState extends State<CompletionNotesCard> {
  late final TextEditingController _notesController;

  @override
  void initState() {
    super.initState();
    _notesController = TextEditingController(text: widget.initialNotes);
  }

  @override
  void didUpdateWidget(covariant CompletionNotesCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.initialNotes != _notesController.text) {
      _notesController.text = widget.initialNotes;
    }
  }

  @override
  void dispose() {
    _notesController.dispose();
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
              const Icon(Icons.assignment_turned_in_outlined, color: SkColors.primary),
              const SizedBox(width: SkSpacing.xs),
              Text(
                l10n.completionNotesTitle,
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: SkColors.primary,
                    ),
              ),
            ],
          ),
          const SizedBox(height: SkSpacing.xs),
          SkTextField(
            hintText: l10n.completionNotesHint,
            controller: _notesController,
            onChanged: widget.onNotesChanged,
          ),
        ],
      ),
    );
  }
}
