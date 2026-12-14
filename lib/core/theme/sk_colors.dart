import 'package:flutter/material.dart';

abstract class SkColors {
  // OS Control Center Ambient Base
  static const Color background = Color(0xFF111723); // Deep Obsidian Canvas
  static const Color onBackground = Color(0xFFFFFFFF);

  static const Color surface = Color(0xFF1E2638); // Frosted Card Base
  static const Color onSurface = Color(0xFFFFFFFF); // Pure White Text
  static const Color surfaceVariant = Color(0xFF2A344A);
  static const Color onSurfaceVariant = Color(0xB3FFFFFF); // 70% White Text

  // Control Center Primary Accents
  static const Color primary = Color(0xFF38BDF8); // Sky Blue 400
  static const Color onPrimary = Color(0xFF0F172A);
  static const Color primaryContainer = Color(0xFF1E293B);
  static const Color onPrimaryContainer = Color(0xFFFFFFFF);

  static const Color secondary = Color(0xFF94A3B8); // Cool Gray
  static const Color onSecondary = Color(0xFFFFFFFF);
  static const Color secondaryContainer = Color(0xFF263147);
  static const Color onSecondaryContainer = Color(0xFFFFFFFF);

  static const Color tertiary = Color(0xFF2DD4BF); // Mint Teal
  static const Color onTertiary = Color(0xFF0F172A);

  static const Color outline = Color(0x38FFFFFF); // 22% White Rim
  static const Color outlineVariant = Color(0x24FFFFFF); // 14% White Divider

  static const Color success = Color(0xFF10B981); // Emerald 500
  static const Color onSuccess = Color(0xFFFFFFFF);

  static const Color warning = Color(0xFFF59E0B); // Amber 500
  static const Color onWarning = Color(0xFF0F172A);

  static const Color error = Color(0xFFEF4444); // Crimson Red
  static const Color onError = Color(0xFFFFFFFF);

  static const Color info = Color(0xFF2563EB); // Control Center Blue
}
