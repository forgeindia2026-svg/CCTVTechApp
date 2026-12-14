import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/routes/app_routes.dart';
import '../../../../core/theme/sk_colors.dart';
import '../../../../core/theme/sk_spacing.dart';
import '../../../../l10n/app_localizations.dart';

class QuickActionGrid extends StatelessWidget {
  final String? orderId;

  const QuickActionGrid({super.key, this.orderId});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return GridView.count(
      crossAxisCount: 3,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisSpacing: SkSpacing.xs,
      mainAxisSpacing: SkSpacing.xs,
      childAspectRatio: 0.9,
      children: [        _buildAction(
          context,
          label: l10n.actionBeforePhotos,
          icon: Icons.camera_alt_outlined,
          onTap: () => context.push(AppRoutes.beforePhotos, extra: orderId),
        ),
        _buildAction(
          context,
          label: l10n.stageInspection,
          icon: Icons.search_rounded,
          onTap: () => context.push(AppRoutes.inspection, extra: orderId),
        ),
      ],
    );
  }

  Widget _buildAction(
    BuildContext context, {
    required String label,
    required IconData icon,
    required VoidCallback onTap,
  }) {
    return Material(
      color: SkColors.surface,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: SkSpacing.paddingSm,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: SkColors.outlineVariant),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 26, color: SkColors.primary),
              const SizedBox(height: SkSpacing.xs),
              Text(
                label,
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
