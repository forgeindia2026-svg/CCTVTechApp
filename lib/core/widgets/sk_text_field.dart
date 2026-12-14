import 'package:flutter/material.dart';
import '../theme/sk_colors.dart';
import '../theme/sk_radius.dart';
import '../theme/sk_spacing.dart';

class SkTextField extends StatelessWidget {
  final String? labelText;
  final String? hintText;
  final TextEditingController? controller;
  final bool obscureText;
  final TextInputType keyboardType;
  final Widget? prefixIcon;
  final Widget? suffixIcon;
  final String? errorText;
  final ValueChanged<String>? onChanged;

  const SkTextField({
    super.key,
    this.labelText,
    this.hintText,
    this.controller,
    this.obscureText = false,
    this.keyboardType = TextInputType.text,
    this.prefixIcon,
    this.suffixIcon,
    this.errorText,
    this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final labelColor = isDark ? SkColors.onBackground : const Color(0xFF0F172A);
    final fieldBg = isDark ? SkColors.surface : const Color(0xFFF8FAFC);
    final fieldBorder = isDark ? SkColors.outline : const Color(0xFFCBD5E1);
    final inputTextColor = isDark ? Colors.white : const Color(0xFF0F172A);
    final hintColor = isDark ? SkColors.onSurfaceVariant : const Color(0xFF94A3B8);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (labelText != null) ...[
          Text(
            labelText!,
            style: Theme.of(context).textTheme.labelLarge?.copyWith(
                  color: labelColor,
                  fontWeight: FontWeight.w600,
                ),
          ),
          const SizedBox(height: SkSpacing.xs),
        ],
        TextField(
          controller: controller,
          obscureText: obscureText,
          keyboardType: keyboardType,
          onChanged: onChanged,
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: inputTextColor,
              ),
          decoration: InputDecoration(
            hintText: hintText,
            hintStyle: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: hintColor,
                ),
            errorText: errorText,
            prefixIcon: prefixIcon,
            suffixIcon: suffixIcon,
            filled: true,
            fillColor: fieldBg,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: SkSpacing.md,
              vertical: SkSpacing.sm,
            ),
            border: OutlineInputBorder(
              borderRadius: SkRadius.borderMd,
              borderSide: BorderSide(color: fieldBorder),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: SkRadius.borderMd,
              borderSide: BorderSide(color: fieldBorder),
            ),
            focusedBorder: const OutlineInputBorder(
              borderRadius: SkRadius.borderMd,
              borderSide: BorderSide(color: SkColors.primary, width: 1.5),
            ),
            errorBorder: const OutlineInputBorder(
              borderRadius: SkRadius.borderMd,
              borderSide: BorderSide(color: SkColors.error),
            ),
          ),
        ),
      ],
    );
  }
}
