import 'package:flutter/material.dart';
import '../theme/sk_colors.dart';
import '../theme/sk_radius.dart';
import '../theme/sk_spacing.dart';

class SkButton extends StatelessWidget {
  final String text;
  final VoidCallback? onPressed;
  final bool isLoading;
  final bool isOutlined;

  const SkButton({
    super.key,
    required this.text,
    this.onPressed,
    this.isLoading = false,
    this.isOutlined = false,
  });

  @override
  Widget build(BuildContext context) {
    if (isOutlined) {
      return OutlinedButton(
        onPressed: isLoading ? null : onPressed,
        style: OutlinedButton.styleFrom(
          foregroundColor: SkColors.primary,
          side: BorderSide(color: SkColors.primary.withValues(alpha: 0.5), width: 1.2),
          shape: const RoundedRectangleBorder(borderRadius: SkRadius.borderMd),
          padding: const EdgeInsets.symmetric(
            horizontal: SkSpacing.lg,
            vertical: SkSpacing.md,
          ),
        ),
        child: _buildChild(context, SkColors.primary),
      );
    }

    return ElevatedButton(
      onPressed: isLoading ? null : onPressed,
      style: ElevatedButton.styleFrom(
        backgroundColor: SkColors.primary,
        foregroundColor: SkColors.onPrimary,
        shape: const RoundedRectangleBorder(borderRadius: SkRadius.borderMd),
        padding: const EdgeInsets.symmetric(
          horizontal: SkSpacing.lg,
          vertical: SkSpacing.md,
        ),
      ),
      child: _buildChild(context, SkColors.onPrimary),
    );
  }

  Widget _buildChild(BuildContext context, Color color) {
    if (isLoading) {
      return SizedBox(
        height: 20,
        width: 20,
        child: CircularProgressIndicator(
          strokeWidth: 2,
          valueColor: AlwaysStoppedAnimation<Color>(color),
        ),
      );
    }
    return Text(text);
  }
}
