import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/di/injection_container.dart';
import '../../../../core/routes/app_routes.dart';
import '../../../../core/services/secure_storage_service.dart';
import '../../../../core/theme/sk_colors.dart';
import '../../../../core/theme/sk_radius.dart';
import '../../../../core/theme/sk_spacing.dart';
import '../../../../core/widgets/sk_button.dart';
import '../../../../core/widgets/sk_glass_card.dart';
import '../../../after_photos/domain/repositories/after_photos_repository.dart';
import '../../../before_photos/domain/repositories/before_photos_repository.dart';
import '../../../jobs/data/datasources/jobs_remote_datasource.dart';
import '../../../jobs/presentation/bloc/jobs_bloc.dart';

class WorkStatusScreen extends StatefulWidget {
  final String orderId;

  const WorkStatusScreen({
    super.key,
    required this.orderId,
  });

  @override
  State<WorkStatusScreen> createState() => _WorkStatusScreenState();
}

class _WorkStatusScreenState extends State<WorkStatusScreen> {
  String _selectedStatus = 'IN_PROGRESS'; // 'IN_PROGRESS' or 'COMPLETED'
  final TextEditingController _notesController = TextEditingController();
  bool _isSubmitting = false;

  int _jobDurationSeconds = 0;
  String _jobDurationFormatted = '00:00';
  num _calculatedHours = 0;

  @override
  void initState() {
    super.initState();
    _loadJobDuration();
  }

  Future<void> _loadJobDuration() async {
    try {
      final val = await sl<SecureStorageService>().read(key: 'job_timer_${widget.orderId}');
      if (val != null && val.isNotEmpty) {
        final secs = int.tryParse(val) ?? 0;
        if (secs > 0) {
          setState(() {
            _jobDurationSeconds = secs;
            final hours = secs ~/ 3600;
            final minutes = (secs % 3600) ~/ 60;
            final seconds = secs % 60;
            if (hours > 0) {
              _jobDurationFormatted = '${hours}h ${minutes}m ${seconds}s';
              _calculatedHours = double.parse((secs / 3600.0).toStringAsFixed(1));
            } else if (minutes > 0) {
              _jobDurationFormatted = '${minutes}m ${seconds}s';
              _calculatedHours = double.parse((secs / 3600.0).toStringAsFixed(2));
            } else {
              _jobDurationFormatted = '${seconds}s';
              _calculatedHours = double.parse((secs / 3600.0).toStringAsFixed(2));
            }
          });
        }
      }
    } catch (_) {}
  }

  @override
  void dispose() {
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _submitWorkStatus() async {
    final notes = _notesController.text.trim();
    if (notes.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please describe what work was completed today.'),
          backgroundColor: SkColors.error,
        ),
      );
      return;
    }

    setState(() {
      _isSubmitting = true;
    });

