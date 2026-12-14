import 'package:flutter/material.dart';
import '../../../../core/theme/sk_colors.dart';
import '../../../../core/theme/sk_radius.dart';
import '../../../../core/theme/sk_spacing.dart';
import '../../../../core/widgets/sk_glass_card.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/entities/technician_profile.dart';

class SettingsCard extends StatelessWidget {
  final ProfileSettings settings;
  final Function(bool enabled) onNotificationsToggled;
  final Function(String languageCode) onLanguageChanged;
  final Function(String themeMode) onThemeChanged;

  const SettingsCard({
    super.key,
    required this.settings,
    required this.onNotificationsToggled,
    required this.onLanguageChanged,
    required this.onThemeChanged,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return SkGlassCard(
      padding: SkSpacing.paddingMd,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.settings_outlined, color: SkColors.primary),
              const SizedBox(width: SkSpacing.xs),
              Text(
                l10n.settingsSection,
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: SkColors.primary,
                    ),
              ),
            ],
          ),
          const SizedBox(height: SkSpacing.sm),
          Divider(height: 1, color: SkColors.outlineVariant.withValues(alpha: 0.5)),
          const SizedBox(height: SkSpacing.sm),

          // 1. Push Notifications Toggle
          Material(
            type: MaterialType.transparency,
            child: SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(
                l10n.pushNotificationsToggle,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                      color: SkColors.onSurface,
                    ),
              ),
              subtitle: Text(
                l10n.pushNotificationsSubtitle,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: SkColors.onSurfaceVariant,
                      fontSize: 11,
                    ),
              ),
              value: settings.notificationsEnabled,
              onChanged: onNotificationsToggled,
              activeThumbColor: SkColors.primary,
            ),
          ),
          Divider(height: 1, color: SkColors.outlineVariant.withValues(alpha: 0.3)),

          // 2. Language Selector
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    const Icon(Icons.language_rounded, size: 18, color: SkColors.onSurfaceVariant),
                    const SizedBox(width: 8),
                    Text(
                      l10n.languageSettingLabel,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            fontWeight: FontWeight.w600,
                            color: SkColors.onSurface,
                          ),
                    ),
                  ],
                ),
                DropdownButton<String>(
                  value: settings.languageCode,
                  underline: const SizedBox.shrink(),
                  icon: const Icon(Icons.keyboard_arrow_down_rounded, color: SkColors.primary),
                  onChanged: (val) {
                    if (val != null) onLanguageChanged(val);
                  },
                  items: const [
                    DropdownMenuItem(value: 'en', child: Text('English (US)')),
                    DropdownMenuItem(value: 'es', child: Text('Español')),
                  ],
                ),
              ],
            ),
          ),
          Divider(height: 1, color: SkColors.outlineVariant.withValues(alpha: 0.3)),

          // 3. Theme Selector
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    const Icon(Icons.palette_outlined, size: 18, color: SkColors.onSurfaceVariant),
                    const SizedBox(width: 8),
                    Text(
                      l10n.themeSettingLabel,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            fontWeight: FontWeight.w600,
                            color: SkColors.onSurface,
                          ),
                    ),
                  ],
                ),
                DropdownButton<String>(
                  value: settings.themeMode,
                  underline: const SizedBox.shrink(),
                  icon: const Icon(Icons.keyboard_arrow_down_rounded, color: SkColors.primary),
                  onChanged: (val) {
                    if (val != null) onThemeChanged(val);
                  },
                  items: const [
                    DropdownMenuItem(value: 'System', child: Text('System Standard')),
                    DropdownMenuItem(value: 'Light', child: Text('Light Mode')),
                    DropdownMenuItem(value: 'Dark', child: Text('Dark Mode')),
                  ],
                ),
              ],
            ),
          ),
          Divider(height: 1, color: SkColors.outlineVariant.withValues(alpha: 0.5)),
          const SizedBox(height: SkSpacing.sm),

          // 4. App Info Section
          Text(
            l10n.appInfoSection,
            style: Theme.of(context).textTheme.labelMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                  color: SkColors.onSurfaceVariant,
                ),
          ),
          const SizedBox(height: 6),
          _buildInfoLink(
            context,
            title: l10n.privacyPolicyButton,
            icon: Icons.privacy_tip_outlined,
            onTap: () => _showTextModal(
              context,
              title: l10n.privacyPolicyButton,
              content: l10n.privacyPolicyContent,
            ),
          ),
          _buildInfoLink(
            context,
            title: l10n.termsConditionsButton,
            icon: Icons.description_outlined,
            onTap: () => _showTextModal(
              context,
              title: l10n.termsConditionsButton,
              content: l10n.termsConditionsContent,
            ),
          ),
          const SizedBox(height: 6),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                l10n.appVersionLabel,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: SkColors.onSurfaceVariant,
                    ),
              ),
              Text(
                settings.appVersion,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: SkColors.primary,
                    ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildInfoLink(
    BuildContext context, {
    required String title,
    required IconData icon,
    required VoidCallback onTap,
  }) {
    return Material(
      type: MaterialType.transparency,
      child: ListTile(
        contentPadding: EdgeInsets.zero,
        dense: true,
        leading: Icon(icon, size: 18, color: SkColors.primary),
        title: Text(
          title,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: SkColors.onSurface,
                fontWeight: FontWeight.w500,
              ),
        ),
        trailing: const Icon(Icons.chevron_right_rounded, size: 18, color: SkColors.onSurfaceVariant),
        onTap: onTap,
      ),
    );
  }

  void _showTextModal(
    BuildContext context, {
    required String title,
    required String content,
  }) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: const RoundedRectangleBorder(borderRadius: SkRadius.borderMd),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
        content: SingleChildScrollView(
          child: Text(content, style: const TextStyle(height: 1.4)),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }
}
