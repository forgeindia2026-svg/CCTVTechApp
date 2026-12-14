import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/routes/app_routes.dart';
import '../../../../core/theme/sk_colors.dart';
import '../../../../core/theme/sk_radius.dart';
import '../../../../core/theme/sk_spacing.dart';
import '../../../../core/widgets/sk_button.dart';
import '../../../../core/widgets/sk_error_state.dart';
import '../../../../core/widgets/sk_loading_indicator.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/entities/after_photos_data.dart';
import '../bloc/after_photos_bloc.dart';
import '../bloc/after_photos_event.dart';
import '../bloc/after_photos_state.dart';
import '../widgets/after_photo_requirement_card.dart';

class AfterPhotosScreen extends StatefulWidget {
  final String orderId;

  const AfterPhotosScreen({
    super.key,
    required this.orderId,
  });

  @override
  State<AfterPhotosScreen> createState() => _AfterPhotosScreenState();
}

class _AfterPhotosScreenState extends State<AfterPhotosScreen> {
  @override
  void initState() {
    super.initState();
    context.read<AfterPhotosBloc>().add(
          FetchAfterPhotosEvent(orderId: widget.orderId),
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
            Text(l10n.afterInstallationTitle),
            Text(
              '${widget.orderId} • Completed Installation',
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    color: SkColors.onSurfaceVariant,
                  ),
            ),
          ],
        ),
      ),
      body: Stack(
        children: [
          // Ambient Glassmorphic Glow Layer
          Positioned.fill(
            child: Container(
              color: SkColors.background,
            ),
          ),
          Positioned(
            top: -40,
            right: -30,
            child: Container(
              width: 220,
              height: 220,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: SkColors.success.withValues(alpha: 0.12),
              ),
            ),
          ),
          Positioned(
            top: 280,
            left: -50,
            child: Container(
              width: 240,
              height: 240,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: SkColors.primary.withValues(alpha: 0.10),
              ),
            ),
          ),

          // Content Layer
          SafeArea(
            child: BlocConsumer<AfterPhotosBloc, AfterPhotosState>(
              listener: (context, state) {
                if (state is AfterPhotosValidationErrorState) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(state.message),
                      backgroundColor: SkColors.error,
                      duration: const Duration(seconds: 3),
                    ),
                  );
                }

                if (state is AfterPhotosPermissionDeniedState) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(state.message),
                      backgroundColor: SkColors.warning,
                      duration: const Duration(seconds: 3),
                    ),
                  );
                }

                if (state is AfterPhotosSubmittedState) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('After photos uploaded successfully'),
                      backgroundColor: SkColors.success,
                    ),
                  );
                  context.push(AppRoutes.workStatus, extra: widget.orderId);
                }
              },
              builder: (context, state) {
                if (state is AfterPhotosLoadingState) {
                  return const SkLoadingIndicator(size: 36);
                }

                if (state is AfterPhotosErrorState) {
                  return SkErrorState(
                    title: l10n.errorServer,
                    message: state.message,
                    actionLabel: l10n.retry,
                    onRetry: () {
                      context.read<AfterPhotosBloc>().add(
                            FetchAfterPhotosEvent(orderId: widget.orderId),
                          );
                    },
                  );
                }

                final data = _getAfterPhotosData(state);
                if (data != null) {
                  return Column(
                    children: [
                      Expanded(
                        child: SingleChildScrollView(
                          padding: SkSpacing.paddingMd,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // 1. Instructions Card (matching Before Photos design)
                              Container(
                                padding: SkSpacing.paddingSm,
                                decoration: BoxDecoration(
                                  color: SkColors.secondaryContainer,
                                  borderRadius: SkRadius.borderMd,
                                  border: Border.all(color: SkColors.outlineVariant),
                                ),
                                child: Row(
                                  children: [
                                    const Icon(Icons.info_outline_rounded, color: SkColors.primary),
                                    const SizedBox(width: SkSpacing.xs),
                                    Expanded(
                                      child: Text(
                                        'Capture or upload after-installation photos showing completed camera views and work.',
                                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                              color: SkColors.onSecondaryContainer,
                                            ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(height: SkSpacing.md),

                              // 2. Photo Count Header Row (No overflow)
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    'Completed Work Photos',
                                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                          fontWeight: FontWeight.bold,
                                        ),
                                  ),
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                    decoration: BoxDecoration(
                                      color: data.isReadyForCompletion
                                          ? SkColors.success
                                          : SkColors.tertiary,
                                      borderRadius: SkRadius.borderSm,
                                    ),
                                    child: Text(
                                      'Captured ${data.capturedCount} / ${data.photoRequirements.length} (Min ${data.requiredCount} Required)',
                                      style: Theme.of(context).textTheme.labelSmall?.copyWith(
                                            color: SkColors.onPrimary,
                                            fontWeight: FontWeight.bold,
                                          ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: SkSpacing.md),

                              // 3. Photo Capture Cards List
                              ListView.separated(
                                shrinkWrap: true,
                                physics: const NeverScrollableScrollPhysics(),
                                itemCount: data.photoRequirements.length,
                                separatorBuilder: (context, index) => const SizedBox(height: SkSpacing.md),
                                itemBuilder: (context, index) {
                                  final req = data.photoRequirements[index];

                                  return AfterPhotoRequirementCard(
                                    requirement: req,
                                    onCapture: () {
                                      context.read<AfterPhotosBloc>().add(
                                            CaptureAfterPhotoEvent(
                                              orderId: widget.orderId,
                                              categoryId: req.id,
                                            ),
                                          );
                                    },
                                    onPickGallery: () {
                                      context.read<AfterPhotosBloc>().add(
                                            PickAfterPhotoFromGalleryEvent(
                                              orderId: widget.orderId,
                                              categoryId: req.id,
                                            ),
                                          );
                                    },
                                    onDelete: () {
                                      context.read<AfterPhotosBloc>().add(
                                            DeleteAfterPhotoEvent(
                                              orderId: widget.orderId,
                                              categoryId: req.id,
                                            ),
                                          );
                                    },
                                  );
                                },
                              ),
                              const SizedBox(height: SkSpacing.lg),
                            ],
                          ),
                        ),
                      ),

                      // 4. Frosted Bottom Action Bar ("Proceed to Work Status")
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
                                  text: 'Proceed to Work Status',
                                  isLoading: state is AfterPhotosSubmittingState,
                                  onPressed: data.isReadyForCompletion
                                      ? () {
                                          context.read<AfterPhotosBloc>().add(
                                                SubmitAfterPhotosEvent(orderId: widget.orderId),
                                              );
                                        }
                                      : null,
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

  AfterPhotosData? _getAfterPhotosData(AfterPhotosState state) {
    if (state is AfterPhotosLoadedState) return state.data;
    if (state is AfterPhotosSubmittingState) return state.data;
    if (state is AfterPhotosValidationErrorState) return state.data;
    if (state is AfterPhotosPermissionDeniedState) return state.data;
    return null;
  }
}
