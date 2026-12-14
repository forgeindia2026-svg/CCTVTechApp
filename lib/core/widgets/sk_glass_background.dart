import 'package:flutter/material.dart';
import '../theme/sk_colors.dart';

class SkGlassBackground extends StatelessWidget {
  final Widget child;

  const SkGlassBackground({
    super.key,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Stack(
      children: [
        // 1. Base Canvas Background
        Container(
          color: isDark ? SkColors.background : const Color(0xFFF1F5F9),
        ),

        if (isDark) ...[
          // 2. Warm Amber Top-Right Ambient Glow
          Positioned(
            top: -100,
            right: -80,
            child: Container(
              width: 320,
              height: 320,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    const Color(0xFF9A3412).withValues(alpha: 0.35), // Warm Amber Glow
                    Colors.transparent,
                  ],
                  radius: 0.7,
                ),
              ),
            ),
          ),

          // 3. Deep Emerald Bottom-Left Ambient Glow
          Positioned(
            bottom: -120,
            left: -80,
            child: Container(
              width: 350,
              height: 350,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    const Color(0xFF065F46).withValues(alpha: 0.40), // Deep Emerald Glow
                    Colors.transparent,
                  ],
                  radius: 0.7,
                ),
              ),
            ),
          ),
        ] else ...[
          // Light Mode subtle ambient sky blue & teal glow
          Positioned(
            top: -100,
            right: -80,
            child: Container(
              width: 320,
              height: 320,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    const Color(0xFF38BDF8).withValues(alpha: 0.12),
                    Colors.transparent,
                  ],
                  radius: 0.7,
                ),
              ),
            ),
          ),
          Positioned(
            bottom: -120,
            left: -80,
            child: Container(
              width: 350,
              height: 350,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    const Color(0xFF0D9488).withValues(alpha: 0.08),
                    Colors.transparent,
                  ],
                  radius: 0.7,
                ),
              ),
            ),
          ),
        ],

        // 4. Content Body
        Positioned.fill(child: child),
      ],
    );
  }
}
