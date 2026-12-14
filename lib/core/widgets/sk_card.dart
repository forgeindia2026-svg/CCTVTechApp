import 'package:flutter/material.dart';
import '../theme/sk_colors.dart';
import '../theme/sk_radius.dart';
import '../theme/sk_shadows.dart';
import '../theme/sk_spacing.dart';

class SkCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry? padding;
  final VoidCallback? onTap;
  final Color? backgroundColor;
  final Border? border;

  const SkCard({
    super.key,
    required this.child,
    this.padding,
    this.onTap,
    this.backgroundColor,
    this.border,
  });

  @override
  Widget build(BuildContext context) {
    final cardChild = Container(
      padding: padding ?? SkSpacing.paddingMd,
      decoration: BoxDecoration(
        color: backgroundColor ?? SkColors.surface,
        borderRadius: SkRadius.borderLg,
        border: border ?? Border.all(color: SkColors.outlineVariant),
        boxShadow: const [SkShadows.sm],
      ),
      child: child,
    );

    if (onTap != null) {
      return InkWell(
        onTap: onTap,
        borderRadius: SkRadius.borderLg,
        child: cardChild,
      );
    }

    return cardChild;
  }
}
