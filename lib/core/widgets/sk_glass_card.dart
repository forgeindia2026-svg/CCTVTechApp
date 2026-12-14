import 'dart:ui';
import 'package:flutter/material.dart';
import '../theme/sk_radius.dart';
import '../theme/sk_spacing.dart';

class SkGlassCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry? padding;
  final EdgeInsetsGeometry? margin;
  final double blurAmount;
  final Color? backgroundColor;
  final Color? borderColor;
  final double borderWidth;
  final BorderRadius? borderRadius;
  final VoidCallback? onTap;

  const SkGlassCard({
    super.key,
    required this.child,
    this.padding,
    this.margin,
    this.blurAmount = 25.0,
    this.backgroundColor,
    this.borderColor,
    this.borderWidth = 1.0,
    this.borderRadius,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final effectiveRadius = borderRadius ?? SkRadius.borderXl; // 24px Squircle
    final defaultBg = isDark ? Colors.white.withValues(alpha: 0.14) : Colors.white;
    final defaultBorder = isDark ? Colors.white.withValues(alpha: 0.22) : const Color(0xFFE2E8F0);

    Widget content = ClipRRect(
      borderRadius: effectiveRadius,
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: blurAmount, sigmaY: blurAmount),
        child: Container(
          padding: padding ?? SkSpacing.paddingMd,
          decoration: BoxDecoration(
            color: backgroundColor ?? defaultBg,
            borderRadius: effectiveRadius,
            border: Border.all(
              color: borderColor ?? defaultBorder,
              width: borderWidth,
            ),
            boxShadow: [
              BoxShadow(
                color: isDark
                    ? Colors.black.withValues(alpha: 0.20)
                    : const Color(0xFF0F172A).withValues(alpha: 0.05),
                blurRadius: isDark ? 20 : 12,
                spreadRadius: 1,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: child,
        ),
      ),
    );

    if (margin != null) {
      content = Padding(padding: margin!, child: content);
    }

    if (onTap != null) {
      return InkWell(
        onTap: onTap,
        borderRadius: effectiveRadius,
        child: content,
      );
    }

    return content;
  }
}
