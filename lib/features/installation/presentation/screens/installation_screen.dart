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
import '../../../../core/di/injection_container.dart';
import '../../../../core/services/secure_storage_service.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/entities/installation_data.dart';
import '../bloc/installation_bloc.dart';
import '../bloc/installation_event.dart';
import '../bloc/installation_state.dart';
import '../widgets/installation_job_summary_card.dart';
import '../widgets/work_timer_card.dart';

class InstallationScreen extends StatefulWidget {
  final String orderId;

  const InstallationScreen({
    super.key,
    required this.orderId,
  });

  @override
  State<InstallationScreen> createState() => _InstallationScreenState();
}

class _InstallationScreenState extends State<InstallationScreen> {
  @override
  void initState() {
    super.initState();
    context.read<InstallationBloc>().add(
          FetchInstallationEvent(orderId: widget.orderId),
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
            Text(l10n.installationWorkTitle),
            Text(
              '${widget.orderId} • Stage: Installation',
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    color: SkColors.onSurfaceVariant,
                  ),
            ),
          ],
        ),
      ),
      body: Stack(
        children: [
          // Glassmorphic Ambient Background Layer
          Positioned.fill(
            child: Container(
              color: SkColors.background,
            ),
          ),
          Positioned(
            top: -50,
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
            top: 300,
            left: -50,
            child: Container(
              width: 240,
              height: 240,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: SkColors.tertiary.withValues(alpha: 0.12),
              ),
            ),
          ),
          Positioned(
            bottom: 60,
            right: -40,
            child: Container(
              width: 200,
              height: 200,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: SkColors.info.withValues(alpha: 0.10),
              ),
            ),
          ),

          // Content Layer
          SafeArea(
            child: BlocConsumer<InstallationBloc, InstallationState>(
              listener: (context, state) {
                if (state is InstallationValidationErrorState) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(state.message),
                      backgroundColor: SkColors.error,
                      duration: const Duration(seconds: 3),
                    ),
                  );
                }

                if (state is InstallationSavedState) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(state.message),
                      backgroundColor: SkColors.success,
                      duration: const Duration(seconds: 2),
                    ),
                  );
                }

                if (state is InstallationSubmittedState) {
                  context.push(AppRoutes.afterPhotos);
                }
              },
              builder: (context, state) {
                if (state is InstallationLoadingState) {
                  return const SkLoadingIndicator(size: 36);
                }

                if (state is InstallationErrorState) {
                  return SkErrorState(
                    title: l10n.errorServer,
                    message: state.message,
                    actionLabel: l10n.retry,
                    onRetry: () {
                      context.read<InstallationBloc>().add(
                            FetchInstallationEvent(orderId: widget.orderId),
                          );
                    },
                  );
                }

                final data = _getInstallationData(state);
                if (data != null) {
                  return Column(
                    children: [
                      Expanded(
                        child: SingleChildScrollView(
                          padding: SkSpacing.paddingMd,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // 2. Job Summary Card
                              InstallationJobSummaryCard(summary: data.jobSummary),
                              const SizedBox(height: SkSpacing.md),

                              // 3. Work Timer Card
                              WorkTimerCard(
                                timerData: data.timerData,
                                onStart: () {
                                  context.read<InstallationBloc>().add(
                                        StartWorkTimerEvent(orderId: widget.orderId),
                                      );
                                },
                                onPause: () {
                                  context.read<InstallationBloc>().add(
                                        PauseWorkTimerEvent(orderId: widget.orderId),
                                      );
                                },
                                onResume: () {
                                  context.read<InstallationBloc>().add(
                                        ResumeWorkTimerEvent(orderId: widget.orderId),
                                      );
                                },
                              ),
                              const SizedBox(height: SkSpacing.lg),
                            ],
                          ),
                        ),
                      ),

                      // 4. Frosted Bottom Action Bar ("Proceed to After Installation")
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
                                  text: 'Proceed to After Installation',
                                  isLoading: state is InstallationSubmittingState,
                                  onPressed: () async {
                                    final cleanCode = widget.orderId.replaceAll('#', '').trim();
                                    try {
                                      await sl<SecureStorageService>().write(
                                        key: 'job_timer_${widget.orderId}',
                                        value: '${data.timerData.elapsedSeconds}',
                                      );
                                      await sl<SecureStorageService>().write(
                                        key: 'job_stage_$cleanCode',
                                        value: 'afterPhotos',
                                      );
                                    } catch (_) {}
                                    if (context.mounted) {
                                      context.push(AppRoutes.afterPhotos, extra: widget.orderId);
                                    }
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

  InstallationData? _getInstallationData(InstallationState state) {
    if (state is InstallationLoadedState) return state.data;
    if (state is InstallationSavingState) return state.data;
    if (state is InstallationSavedState) return state.data;
    if (state is InstallationSubmittingState) return state.data;
    if (state is InstallationValidationErrorState) return state.data;
    return null;
  }
}
