import 'package:flutter/material.dart';
import '../../../../core/theme/sk_colors.dart';
import '../../../../core/theme/sk_spacing.dart';

class PasswordField extends StatefulWidget {
  final String labelText;
  final String hintText;
  final TextEditingController controller;
  final String? errorText;

  const PasswordField({
    super.key,
    required this.labelText,
    required this.hintText,
    required this.controller,
    this.errorText,
  });

  @override
  State<PasswordField> createState() => _PasswordFieldState();
}

class _PasswordFieldState extends State<PasswordField> {
  bool _obscureText = true;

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
      children: [
        Text(
          widget.labelText,
          style: Theme.of(context).textTheme.labelLarge?.copyWith(
                color: labelColor,
                fontWeight: FontWeight.w600,
              ),
        ),
        const SizedBox(height: SkSpacing.xs),
        TextField(
          controller: widget.controller,
          obscureText: _obscureText,
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: inputTextColor,
              ),
          decoration: InputDecoration(
            hintText: widget.hintText,
            hintStyle: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: hintColor,
                ),
            errorText: widget.errorText,
            prefixIcon: const Icon(Icons.lock_outline_rounded, color: SkColors.secondary),
            suffixIcon: IconButton(
              icon: Icon(
                _obscureText ? Icons.visibility_outlined : Icons.visibility_off_outlined,
                color: SkColors.secondary,
              ),
              onPressed: () {
                setState(() {
                  _obscureText = !_obscureText;
                });
              },
            ),
            filled: true,
            fillColor: fieldBg,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: SkSpacing.md,
              vertical: SkSpacing.sm,
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: fieldBorder),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: fieldBorder),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: SkColors.primary, width: 1.5),
            ),
            errorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: SkColors.error),
            ),
          ),
        ),
      ],
    );
  }
}
