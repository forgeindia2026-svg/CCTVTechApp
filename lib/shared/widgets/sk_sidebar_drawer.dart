import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../core/routes/app_routes.dart';
import '../../features/auth/presentation/bloc/auth_bloc.dart';
import '../../features/auth/presentation/bloc/auth_event.dart';
import '../../features/profile/presentation/widgets/logout_confirmation_dialog.dart';

class SkSidebarDrawer extends StatelessWidget {
  final String? currentRoute;
  final String technicianName;
  final String technicianId;
  final String role;

  const SkSidebarDrawer({
    super.key,
    this.currentRoute,
    this.technicianName = 'Technician',
    this.technicianId = 'SK-TECH',
    this.role = '',
  });

  @override
  Widget build(BuildContext context) {
    final String activeLocation = currentRoute ?? GoRouterState.of(context).matchedLocation;
    final double drawerWidth = (MediaQuery.of(context).size.width * 0.78).clamp(290.0, 320.0);
    final String initialLetter = technicianName.isNotEmpty ? technicianName[0] : 'K';

    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Drawer(
      width: drawerWidth,
      backgroundColor: Colors.transparent,
      elevation: 0,
      child: Container(
        decoration: BoxDecoration(
          color: isDark ? const Color(0xFF0F172A) : Colors.white,
          borderRadius: const BorderRadius.only(
            topRight: Radius.circular(24),
            bottomRight: Radius.circular(24),
          ),
          boxShadow: [
            BoxShadow(
              color: isDark ? Colors.black45 : Colors.black12,
              blurRadius: 20,
              offset: const Offset(4, 0),
            ),
          ],
        ),
        child: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 1. Header Section
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 20, 12, 20),
                child: Row(
                  children: [
                    // Brand Logo Icon Box
                    Container(
                      width: 48,
                      height: 48,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: isDark ? Colors.white.withValues(alpha: 0.2) : const Color(0xFFE2E8F0),
                          width: 1,
                        ),
                      ),
                      clipBehavior: Clip.antiAlias,
                      child: Padding(
                        padding: const EdgeInsets.all(4),
                        child: Image.asset(
                          'assets/images/sklogo1.jpeg',
                          fit: BoxFit.contain,
                          errorBuilder: (context, error, stackTrace) => Image.asset(
                            'assets/sklogo1.jpeg',
                            fit: BoxFit.contain,
                            errorBuilder: (_, __, ___) => const Icon(
                              Icons.security_rounded,
                              color: Color(0xFF38BDF8),
                              size: 26,
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 14),
                    // Brand Titles
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            'SK Technology',
                            style: TextStyle(
                              color: isDark ? Colors.white : const Color(0xFF0F172A),
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              letterSpacing: -0.2,
                            ),
                          ),
                          const SizedBox(height: 3),
                          const Text(
                            'CCTV SOLUTIONS',
                            style: TextStyle(
                              color: Color(0xFF38BDF8),
                              fontSize: 10.5,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 1.0,
                            ),
                          ),
                        ],
                      ),
                    ),
                    // Close Button
                    IconButton(
                      icon: Icon(
                        Icons.close_rounded,
                        color: isDark ? const Color(0xFF94A3B8) : const Color(0xFF64748B),
                        size: 22,
                      ),
                      onPressed: () {
                        Navigator.of(context).pop();
                      },
                      splashRadius: 22,
                    ),
                  ],
                ),
              ),

              Divider(
                color: isDark ? const Color(0x1AFFFFFF) : const Color(0xFFE2E8F0),
                height: 1,
                indent: 20,
                endIndent: 20,
              ),

              // 2. Main Scrollable Navigation Items
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                  children: [
                    const SizedBox(height: 12),
                    // Section Label: WORKFORCE PORTAL
                    Padding(
                      padding: const EdgeInsets.fromLTRB(6, 12, 6, 10),
                      child: Text(
                        'WORKFORCE PORTAL',
                        style: TextStyle(
                          color: isDark ? const Color(0xFF64748B) : const Color(0xFF94A3B8),
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 1.4,
                        ),
                      ),
                    ),

                    _SidebarMenuItem(
                      title: 'Dashboard',
                      icon: Icons.grid_view_rounded,
                      isSelected: activeLocation == AppRoutes.home,
                      onTap: () => _navigateTo(context, AppRoutes.home),
                      isDark: isDark,
                    ),
                    _SidebarMenuItem(
                      title: 'Jobs',
                      icon: Icons.business_center_rounded,
                      isSelected: activeLocation == AppRoutes.jobs,
                      onTap: () => _navigateTo(context, AppRoutes.jobs),
                      isDark: isDark,
                    ),
                    _SidebarMenuItem(
                      title: 'Performance Analytics',
                      icon: Icons.bar_chart_rounded,
                      isSelected: activeLocation == AppRoutes.performanceAnalytics,
                      onTap: () => _navigateTo(context, AppRoutes.performanceAnalytics),
                      isDark: isDark,
                    ),
                    _SidebarMenuItem(
                      title: 'Notifications',
                      icon: Icons.notifications_none_rounded,
                      isSelected: activeLocation == AppRoutes.notifications,
                      onTap: () => _navigateTo(context, AppRoutes.notifications),
                      isDark: isDark,
                    ),
                    _SidebarMenuItem(
                      title: 'Announcements',
                      icon: Icons.campaign_rounded,
                      isSelected: activeLocation == AppRoutes.announcements,
                      onTap: () => _navigateTo(context, AppRoutes.announcements),
                      isDark: isDark,
                    ),
                  ],
                ),
              ),

              // 3. Bottom Section: ACCOUNT & OPERATIONS + Profile + User Card
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const SizedBox(height: 8),
                    // Section 2 Label: ACCOUNT & OPERATIONS anchored right above profile
                    Padding(
                      padding: const EdgeInsets.fromLTRB(6, 4, 6, 8),
                      child: Text(
                        'ACCOUNT & OPERATIONS',
                        style: TextStyle(
                          color: isDark ? const Color(0xFF64748B) : const Color(0xFF94A3B8),
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 1.4,
                        ),
                      ),
                    ),
                    _SidebarMenuItem(
                      title: 'Profile',
                      icon: Icons.person_outline_rounded,
                      isSelected: activeLocation == AppRoutes.profile,
                      onTap: () => _navigateTo(context, AppRoutes.profile),
                      isDark: isDark,
                    ),
                    const SizedBox(height: 10),

                    // User Profile Card (from requested design)
                    Container(
                      padding: const EdgeInsets.all(12),
                      margin: const EdgeInsets.only(bottom: 12),
                      decoration: BoxDecoration(
                        color: isDark ? const Color(0xFF162032) : const Color(0xFFF8FAFC),
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(
                          color: isDark ? Colors.white.withValues(alpha: 0.08) : const Color(0xFFE2E8F0),
                          width: 1,
                        ),
                      ),
                      child: Row(
                        children: [
                          // Avatar initial green circle
                          Container(
                            width: 42,
                            height: 42,
                            decoration: const BoxDecoration(
                              color: Color(0xFF10B981), // Green avatar badge
                              shape: BoxShape.circle,
                            ),
                            child: Center(
                              child: Text(
                                initialLetter,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          // Technician Info
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  role.isNotEmpty ? '$technicianName ($role)' : technicianName,
                                  style: TextStyle(
                                    color: isDark ? Colors.white : const Color(0xFF0F172A),
                                    fontSize: 14,
                                    fontWeight: FontWeight.bold,
                                  ),
                                  overflow: TextOverflow.ellipsis,
                                ),
                                const SizedBox(height: 3),
                                Row(
                                  children: [
                                    const Icon(
                                      Icons.verified_user_rounded,
                                      color: Color(0xFF10B981),
                                      size: 13,
                                    ),
                                    const SizedBox(width: 4),
                                    Expanded(
                                      child: Text(
                                        technicianId,
                                        style: const TextStyle(
                                          color: Color(0xFF10B981),
                                          fontSize: 11,
                                          fontWeight: FontWeight.bold,
                                          letterSpacing: 0.4,
                                        ),
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                          // Logout action button
                          IconButton(
                            icon: Icon(
                              Icons.logout_rounded,
                              color: isDark ? const Color(0xFF94A3B8) : const Color(0xFF64748B),
                              size: 20,
                            ),
                            onPressed: () {
                              _confirmLogout(context);
                            },
                            splashRadius: 20,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _navigateTo(BuildContext context, String route, {Object? extra}) {
    Navigator.of(context).pop(); // Close sidebar drawer
    final currentMatched = GoRouterState.of(context).matchedLocation;
    if (currentMatched != route || extra != null) {
      context.go(route, extra: extra);
    }
  }

  void _confirmLogout(BuildContext context) {
    showDialog(
      context: context,
      builder: (dialogContext) => LogoutConfirmationDialog(
        onConfirmLogout: () {
          Navigator.of(context).pop(); // Close drawer
          try {
            context.read<AuthBloc>().add(const LogoutRequestedEvent());
          } catch (_) {}
          context.go(AppRoutes.login);
        },
      ),
    );
  }
}

class _SidebarMenuItem extends StatelessWidget {
  final String title;
  final IconData icon;
  final bool isSelected;
  final VoidCallback onTap;
  final bool isDark;

  const _SidebarMenuItem({
    required this.title,
    required this.icon,
    required this.isSelected,
    required this.onTap,
    this.isDark = true,
  });

  @override
  Widget build(BuildContext context) {
    final Color activeBgColor = isDark ? const Color(0xFF1E293B) : const Color(0xFFE2E8F0);
    const Color activeAccentColor = Color(0xFF10B981); // Emerald / cyan green indicator bar
    final Color activeTextColor = isDark ? Colors.white : const Color(0xFF0F172A);

    final Color inactiveTextColor = isDark ? const Color(0xFFCBD5E1) : const Color(0xFF475569);
    final Color inactiveIconColor = isDark ? const Color(0xFF94A3B8) : const Color(0xFF64748B);

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(14),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            height: 48,
            decoration: BoxDecoration(
              color: isSelected ? activeBgColor : Colors.transparent,
              borderRadius: BorderRadius.circular(14),
              border: isSelected
                  ? Border.all(color: isDark ? Colors.white.withValues(alpha: 0.08) : const Color(0xFFCBD5E1), width: 1)
                  : null,
              boxShadow: isSelected
                  ? [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: isDark ? 0.2 : 0.05),
                        blurRadius: 8,
                        offset: const Offset(0, 2),
                      ),
                    ]
                  : null,
            ),
            child: Row(
              children: [
                // Left Active Indicator Pill Bar
                AnimatedContainer(
                  duration: const Duration(milliseconds: 180),
                  width: 4.5,
                  height: 24,
                  margin: const EdgeInsets.only(left: 6),
                  decoration: BoxDecoration(
                    color: isSelected ? activeAccentColor : Colors.transparent,
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
                const SizedBox(width: 14),

                // MenuItem Icon
                Icon(
                  icon,
                  size: 22,
                  color: isSelected ? activeAccentColor : inactiveIconColor,
                ),
                const SizedBox(width: 16),

                // MenuItem Title Text
                Expanded(
                  child: Text(
                    title,
                    style: TextStyle(
                      color: isSelected ? activeTextColor : inactiveTextColor,
                      fontSize: 15,
                      fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                      letterSpacing: 0.1,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
