import 'package:flutter/material.dart';
import '../../core/theme/sk_colors.dart';
import '../../core/theme/sk_radius.dart';
import '../../core/theme/sk_spacing.dart';

class PlaceholderScreen extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;

  const PlaceholderScreen({
    super.key,
    required this.title,
    required this.subtitle,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(title),
      ),
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: SkSpacing.paddingLg,
            child: Container(
              padding: SkSpacing.paddingXl,
              decoration: BoxDecoration(
                color: SkColors.surface,
                borderRadius: SkRadius.borderLg,
                border: Border.all(color: SkColors.outlineVariant),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    icon,
                    size: 64,
                    color: SkColors.secondary,
                  ),
                  const SizedBox(height: SkSpacing.md),
                  Text(
                    title,
                    style: Theme.of(context).textTheme.titleLarge,
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: SkSpacing.xs),
                  Text(
                    subtitle,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: SkColors.onSurfaceVariant,
                        ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class SplashScreenPlaceholder extends StatelessWidget {
  const SplashScreenPlaceholder({super.key});

  @override
  Widget build(BuildContext context) {
    return const PlaceholderScreen(
      title: 'SK Technology',
      subtitle: 'Technician Portal Initializing...',
      icon: Icons.security_rounded,
    );
  }
}

class LoginScreenPlaceholder extends StatelessWidget {
  const LoginScreenPlaceholder({super.key});

  @override
  Widget build(BuildContext context) {
    return const PlaceholderScreen(
      title: 'Login',
      subtitle: 'Authentication Module Placeholder',
      icon: Icons.lock_outline_rounded,
    );
  }
}

class ForgotPasswordScreenPlaceholder extends StatelessWidget {
  const ForgotPasswordScreenPlaceholder({super.key});

  @override
  Widget build(BuildContext context) {
    return const PlaceholderScreen(
      title: 'Forgot Password',
      subtitle: 'Password Reset Module Placeholder',
      icon: Icons.lock_reset_rounded,
    );
  }
}

class HomeScreenPlaceholder extends StatelessWidget {
  const HomeScreenPlaceholder({super.key});

  @override
  Widget build(BuildContext context) {
    return const PlaceholderScreen(
      title: 'Home Dashboard',
      subtitle: 'Dashboard Module Placeholder',
      icon: Icons.dashboard_rounded,
    );
  }
}

class OrdersScreenPlaceholder extends StatelessWidget {
  const OrdersScreenPlaceholder({super.key});

  @override
  Widget build(BuildContext context) {
    return const PlaceholderScreen(
      title: 'Orders',
      subtitle: 'Service Orders Module Placeholder',
      icon: Icons.assignment_outlined,
    );
  }
}

class OrderDetailsScreenPlaceholder extends StatelessWidget {
  const OrderDetailsScreenPlaceholder({super.key});

  @override
  Widget build(BuildContext context) {
    return const PlaceholderScreen(
      title: 'Order Details',
      subtitle: 'Order Details Module Placeholder',
      icon: Icons.receipt_long_rounded,
    );
  }
}

class WorkProgressScreenPlaceholder extends StatelessWidget {
  const WorkProgressScreenPlaceholder({super.key});

  @override
  Widget build(BuildContext context) {
    return const PlaceholderScreen(
      title: 'Work Progress',
      subtitle: 'Work Progress Module Placeholder',
      icon: Icons.build_circle_outlined,
    );
  }
}

class ReportsScreenPlaceholder extends StatelessWidget {
  const ReportsScreenPlaceholder({super.key});

  @override
  Widget build(BuildContext context) {
    return const PlaceholderScreen(
      title: 'Reports',
      subtitle: 'Installation Reports Module Placeholder',
      icon: Icons.analytics_outlined,
    );
  }
}

class NotificationsScreenPlaceholder extends StatelessWidget {
  const NotificationsScreenPlaceholder({super.key});

  @override
  Widget build(BuildContext context) {
    return const PlaceholderScreen(
      title: 'Notifications',
      subtitle: 'Notifications Module Placeholder',
      icon: Icons.notifications_none_rounded,
    );
  }
}

class ChatScreenPlaceholder extends StatelessWidget {
  const ChatScreenPlaceholder({super.key});

  @override
  Widget build(BuildContext context) {
    return const PlaceholderScreen(
      title: 'Support Chat',
      subtitle: 'Field Support Chat Placeholder',
      icon: Icons.chat_bubble_outline_rounded,
    );
  }
}

class ProfileScreenPlaceholder extends StatelessWidget {
  const ProfileScreenPlaceholder({super.key});

  @override
  Widget build(BuildContext context) {
    return const PlaceholderScreen(
      title: 'Technician Profile',
      subtitle: 'Profile Module Placeholder',
      icon: Icons.person_outline_rounded,
    );
  }
}

class InstallationScreenPlaceholder extends StatelessWidget {
  const InstallationScreenPlaceholder({super.key});

  @override
  Widget build(BuildContext context) {
    return const PlaceholderScreen(
      title: 'Installation Execution',
      subtitle: 'Installation Execution Module Placeholder',
      icon: Icons.build_circle_rounded,
    );
  }
}

class AfterPhotosScreenPlaceholder extends StatelessWidget {
  const AfterPhotosScreenPlaceholder({super.key});

  @override
  Widget build(BuildContext context) {
    return const PlaceholderScreen(
      title: 'After Photos',
      subtitle: 'After Installation Photos Module Placeholder',
      icon: Icons.add_a_photo_outlined,
    );
  }
}

class CompletionScreenPlaceholder extends StatelessWidget {
  const CompletionScreenPlaceholder({super.key});

  @override
  Widget build(BuildContext context) {
    return const PlaceholderScreen(
      title: 'Work Completion',
      subtitle: 'Work Completion & Customer Sign-off Module Placeholder',
      icon: Icons.task_alt_rounded,
    );
  }
}



