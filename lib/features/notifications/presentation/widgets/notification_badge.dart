import 'package:flutter/material.dart';
import '../../../../core/theme/sk_colors.dart';

class NotificationBadge extends StatelessWidget {
  final int count;
  final Widget child;
  final VoidCallback? onTap;

  const NotificationBadge({
    super.key,
    required this.count,
    required this.child,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        GestureDetector(
          onTap: onTap,
          child: child,
        ),
        if (count > 0)
          Positioned(
            right: -2,
            top: -2,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
              decoration: BoxDecoration(
                color: SkColors.error,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: SkColors.surface, width: 1.5),
              ),
              constraints: const BoxConstraints(minWidth: 16, minHeight: 16),
              child: Text(
                count > 99 ? '99+' : count.toString(),
                style: const TextStyle(
                  color: SkColors.onError,
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                ),
                textAlign: TextAlign.center,
              ),
            ),
          ),
      ],
    );
  }
}
