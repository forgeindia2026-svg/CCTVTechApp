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
import '../bloc/before_photos_bloc.dart';
import '../bloc/before_photos_event.dart';
import '../bloc/before_photos_state.dart';
import '../widgets/photo_capture_card.dart';

class BeforePhotosScreen extends StatefulWidget {
  final String orderId;

  const BeforePhotosScreen({
    super.key,
    required this.orderId,
  });

  @override
  State<BeforePhotosScreen> createState() => _BeforePhotosScreenState();
}

class _BeforePhotosScreenState extends State<BeforePhotosScreen> {
  @override
  void initState() {
    super.initState();
    context.read<BeforePhotosBloc>().add(
          FetchBeforePhotosEvent(orderId: widget.orderId),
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
            Text(l10n.beforePhotosTitle),
            Text(
              widget.orderId,
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    color: SkColors.onSurfaceVariant,
                  ),
            ),
          ],
        ),
      ),
      body: SafeArea(
        child: BlocConsumer<BeforePhotosBloc, BeforePhotosState>(
          listener: (context, state) {
            if (state is BeforePhotosPermissionDeniedState) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(state.message),
                  backgroundColor: SkColors.error,
                ),
              );
            }

            if (state is BeforePhotosSubmittedState) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Before photos uploaded successfully'),
                  backgroundColor: SkColors.success,
                ),
              );
              context.push(AppRoutes.installation, extra: widget.orderId);
            }

            if (state is BeforePhotosUploadFailedState) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(state.message),
                  backgroundColor: SkColors.error,
                ),
              );
            }

          },
          builder: (context, state) {
            if (state is BeforePhotosLoadingState) {
              return const SkLoadingIndicator(size: 36);
            }

            if (state is BeforePhotosUploadingState) {
              return Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const SkLoadingIndicator(size: 36),
                    const SizedBox(height: SkSpacing.md),
                    Text(
                      'Uploading photo ${state.current} of ${state.total}...',
                      style: Theme.of(context).textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                    ),
                    const SizedBox(height: SkSpacing.xs),
                    Text(
                      'Please keep the app open',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: SkColors.onSurfaceVariant,
                          ),
                    ),
                  ],
                ),
              );
            }

            if (state is BeforePhotosErrorState) {
              return SkErrorState(
                title: l10n.errorServer,
                message: state.message,
                actionLabel: l10n.retry,
                onRetry: () {
                  context.read<BeforePhotosBloc>().add(
                        FetchBeforePhotosEvent(orderId: widget.orderId),
                      );
                },
              );
            }

            if (state is BeforePhotosLoadedState) {
              final data = state.data;

              return Column(
                children: [
                  Expanded(
                    child: SingleChildScrollView(
                      padding: SkSpacing.paddingMd,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // 2. Instructions Card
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
                                    l10n.beforePhotosInstruction,
                                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                          color: SkColors.onSecondaryContainer,
                                        ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: SkSpacing.md),

                          // 7. Photo Count Indicator
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                'Required Photos',
                                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                      fontWeight: FontWeight.bold,
                                    ),
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                decoration: BoxDecoration(
                                  color: data.isComplete ? SkColors.success : SkColors.tertiary,
                                  borderRadius: SkRadius.borderSm,
                                ),
                                child: Text(
                                  'Captured ${data.capturedCount} / ${data.items.length} (Min ${data.requiredTotal} Required)',
                                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                                        color: SkColors.onPrimary,
                                        fontWeight: FontWeight.bold,
                                      ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: SkSpacing.md),

                          // 3. Photo Capture Cards
                          ListView.separated(
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            itemCount: data.items.length,
                            separatorBuilder: (context, index) => const SizedBox(height: SkSpacing.md),
                            itemBuilder: (context, index) {
                              final item = data.items[index];
                              return PhotoCaptureCard(
                                item: item,
                                onCapture: () {
                                  context.read<BeforePhotosBloc>().add(
                                        CapturePhotoEvent(
                                          orderId: widget.orderId,
                                          areaType: item.areaType,
                                        ),
                                      );
                                },
                                onPickGallery: () {
                                  context.read<BeforePhotosBloc>().add(
                                        PickPhotoFromGalleryEvent(
                                          orderId: widget.orderId,
                                          areaType: item.areaType,
                                        ),
                                      );
                                },
                                onDelete: () {
                                  context.read<BeforePhotosBloc>().add(
                                        RemovePhotoEvent(
                                          orderId: widget.orderId,
                                          areaType: item.areaType,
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

                  // 8. Submit Button
                  Container(
                    padding: SkSpacing.paddingMd,
                    decoration: const BoxDecoration(
                      color: SkColors.surface,
                      border: Border(top: BorderSide(color: SkColors.outlineVariant)),
                    ),
                    child: SafeArea(
                      child: SizedBox(
                        width: double.infinity,
                        child: SkButton(
                          text: l10n.continueToInspection,
                          onPressed: data.isComplete
                              ? () {
                                  context.read<BeforePhotosBloc>().add(
                                        SubmitBeforePhotosEvent(orderId: widget.orderId),
                                      );
                                }
                              : null,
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
    );
  }
}
