import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/routes/app_routes.dart';
import '../../../../core/theme/sk_colors.dart';
import '../../../../core/theme/sk_spacing.dart';
import '../../../../core/widgets/sk_button.dart';
import '../../../../core/widgets/sk_error_state.dart';
import '../../../../core/widgets/sk_loading_indicator.dart';
import '../../../../core/widgets/sk_section_header.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/entities/inspection_data.dart';
import '../bloc/inspection_bloc.dart';
import '../bloc/inspection_event.dart';
import '../bloc/inspection_state.dart';
import '../widgets/checklist_item_card.dart';
import '../widgets/inspection_progress_card.dart';
import '../widgets/inspection_summary_card.dart';
import '../widgets/materials_check_card.dart';
import '../widgets/site_info_card.dart';


class InspectionScreen extends StatefulWidget {
  final String orderId;

  const InspectionScreen({
    super.key,
    required this.orderId,
  });

  @override
  State<InspectionScreen> createState() => _InspectionScreenState();
}

class _InspectionScreenState extends State<InspectionScreen> {
  @override
  void initState() {
    super.initState();
    context.read<InspectionBloc>().add(
          FetchInspectionEvent(orderId: widget.orderId),
        );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(l10n.siteInspectionTitle),
            Text(
              '${widget.orderId} • ${l10n.workflowStepInspection}',
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    color: SkColors.onSurfaceVariant,
                  ),
            ),
          ],
        ),
      ),
      body: Stack(
        children: [
          // Glassmorphic Ambient Gradient Backdrop
          Positioned.fill(
            child: Container(
              color: SkColors.background,
            ),
          ),
          Positioned(
            top: -60,
            left: -40,
            child: Container(
              width: 220,
              height: 220,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: SkColors.tertiary.withValues(alpha: 0.15),
              ),
            ),
          ),
          Positioned(
            top: 250,
            right: -60,
            child: Container(
              width: 240,
              height: 240,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: SkColors.info.withValues(alpha: 0.12),
              ),
            ),
          ),
          Positioned(
            bottom: 80,
            left: -30,
            child: Container(
              width: 180,
              height: 180,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: SkColors.warning.withValues(alpha: 0.10),
              ),
            ),
          ),

          // Main Screen Content
          SafeArea(
            child: BlocConsumer<InspectionBloc, InspectionState>(
              listener: (context, state) {
                if (state is InspectionValidationErrorState) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(state.message),
                      backgroundColor: SkColors.error,
                      duration: const Duration(seconds: 3),
                    ),
                  );
                }

                if (state is InspectionPermissionDeniedState) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(state.message),
                      backgroundColor: SkColors.warning,
                    ),
                  );
                }

                if (state is InspectionSubmittedState) {
                  context.push(AppRoutes.installation);
                }
              },
              builder: (context, state) {
                if (state is InspectionLoadingState) {
                  return const SkLoadingIndicator(size: 36);
                }

                if (state is InspectionErrorState) {
                  return SkErrorState(
                    title: l10n.errorServer,
                    message: state.message,
                    actionLabel: l10n.retry,
                    onRetry: () {
                      context.read<InspectionBloc>().add(
                            FetchInspectionEvent(orderId: widget.orderId),
                          );
                    },
                  );
                }

                final data = _getInspectionData(state);
                if (data != null) {
                  return Column(
                    children: [
                      Expanded(
                        child: SingleChildScrollView(
                          padding: SkSpacing.paddingMd,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // 2. Site Information Card
                              SiteInfoCard(siteInfo: data.siteInfo),
                              const SizedBox(height: SkSpacing.md),

                              // Progress Indicator Card
                              InspectionProgressCard(summary: data.summary),
                              const SizedBox(height: SkSpacing.md),


                              // 3. Installation Checklist Section
                              SkSectionHeader(title: l10n.installationChecklistTitle),
                              const SizedBox(height: SkSpacing.xs),
                              ListView.separated(
                                shrinkWrap: true,
                                physics: const NeverScrollableScrollPhysics(),
                                itemCount: data.checklistItems.length,
                                separatorBuilder: (context, index) => const SizedBox(height: SkSpacing.sm),
                                itemBuilder: (context, index) {
                                  final item = data.checklistItems[index];
                                  return ChecklistItemCard(
                                    item: item,
                                    onStatusChanged: (status) {
                                      context.read<InspectionBloc>().add(
                                            UpdateChecklistItemStatusEvent(
                                              orderId: widget.orderId,
                                              itemId: item.id,
                                              status: status,
                                            ),
                                          );
                                    },
                                    onIssueDescriptionChanged: (desc) {
                                      context.read<InspectionBloc>().add(
                                            UpdateChecklistItemIssueEvent(
                                              orderId: widget.orderId,
                                              itemId: item.id,
                                              issueDescription: desc,
                                            ),
                                          );
                                    },
                                    onMarkForReviewChanged: (marked) {
                                      context.read<InspectionBloc>().add(
                                            UpdateChecklistItemIssueEvent(
                                              orderId: widget.orderId,
                                              itemId: item.id,
                                              isMarkedForReview: marked,
                                            ),
                                          );
                                    },
                                    onCapturePhoto: () {
                                      context.read<InspectionBloc>().add(
                                            CaptureChecklistItemPhotoEvent(
                                              orderId: widget.orderId,
                                              itemId: item.id,
                                            ),
                                          );
                                    },
                                    onPickGalleryPhoto: () {
                                      context.read<InspectionBloc>().add(
                                            PickChecklistItemPhotoFromGalleryEvent(
                                              orderId: widget.orderId,
                                              itemId: item.id,
                                            ),
                                          );
                                    },
                                    onRemovePhoto: () {
                                      context.read<InspectionBloc>().add(
                                            RemoveChecklistItemPhotoEvent(
                                              orderId: widget.orderId,
                                              itemId: item.id,
                                            ),
                                          );
                                    },
                                  );
                                },
                              ),
                              const SizedBox(height: SkSpacing.md),

                              // 5. Materials Check Section
                              MaterialsCheckCard(
                                materials: data.materialsItems,
                                onStatusChanged: (matId, status) {
                                  context.read<InspectionBloc>().add(
                                        UpdateMaterialStatusEvent(
                                          orderId: widget.orderId,
                                          materialId: matId,
                                          status: status,
                                        ),
                                      );
                                },
                              ),
                              const SizedBox(height: SkSpacing.md),

                              // 6. Inspection Summary Section
                              InspectionSummaryCard(summary: data.summary),
                              const SizedBox(height: SkSpacing.lg),
                            ],
                          ),
                        ),
                      ),

                      // 7. Frosted Glass Bottom Action Bar
                      ClipRRect(
                        child: BackdropFilter(
                          filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
                          child: Container(
                            padding: SkSpacing.paddingMd,
                            decoration: BoxDecoration(
                              color: SkColors.surface.withValues(alpha: 0.8),
                              border: Border(top: BorderSide(color: Colors.white.withValues(alpha: 0.4))),
                            ),
                            child: SafeArea(
                              top: false,
                              child: SizedBox(
                                width: double.infinity,
                                child: SkButton(
                                  text: l10n.continueToInstallation,
                                  isLoading: state is InspectionSubmittingState,
                                  onPressed: () {
                                    context.read<InspectionBloc>().add(
                                          SubmitInspectionEvent(orderId: widget.orderId),
                                        );
                                  },
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  );
                }

                return const SizedBox.shrink();
              },
            ),
          ),
        ],
      ),
    );
  }

  InspectionData? _getInspectionData(InspectionState state) {
    if (state is InspectionLoadedState) return state.data;
    if (state is InspectionSubmittingState) return state.data;
    if (state is InspectionValidationErrorState) return state.data;
    if (state is InspectionPermissionDeniedState) return state.data;
    return null;
  }
}
