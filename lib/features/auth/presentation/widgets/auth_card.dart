import 'package:flutter/material.dart';
import '../../../../core/theme/sk_colors.dart';
import '../../../../core/theme/sk_radius.dart';
import '../../../../core/theme/sk_shadows.dart';
import '../../../../core/theme/sk_spacing.dart';

class AuthCard extends StatelessWidget {
  final Widget child;

  const AuthCard({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cardBg = isDark ? SkColors.surface : Colors.white;
    final cardBorder = isDark ? SkColors.outlineVariant : const Color(0xFFE2E8F0);

    return Container(
      padding: SkSpacing.paddingLg,
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: SkRadius.borderLg,
        border: Border.all(color: cardBorder),
        boxShadow: isDark
            ? const [SkShadows.md]
            : [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.05),
                  blurRadius: 16,
                  offset: const Offset(0, 4),
                ),
              ],
      ),
      child: child,
    );
  }
}