    try {
      final jobsDataSource = sl<JobsRemoteDataSource>();
      final isCompleted = _selectedStatus == 'COMPLETED';

      final success = await jobsDataSource.submitDailyReport(
        jobCode: widget.orderId,
        status: isCompleted ? 'COMPLETED' : 'IN_PROGRESS',
        workDescription: notes,
        hoursWorked: _calculatedHours > 0 ? _calculatedHours : (_jobDurationSeconds > 0 ? (_jobDurationSeconds / 3600.0) : 1),
      );

      if (mounted) {
        setState(() {
          _isSubmitting = false;
        });

        if (success) {
          final cleanCode = widget.orderId.replaceAll('#', '').trim();
          final secureStorage = sl<SecureStorageService>();

          if (!isCompleted) {
            // 🔄 Next visit MUST start fresh from Stage 1: Before Photos!
            await secureStorage.write(key: 'job_session_reset_$cleanCode', value: 'true');
            await secureStorage.write(key: 'job_stage_$cleanCode', value: 'beforePhotos');

            // Increment session visit counter
            final currentCountStr = await secureStorage.read(key: 'job_session_count_$cleanCode') ?? '1';
            final nextCount = (int.tryParse(currentCountStr) ?? 1) + 1;
            await secureStorage.write(key: 'job_session_count_$cleanCode', value: nextCount.toString());

            // Clear photo stores so next visit has empty capture slots
            if (sl.isRegistered<BeforePhotosRepository>()) {
              await sl<BeforePhotosRepository>().resetSession(widget.orderId);
            }
            if (sl.isRegistered<AfterPhotosRepository>()) {
              await sl<AfterPhotosRepository>().resetSession(widget.orderId);
            }

            // Reset job timer
            await secureStorage.delete(key: 'job_timer_${widget.orderId}');
          } else {
            await secureStorage.delete(key: 'job_session_reset_$cleanCode');
            await secureStorage.delete(key: 'job_stage_$cleanCode');
            await secureStorage.delete(key: 'job_visit_before_photos_$cleanCode');
            await secureStorage.delete(key: 'job_visit_after_photos_$cleanCode');
            await secureStorage.delete(key: 'job_timer_${widget.orderId}');
          }

          if (!mounted) return;

          try {
            BlocProvider.of<JobsBloc>(context).add(LoadJobsEvent());
          } catch (_) {}

          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                isCompleted
                    ? 'Job marked completed! Submitted for Admin Approval.'
                    : 'Work saved as In Progress! Next visit will start fresh from Before Photos.',
              ),
              backgroundColor: SkColors.success,
              duration: const Duration(seconds: 3),
            ),
          );
          context.go(AppRoutes.jobs);
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Failed to submit status. Please try again.'),
              backgroundColor: SkColors.error,
            ),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isSubmitting = false;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: ${e.toString()}'),
            backgroundColor: SkColors.error,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final todayFormatted = '${now.day} ${_getMonthName(now.month)} ${now.year}';

    return Scaffold(
      backgroundColor: SkColors.background,
      appBar: AppBar(
        backgroundColor: SkColors.surface,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded, color: Colors.white),
          onPressed: () {
            if (context.canPop()) {
              context.pop();
            } else {
              context.go(AppRoutes.jobs);
            }
          },
        ),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Daily Work Status',
              style: TextStyle(
                color: Colors.white,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            Text(
              '${widget.orderId} • Stage 4 of 4',
              style: TextStyle(
                color: SkColors.onSurfaceVariant.withValues(alpha: 0.8),
                fontSize: 12,
              ),
            ),
          ],
        ),
      ),
      body: Stack(
        children: [
          // Ambient Glow
          Positioned(
            top: -40,
            right: -30,
            child: Container(
              width: 200,
              height: 200,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: (_selectedStatus == 'COMPLETED' ? SkColors.success : SkColors.warning).withValues(alpha: 0.12),
              ),
            ),
          ),

          SafeArea(
            child: Column(
              children: [
                Expanded(
                  child: SingleChildScrollView(
                    padding: SkSpacing.paddingMd,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // 1. Date & Job Header Card
                        SkGlassCard(
                          padding: SkSpacing.paddingMd,
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'JOB REFERENCE',
                                    style: TextStyle(
                                      color: SkColors.onSurfaceVariant,
                                      fontSize: 11,
                                      fontWeight: FontWeight.w600,
                                      letterSpacing: 0.5,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    widget.orderId,
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ],
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                                decoration: BoxDecoration(
                                  color: SkColors.surfaceVariant.withValues(alpha: 0.6),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Row(
                                  children: [
                                    const Icon(Icons.calendar_today_rounded, size: 14, color: SkColors.primary),
                                    const SizedBox(width: 6),
                                    Text(
                                      todayFormatted,
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 12,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: SkSpacing.lg),

                        // 2. Status Selection Header
                        const Text(
                          'Select Today\'s Work Status',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: SkSpacing.sm),

                        // Option 1: In Progress
                        _buildStatusOption(
                          statusKey: 'IN_PROGRESS',
                          title: 'In Progress (Work Continues)',
                          subtitle: 'Today\'s work is done, but installation will continue next day.',
                          icon: Icons.hourglass_top_rounded,
                          accentColor: SkColors.warning,
                        ),
                        const SizedBox(height: SkSpacing.sm),

                        // Option 2: Completed
                        _buildStatusOption(
                          statusKey: 'COMPLETED',
                          title: 'Work Completed (Ready for Approval)',
                          subtitle: 'All installation and setup completed. Send to Admin for final approval.',
                          icon: Icons.check_circle_rounded,
                          accentColor: SkColors.success,
                        ),
                        const SizedBox(height: SkSpacing.lg),

                        // 3. Work Description
                        const Text(
                          'Work Done Today *',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 15,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: SkSpacing.xs),
                        TextField(
                          controller: _notesController,
                          maxLines: 4,
                          style: const TextStyle(color: Colors.white, fontSize: 14),
                          decoration: InputDecoration(
                            hintText: 'Describe today\'s work (e.g. 4 cameras wired, NVR positioned, remaining 2 cameras tomorrow)...',
                            hintStyle: TextStyle(color: SkColors.onSurfaceVariant.withValues(alpha: 0.6)),
                            filled: true,
                            fillColor: SkColors.surface,
                            border: OutlineInputBorder(
                              borderRadius: SkRadius.borderMd,
                              borderSide: BorderSide(color: SkColors.outlineVariant),
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: SkRadius.borderMd,
                              borderSide: BorderSide(color: SkColors.outlineVariant),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: SkRadius.borderMd,
                              borderSide: const BorderSide(color: SkColors.primary, width: 2),
                            ),
                          ),
                        ),
                        const SizedBox(height: SkSpacing.lg),

                        // 4. Job Duration (Auto-Calculated from Work Timer)
                        Container(
                          padding: SkSpacing.paddingMd,
                          decoration: BoxDecoration(
                            color: SkColors.surfaceVariant.withValues(alpha: 0.3),
                            borderRadius: SkRadius.borderMd,
                            border: Border.all(color: SkColors.outlineVariant),
                          ),
                          child: Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(10),
                                decoration: BoxDecoration(
                                  color: SkColors.primary.withValues(alpha: 0.15),
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(Icons.timer_outlined, color: SkColors.primary, size: 22),
                              ),
                              const SizedBox(width: SkSpacing.md),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Text(
                                      'Time Spent on this Job',
                                      style: TextStyle(
                                        color: Colors.white,
                                        fontSize: 14,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      _jobDurationSeconds > 0
                                          ? _jobDurationFormatted
                                          : 'Timer tracked on installation screen',
                                      style: const TextStyle(
                                        color: SkColors.primary,
                                        fontSize: 15,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                decoration: BoxDecoration(
                                  color: SkColors.success.withValues(alpha: 0.15),
                                  borderRadius: SkRadius.borderSm,
                                  border: Border.all(color: SkColors.success.withValues(alpha: 0.4)),
                                ),
                                child: const Text(
                                  'Auto Logged',
                                  style: TextStyle(
                                    color: SkColors.success,
                                    fontSize: 11,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: SkSpacing.xl),
                      ],
                    ),
                  ),
                ),

                // 5. Submit Action Bar
                ClipRRect(
                  child: BackdropFilter(
                    filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
                    child: Container(
                      padding: SkSpacing.paddingMd,
                      decoration: BoxDecoration(
                        color: SkColors.surface.withValues(alpha: 0.9),
                        border: Border(top: BorderSide(color: Colors.white.withValues(alpha: 0.2))),
                      ),
                      child: SafeArea(
                        top: false,
                        child: SizedBox(
                          width: double.infinity,
                          child: SkButton(
                            text: _selectedStatus == 'COMPLETED'
                                ? 'Submit for Admin Approval'
                                : 'Save Today\'s Progress (In Progress)',
                            isLoading: _isSubmitting,
                            onPressed: _submitWorkStatus,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatusOption({
    required String statusKey,
    required String title,
    required String subtitle,
    required IconData icon,
    required Color accentColor,
  }) {
    final isSelected = _selectedStatus == statusKey;

    return InkWell(
      onTap: () {
        setState(() {
          _selectedStatus = statusKey;
        });
      },
      borderRadius: SkRadius.borderMd,
      child: Container(
        padding: SkSpacing.paddingMd,
        decoration: BoxDecoration(
          color: isSelected ? accentColor.withValues(alpha: 0.15) : SkColors.surface,
          borderRadius: SkRadius.borderMd,
          border: Border.all(
            color: isSelected ? accentColor : SkColors.outlineVariant,
            width: isSelected ? 2 : 1,
          ),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: isSelected ? accentColor.withValues(alpha: 0.2) : SkColors.surfaceVariant,
                shape: BoxShape.circle,
              ),
              child: Icon(
                icon,
                size: 20,
                color: isSelected ? accentColor : SkColors.onSurfaceVariant,
              ),
            ),
            const SizedBox(width: SkSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      color: isSelected ? Colors.white : SkColors.onSurface,
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: TextStyle(
                      color: SkColors.onSurfaceVariant,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
            Radio<String>(
              value: statusKey,
              groupValue: _selectedStatus,
              activeColor: accentColor,
              onChanged: (val) {
                if (val != null) setState(() => _selectedStatus = val);
              },
            ),
          ],
        ),
      ),
    );
  }

  String _getMonthName(int month) {
    const months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
    return (month >= 1 && month <= 12) ? months[month - 1] : '';
  }
}
