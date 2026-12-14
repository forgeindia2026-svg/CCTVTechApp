import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/sk_colors.dart';
import '../../../../core/theme/sk_radius.dart';
import '../../../../core/theme/sk_spacing.dart';
import '../../../../l10n/app_localizations.dart';
import '../bloc/completion_bloc.dart';
import '../bloc/completion_event.dart';
import '../bloc/completion_state.dart';
import '../widgets/completion_header.dart';
import '../widgets/completion_summary_card.dart';
import '../widgets/customer_handover_section.dart';
import '../widgets/final_notes_section.dart';
import '../widgets/final_review_card.dart';
import '../widgets/submit_confirmation_dialog.dart';
import '../widgets/verification_checklist_section.dart';
import 'completion_success_screen.dart';

class CompletionScreen extends StatefulWidget {
  final String orderId;

  const CompletionScreen({
    super.key,
    this.orderId = '#ORD-88241',
  });

  @override
  State<CompletionScreen> createState() => _CompletionScreenState();
}

class _CompletionScreenState extends State<CompletionScreen> {
  @override
  void initState() {
    super.initState();
    context.read<CompletionBloc>().add(
          FetchCompletionDataEvent(orderId: widget.orderId),
        );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Scaffold(
      body: SafeArea(
        child: GestureDetector(
          onTap: () => FocusScope.of(context).unfocus(),
          child: BlocConsumer<CompletionBloc, CompletionState>(
            listener: (context, state) {
              if (state is CompletionValidationErrorState) {
                final message = _getValidationErrorMessage(l10n, state.errorMessage);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Row(
                      children: [
                        const Icon(Icons.error_outline_rounded, color: Colors.white),
                        const SizedBox(width: 10),
                        Expanded(child: Text(message)),
                      ],
                    ),
                    backgroundColor: SkColors.error,
                    behavior: SnackBarBehavior.floating,
                    margin: const EdgeInsets.all(16),
                  ),
                );
              }
            },
            builder: (context, state) {
              if (state is CompletionLoadingState || state is CompletionInitialState) {
                return const Center(
                  child: CircularProgressIndicator(color: SkColors.primary),
                );
              }

              if (state is CompletionErrorState) {
                return Center(
                  child: Padding(
                    padding: SkSpacing.paddingMd,
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.error_outline, size: 48, color: SkColors.error),
                        const SizedBox(height: SkSpacing.sm),
                        Text(
                          state.message,
                          style: const TextStyle(color: SkColors.error),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: SkSpacing.md),
                        ElevatedButton(
                          onPressed: () => context.read<CompletionBloc>().add(
                                FetchCompletionDataEvent(orderId: widget.orderId),
                              ),
                          child: const Text('Retry'),
                        ),
                      ],
                    ),
                  ),
                );
              }

              if (state is CompletionSubmittedState) {
                return CompletionSuccessScreen(completionData: state.data);
              }

              final data = (state is CompletionReadyState)
                  ? state.data
                  : (state is CompletionValidationErrorState)
                      ? state.data
                      : (state is CompletionSubmittingState)
                          ? state.data
                          : null;

              if (data == null) {
                return const SizedBox.shrink();
              }

              final isSubmitting = state is CompletionSubmittingState;

              return Column(
                children: [
                  CompletionHeader(
                    orderId: data.orderId,
                    status: data.summary.status,
                    onBackTap: () {
                      if (context.canPop()) {
                        context.pop();
                      } else {
                        context.go('/work-progress');
                      }
                    },
                  ),
                  Expanded(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.only(
                        left: SkSpacing.md,
                        right: SkSpacing.md,
                        top: SkSpacing.sm,
                        bottom: SkSpacing.xxl + 40,
                      ),
                      child: Column(
                        children: [
                          CompletionSummaryCard(summary: data.summary),
                          const SizedBox(height: SkSpacing.md),
                          VerificationChecklistSection(
                            items: data.checklistItems,
                            readOnly: isSubmitting || data.isSubmitted,
                            onItemToggled: (itemId, isCompleted) {
                              context.read<CompletionBloc>().add(
                                    ToggleVerificationChecklistItemEvent(
                                      orderId: data.orderId,
                                      itemId: itemId,
                                      isCompleted: isCompleted,
                                    ),
                                  );
                            },
                          ),
                          const SizedBox(height: SkSpacing.md),
                          FinalNotesSection(
                            notes: data.notes,
                            readOnly: isSubmitting || data.isSubmitted,
                            onChanged: ({summary, issues, notes, followUp}) {
                              context.read<CompletionBloc>().add(
                                    UpdateCompletionNotesEvent(
                                      orderId: data.orderId,
                                      summary: summary,
                                      issues: issues,
                                      notes: notes,
                                      followUp: followUp,
                                    ),
                                  );
                            },
                          ),
                          const SizedBox(height: SkSpacing.md),
                          CustomerHandoverSection(
                            handoverInfo: data.handoverInfo,
                            readOnly: isSubmitting || data.isSubmitted,
                            onChanged: ({status, customerRemarks}) {
                              context.read<CompletionBloc>().add(
                                    UpdateCustomerHandoverEvent(
                                      orderId: data.orderId,
                                      status: status,
                                      customerRemarks: customerRemarks,
                                    ),
                                  );
                            },
                          ),
                          const SizedBox(height: SkSpacing.md),
                          FinalReviewCard(
                            reviewSummary: data.reviewSummary,
                            technicianSummary: data.notes.summary,
                          ),
                          const SizedBox(height: SkSpacing.lg),
                        ],
                      ),
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.all(SkSpacing.md),
                    decoration: BoxDecoration(
                      color: Theme.of(context).colorScheme.surface.withValues(alpha: 0.9),
                      border: Border(
                        top: BorderSide(
                          color: SkColors.outlineVariant.withValues(alpha: 0.5),
                        ),
                      ),
                    ),
                    child: SizedBox(
                      width: double.infinity,
                      height: 50,
                      child: ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: SkColors.primary,
                          foregroundColor: Colors.white,
                          shape: const RoundedRectangleBorder(borderRadius: SkRadius.borderSm),
                          elevation: 2,
                        ),
                        onPressed: isSubmitting
                            ? null
                            : () => _showSubmissionConfirmation(context, data.orderId),
                        icon: isSubmitting
                            ? const SizedBox(
                                width: 20,
                                height: 20,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: Colors.white,
                                ),
                              )
                            : const Icon(Icons.send_rounded),
                        label: Text(
                          isSubmitting ? 'Submitting...' : l10n.submitForVerificationButton,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  void _showSubmissionConfirmation(BuildContext context, String orderId) {
    showDialog(
      context: context,
      builder: (dialogContext) {
        return SubmitConfirmationDialog(
          onConfirm: () {
            context.read<CompletionBloc>().add(
                  SubmitCompletionForVerificationEvent(orderId: orderId),
                );
          },
        );
      },
    );
  }

  String _getValidationErrorMessage(AppLocalizations l10n, String key) {
    switch (key) {
      case 'validationChecklistError':
        return l10n.validationChecklistError;
      case 'validationAfterPhotosError':
        return l10n.validationAfterPhotosError;
      case 'validationNotesError':
        return l10n.validationNotesError;
      default:
        return key;
    }
  }
}
