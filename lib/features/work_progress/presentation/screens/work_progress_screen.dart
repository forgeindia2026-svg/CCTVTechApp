import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/theme/sk_spacing.dart';
import '../../../../core/widgets/sk_empty_state.dart';
import '../../../../core/widgets/sk_error_state.dart';
import '../../../../core/widgets/sk_loading_indicator.dart';
import '../../../../core/widgets/sk_section_header.dart';
import '../../../../core/widgets/sk_text_field.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/entities/work_progress_data.dart';
import '../bloc/work_progress_bloc.dart';
import '../bloc/work_progress_event.dart';
import '../bloc/work_progress_state.dart';
import '../widgets/overall_progress_card.dart';
import '../widgets/progress_summary_card.dart';
import '../widgets/quick_action_grid.dart';
import '../widgets/vertical_stage_stepper.dart';
import '../widgets/work_progress_action_bar.dart';

class WorkProgressScreen extends StatefulWidget {
  final String orderId;

  const WorkProgressScreen({
    super.key,
    required this.orderId,
  });

  @override
  State<WorkProgressScreen> createState() => _WorkProgressScreenState();
}

class _WorkProgressScreenState extends State<WorkProgressScreen> {
  late final TextEditingController _noteController;

  @override
  void initState() {
    super.initState();
    _noteController = TextEditingController();
    context.read<WorkProgressBloc>().add(
          FetchWorkProgressEvent(orderId: widget.orderId),
        );
  }

  @override
  void dispose() {
    _noteController.dispose();
    super.dispose();
  }

  void _refresh() {
    if (!mounted) return;
    context.read<WorkProgressBloc>().add(
          FetchWorkProgressEvent(orderId: widget.orderId),
        );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.workProgressTitle),
      ),
      body: SafeArea(
        child: BlocConsumer<WorkProgressBloc, WorkProgressState>(
          listener: (context, state) {
            if (state is WorkProgressLoadedState) {
              if (_noteController.text != state.data.technicianNote) {
                _noteController.text = state.data.technicianNote;
              }
            }
          },
          builder: (context, state) {
            if (state is WorkProgressLoadingState) {
              return const SkLoadingIndicator(size: 36);
            }

            if (state is WorkProgressErrorState) {
              return SkErrorState(
                title: l10n.errorServer,
                message: state.message,
                actionLabel: l10n.retry,
                onRetry: () {
                  context.read<WorkProgressBloc>().add(
                        FetchWorkProgressEvent(orderId: widget.orderId),
                      );
                },
              );
            }

            if (state is WorkProgressLoadedState) {
              final data = state.data;

              return Column(
                children: [
                  Expanded(
                    child: SingleChildScrollView(
                      padding: SkSpacing.paddingMd,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // 1 & 2. Job Summary
                          ProgressSummaryCard(data: data),
                          const SizedBox(height: SkSpacing.md),

                          // 3. Progress Section
                          OverallProgressCard(data: data),
                          const SizedBox(height: SkSpacing.md),

                          // 5. Installation Stages Stepper
                          VerticalStageStepper(
                            currentStage: data.currentStage,
                            orderId: widget.orderId,
                            onReturn: _refresh,
                          ),
                          const SizedBox(height: SkSpacing.md),


                          // 7. Quick Actions
                          SkSectionHeader(title: l10n.quickActions),
                          const SizedBox(height: SkSpacing.xs),
                          QuickActionGrid(orderId: widget.orderId),
                          const SizedBox(height: SkSpacing.md),

                          // 8. Notes Text Field
                          SkTextField(
                            labelText: l10n.workNotesLabel,
                            hintText: l10n.workNotesHint,
                            controller: _noteController,
                            onChanged: (text) {
                              context.read<WorkProgressBloc>().add(
                                    SaveWorkNoteEvent(
                                      orderId: widget.orderId,
                                      note: text,
                                    ),
                                  );
                            },
                          ),
                          const SizedBox(height: SkSpacing.lg),
                        ],
                      ),
                    ),
                  ),

                  // 9. Bottom Action
                  WorkProgressActionBar(
                    workStatus: data.workStatus,
                    currentStage: data.currentStage,
                    orderId: widget.orderId,
                    isSubTechnician: data.isSubTechnician,
                    mainTechnicianName: data.mainTechnicianName,
                    onReturn: _refresh,
                    onStartWork: () {
                      context.read<WorkProgressBloc>().add(
                            UpdateWorkStatusEvent(
                              orderId: widget.orderId,
                              newStatus: WorkStatus.inProgress,
                            ),
                          );
                    },
                    onPauseWork: () {
                      context.read<WorkProgressBloc>().add(
                            UpdateWorkStatusEvent(
                              orderId: widget.orderId,
                              newStatus: WorkStatus.paused,
                            ),
                          );
                    },
                    onResumeWork: () {
                      context.read<WorkProgressBloc>().add(
                            UpdateWorkStatusEvent(
                              orderId: widget.orderId,
                              newStatus: WorkStatus.inProgress,
                            ),
                          );
                    },
                  ),
                ],
              );
            }

            return const SkEmptyState(
              title: 'Work Progress',
              message: 'Initializing work tracker...',
            );
          },
        ),
      ),
    );
  }
}
