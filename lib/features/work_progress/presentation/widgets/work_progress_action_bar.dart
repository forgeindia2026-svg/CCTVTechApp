import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/routes/app_routes.dart';
import '../../../../core/theme/sk_colors.dart';
import '../../../../core/theme/sk_spacing.dart';
import '../../domain/entities/work_progress_data.dart';

class WorkProgressActionBar extends StatelessWidget {
  final WorkStatus workStatus;
  final InstallationStage currentStage;
  final String orderId;
  final bool isSubTechnician;
  final String mainTechnicianName;
  final VoidCallback onStartWork;
  final VoidCallback onPauseWork;
  final VoidCallback onResumeWork;
  final VoidCallback? onReturn;

  const WorkProgressActionBar({
    super.key,
    required this.workStatus,
    required this.currentStage,
    required this.orderId,
    this.isSubTechnician = false,
    this.mainTechnicianName = '',
    required this.onStartWork,
    required this.onPauseWork,
    required this.onResumeWork,
    this.onReturn,
  });

  @override
  Widget build(BuildContext context) {
    // If assigned as a Sub-Technician, submission of report is handled by Main Tech
    if (isSubTechnician) {
      return Container(
        padding: SkSpacing.paddingMd,
        decoration: const BoxDecoration(
          color: SkColors.surface,
          border: Border(top: BorderSide(color: SkColors.outlineVariant)),
        ),
        child: SafeArea(
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 16),
            decoration: BoxDecoration(
              color: const Color(0xFF0F172A),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: const Color(0xFF3B82F6).withValues(alpha: 0.4)),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.check_circle_rounded, color: Color(0xFF10B981), size: 18),
                const SizedBox(width: 8),
                Text(
                  mainTechnicianName.isNotEmpty
                      ? 'Report managed by Main Tech ($mainTechnicianName)'
                      : 'Report managed by Main Technician',
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    return Container(
      padding: SkSpacing.paddingMd,
      decoration: const BoxDecoration(
        color: SkColors.surface,
        border: Border(top: BorderSide(color: SkColors.outlineVariant)),
      ),
      child: SafeArea(
        child: _buildStageNavigationButton(context),
      ),
    );
  }

  Widget _buildStageNavigationButton(BuildContext context) {
    String label;
    IconData icon;
    String route;

    switch (currentStage) {
      case InstallationStage.beforeInstallation:
        label = 'Go to Before Photos';
        icon = Icons.camera_alt_rounded;
        route = AppRoutes.beforePhotos;
        break;
      case InstallationStage.installation:
      case InstallationStage.afterInstallation:
      case InstallationStage.testing:
        label = 'Go to After Photos';
        icon = Icons.photo_camera_back_rounded;
        route = AppRoutes.afterPhotos;
        break;
      case InstallationStage.workStatus:
      case InstallationStage.completion:
      case InstallationStage.inspection:
        label = 'Submit Daily Work Status';
        icon = Icons.task_alt_rounded;
        route = AppRoutes.workStatus;
        break;
    }

    return SizedBox(
      width: double.infinity,
      child: ElevatedButton.icon(
        onPressed: () async {
          await context.push(route, extra: orderId);
          onReturn?.call();
        },
        icon: Icon(icon, size: 18),
        label: Text(
          label,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        style: ElevatedButton.styleFrom(
          backgroundColor: SkColors.primary,
          foregroundColor: SkColors.onPrimary,
          padding: const EdgeInsets.symmetric(vertical: 12),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        ),
      ),
    );
  }

}
