import 'package:flutter/material.dart';
import '../theme/sk_colors.dart';
import '../theme/sk_spacing.dart';

class SkEmptyState extends StatelessWidget {
  final String title;
  final String message;
  final IconData icon;

  const SkEmptyState({
    super.key,
    required this.title,
    required this.message,
    this.icon = Icons.inbox_outlined,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final titleColor = isDark ? Colors.white : const Color(0xFF0F172A);
    final messageColor = isDark ? SkColors.onSurfaceVariant : const Color(0xFF64748B);
    final iconColor = isDark ? SkColors.secondary : const Color(0xFF94A3B8);

    return Center(
      child: Padding(
        padding: SkSpacing.paddingLg,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: 56,
              color: iconColor,
            ),
            const SizedBox(height: SkSpacing.md),
            Text(
              title,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    color: titleColor,
                    fontWeight: FontWeight.bold,
                  ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: SkSpacing.xs),
            Text(
              message,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: messageColor,
                  ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
