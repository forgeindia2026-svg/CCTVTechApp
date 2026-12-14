import 'package:flutter/material.dart';
import '../../../../core/theme/sk_colors.dart';
import '../../../../core/theme/sk_radius.dart';
import '../../../../core/theme/sk_spacing.dart';
import '../../../../l10n/app_localizations.dart';

class LogoutConfirmationDialog extends StatelessWidget {
  final VoidCallback onConfirmLogout;

  const LogoutConfirmationDialog({
    super.key,
    required this.onConfirmLogout,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final dialogBg = isDark ? const Color(0xFF1E293B) : Colors.white;
    final titleColor = isDark ? Colors.white : const Color(0xFF0F172A);
    final messageColor = isDark ? Colors.white70 : const Color(0xFF64748B);
    final cancelButtonColor = isDark ? Colors.white70 : const Color(0xFF475569);

    return AlertDialog(
      shape: const RoundedRectangleBorder(borderRadius: SkRadius.borderMd),
      backgroundColor: dialogBg,
      title: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: SkColors.error.withValues(alpha: 0.12),
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.logout_rounded, color: SkColors.error),
          ),
          const SizedBox(width: SkSpacing.sm),
          Expanded(
            child: Text(
              l10n.logoutConfirmationTitle,
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: titleColor,
                  ),
            ),
          ),
        ],
      ),
      content: Text(
        l10n.logoutConfirmationMessage,
        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: messageColor,
            ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(
            l10n.cancelButton,
            style: TextStyle(color: cancelButtonColor),
          ),
        ),
        ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: SkColors.error,
            foregroundColor: Colors.white,
            shape: const RoundedRectangleBorder(borderRadius: SkRadius.borderSm),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          ),
          onPressed: () {
            Navigator.of(context).pop();
            onConfirmLogout();
          },
          child: Text(
            l10n.logoutButton,
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
        ),
      ],
    );
  }
}
