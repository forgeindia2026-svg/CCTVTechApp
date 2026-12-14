import 'package:flutter/material.dart';
import '../../../../core/theme/sk_colors.dart';
import '../../../../core/theme/sk_radius.dart';
import '../../../../core/theme/sk_spacing.dart';
import '../../../../core/widgets/sk_glass_card.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/entities/technician_profile.dart';

class ProfileHeaderCard extends StatelessWidget {
  final PersonalInfo personalInfo;
  final String role;
  final Function(bool isOnline) onStatusToggled;

  const ProfileHeaderCard({
    super.key,
    required this.personalInfo,
    required this.role,
    required this.onStatusToggled,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return SkGlassCard(
      padding: SkSpacing.paddingLg,
      child: Column(
        children: [
          Row(
            children: [
              Stack(
                children: [
                  CircleAvatar(
                    radius: 36,
                    backgroundColor: SkColors.primaryContainer,
                    backgroundImage: (personalInfo.avatar != null && personalInfo.avatar!.isNotEmpty)
                        ? NetworkImage(personalInfo.avatar!)
                        : null,
                    child: (personalInfo.avatar == null || personalInfo.avatar!.isEmpty)
                        ? Text(
                            personalInfo.fullName.isNotEmpty
                                ? personalInfo.fullName[0]
                                : 'T',
                            style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                                  color: SkColors.onPrimaryContainer,
                                  fontWeight: FontWeight.bold,
                                ),
                          )
                        : null,
                  ),
                  Positioned(
                    right: 2,
                    bottom: 2,
                    child: Container(
                      width: 16,
                      height: 16,
                      decoration: BoxDecoration(
                        color: personalInfo.isOnline ? SkColors.success : SkColors.secondary,
                        shape: BoxShape.circle,
                        border: Border.all(color: SkColors.surface, width: 2),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(width: SkSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      personalInfo.fullName,
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.bold,
                            color: SkColors.onSurface,
                          ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      role,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: SkColors.primary,
                            fontWeight: FontWeight.w600,
                          ),
                    ),
                    const SizedBox(height: 4),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: SkColors.surfaceVariant,
                        borderRadius: SkRadius.borderSm,
                      ),
                      child: Text(
                        'ID: ${personalInfo.id}',
                        style: Theme.of(context).textTheme.labelSmall?.copyWith(
                              color: SkColors.onSurfaceVariant,
                              fontWeight: FontWeight.bold,
                            ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: SkSpacing.md),
          Divider(height: 1, color: SkColors.outlineVariant.withValues(alpha: 0.5)),
          const SizedBox(height: SkSpacing.sm),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Icon(
                    personalInfo.isOnline ? Icons.sensors_rounded : Icons.sensors_off_rounded,
                    size: 18,
                    color: personalInfo.isOnline ? SkColors.success : SkColors.onSurfaceVariant,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    personalInfo.isOnline ? l10n.onlineStatus : l10n.offlineStatus,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: personalInfo.isOnline ? SkColors.success : SkColors.onSurfaceVariant,
                        ),
                  ),
                ],
              ),
              Switch(
                value: personalInfo.isOnline,
                onChanged: onStatusToggled,
                activeThumbColor: SkColors.success,
              ),
            ],
          ),
        ],
      ),
    );
  }
}
