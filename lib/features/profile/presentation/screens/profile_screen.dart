import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/di/injection_container.dart';
import '../../../../core/network/api_client.dart';
import '../../../../core/routes/app_routes.dart';
import '../../../../core/services/secure_storage_service.dart';
import '../../../../core/theme/sk_colors.dart';
import '../../../../core/theme/sk_spacing.dart';
import '../../../../core/theme/theme_manager.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/widgets/technician_bottom_navigation.dart';
import '../../../auth/presentation/bloc/auth_bloc.dart';
import '../../../auth/presentation/bloc/auth_event.dart';
import '../../domain/entities/technician_profile.dart';
import '../bloc/profile_bloc.dart';
import '../bloc/profile_event.dart';
import '../bloc/profile_state.dart';
import '../widgets/logout_confirmation_dialog.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  int _announcementCount = 0;
  double _myMonthlyEarnings = 0.0;
  int _myCompletedJobs = 0;

  // Live attendance stats (this month)
  bool _presentToday = false;
  int _presentDays = 0;
  int _workingDays = 0;

  // Live leaderboard stats
  int? _myRank;
  int _totalTechs = 0;

  int get _attendancePercent =>
      _workingDays > 0 ? ((_presentDays / _workingDays) * 100).round().clamp(0, 100) : 0;

  @override
  void initState() {
    super.initState();
    context.read<ProfileBloc>().add(const FetchProfileDataEvent());
    _fetchLiveProfileStats();
    _fetchAttendanceStats();
  }

  /// Strict identity match: only by user ID (or exact full-name match when ID missing).
  /// Never use `contains` — "kathir" must NOT match "kathiresan sk".
  bool _isSameTech({
    required String myId,
    required String myName,
    required String otherId,
    required String otherName,
  }) {
    if (myId.isNotEmpty && otherId.isNotEmpty) return myId == otherId;
    if (otherId.isEmpty && myName.isNotEmpty && otherName.isNotEmpty) {
      return myName == otherName;
    }
    return false;
  }

  double _readEarnings(dynamic t) {
    final e = t['monthlyEarnings'] ?? t['totalEarnings'] ?? t['earnings'];
    return e is num ? e.toDouble() : 0.0;
  }

  Future<void> _fetchLiveProfileStats() async {
    try {
      final apiClient = sl<ApiClient>();
      final secureStorage = sl<SecureStorageService>();
      final creds = await Future.wait([
        secureStorage.read(key: AppConstants.userIdKey),
        secureStorage.read(key: AppConstants.userNameKey),
      ]);
      final myId = (creds[0] ?? '').trim();
      final myName = (creds[1] ?? '').toLowerCase().trim();

      // Fetch lightweight earnings statement + technicians list instead of 1.6MB /dashboard
      int completedCount = 0;
      double thisMonthEarnings = 0.0;
      int? rank;
      int totalTechsCount = 0;

      final results = await Future.wait([
        apiClient.get('/jobs/technician-earnings-statement', queryParameters: {
          if (myId.isNotEmpty) 'id': myId,
          if (myName.isNotEmpty) 'name': myName,
        }).then<dynamic>((v) => v).catchError((_) => null),
        apiClient.get('/auth/technicians').then<dynamic>((v) => v).catchError((_) => null),
      ]);

      final earnRes = results[0];
      if (earnRes != null && earnRes.statusCode == 200 && earnRes.data != null && earnRes.data['success'] == true) {
        final eData = earnRes.data['data'] ?? {};
        thisMonthEarnings = (eData['thisMonthEarnings'] as num?)?.toDouble() ?? 0.0;
        completedCount = (eData['thisMonthJobsCount'] as num?)?.toInt() ?? 0;
      }

      final techRes = results[1];
      if (techRes != null && techRes.statusCode == 200 && techRes.data != null) {
        final techs = (techRes.data['data'] as List<dynamic>? ?? [])
            .whereType<Map>()
            .toList();
        totalTechsCount = techs.length;
        final sorted = [...techs]..sort((a, b) => _readEarnings(b).compareTo(_readEarnings(a)));
        for (int i = 0; i < sorted.length; i++) {
          final t = sorted[i];
          final tId = (t['id'] ?? t['_id'] ?? '').toString().trim();
          final tName = (t['name']?.toString() ?? '').toLowerCase().trim();
          if (_isSameTech(myId: myId, myName: myName, otherId: tId, otherName: tName)) {
            final liveEarnings = _readEarnings(t);
            rank = liveEarnings > 0 ? i + 1 : null;
            break;
          }
        }
      }

      if (mounted) {
        setState(() {
          _myMonthlyEarnings = thisMonthEarnings;
          _myCompletedJobs = completedCount;
          _myRank = rank;
          _totalTechs = totalTechsCount;
        });
      }
    } catch (_) {}
  }

  /// Computes this month's attendance % from real punch-in records.
  Future<void> _fetchAttendanceStats() async {
    try {
      final apiClient = sl<ApiClient>();
      final secureStorage = sl<SecureStorageService>();
      final creds = await Future.wait([
        secureStorage.read(key: AppConstants.userSessionKey),
        secureStorage.read(key: AppConstants.userIdKey),
      ]);
      final email = (creds[0] ?? '').trim();
      final myId = (creds[1] ?? '').trim();
      if (email.isEmpty && myId.isEmpty) return;

      final res = await apiClient.get('/attendance', queryParameters: {
        if (email.isNotEmpty) 'email': email,
        if (myId.isNotEmpty) 'technicianId': myId,
      });
      if (res.statusCode != 200 || res.data is! List) return;

      final now = DateTime.now();
      final todayKey = '${now.year}-${now.month}-${now.day}';
      final Set<String> presentDates = {};

      for (final r in res.data as List) {
        if (r is! Map) continue;
        // Strict ownership check when the record carries identity fields
        final recEmail = (r['email'] ?? '').toString().trim().toLowerCase();
        final recTechId = (r['technicianId'] ?? '').toString().trim();
        final ownsByEmail = email.isNotEmpty && (recEmail == email.toLowerCase() || recTechId == email);
        final ownsById = myId.isNotEmpty && recTechId == myId;
        if ((recEmail.isNotEmpty || recTechId.isNotEmpty) && !ownsByEmail && !ownsById) continue;

        DateTime? d = DateTime.tryParse((r['date'] ?? '').toString());
        d ??= DateTime.tryParse((r['checkInTimestamp'] ?? '').toString())?.toLocal();
        if (d == null) continue;
        if (d.year == now.year && d.month == now.month) {
          presentDates.add('${d.year}-${d.month}-${d.day}');
        }
      }

      // Working days so far this month (Mon–Sat, Sundays off)
      int working = 0;
      for (int day = 1; day <= now.day; day++) {
        if (DateTime(now.year, now.month, day).weekday != DateTime.sunday) working++;
      }

      if (mounted) {
        setState(() {
          _presentToday = presentDates.contains(todayKey);
          _presentDays = presentDates.length;
          _workingDays = working;
        });
      }
    } catch (_) {}
  }

  void _onBottomNavTapped(int index) {
    switch (index) {
      case 0:
        context.go(AppRoutes.home);
        break;
      case 1:
        context.go(AppRoutes.jobs);
        break;
      case 2:
        context.go(AppRoutes.chat);
        break;
      case 3:
        context.go(AppRoutes.reports);
        break;
      case 4:
        break; // Already on Profile
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (didPop) return;
        if (context.canPop()) {
          context.pop();
        } else {
          context.go(AppRoutes.home);
        }
      },
      child: Builder(
        builder: (context) {
          final isDark = Theme.of(context).brightness == Brightness.dark;

          return Scaffold(
            backgroundColor: Theme.of(context).scaffoldBackgroundColor,
            appBar: AppBar(
              backgroundColor: isDark ? const Color(0xFF1E2638) : Colors.white,
              elevation: 0,
              leading: IconButton(
                icon: Icon(Icons.arrow_back_rounded, color: isDark ? Colors.white : const Color(0xFF0F172A)),
                onPressed: () {
                  if (context.canPop()) {
                    context.pop();
                  } else {
                    context.go(AppRoutes.home);
                  }
                },
              ),
              title: Text(
                l10n.profileTitle,
                style: TextStyle(
                  color: isDark ? Colors.white : const Color(0xFF0F172A),
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              actions: [
                IconButton(
                  icon: Icon(Icons.notifications_none_rounded, color: isDark ? Colors.white : const Color(0xFF0F172A)),
                  onPressed: () => context.push(AppRoutes.notifications),
                  tooltip: 'Notifications',
                ),
              ],
            ),
        body: BlocBuilder<ProfileBloc, ProfileState>(
          builder: (context, state) {
            if (state is ProfileLoadingState || state is ProfileInitialState) {
              return const Center(child: CircularProgressIndicator(color: SkColors.primary));
            }

            if (state is ProfileErrorState) {
              return Center(
                child: Padding(
                  padding: SkSpacing.paddingMd,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.error_outline_rounded, size: 48, color: SkColors.error),
                      const SizedBox(height: SkSpacing.sm),
                      Text(
                        state.message,
                        style: const TextStyle(color: SkColors.error),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: SkSpacing.md),
                      ElevatedButton(
                        onPressed: () => context.read<ProfileBloc>().add(const FetchProfileDataEvent()),
                        child: Text(l10n.retry),
                      ),
                    ],
                  ),
                ),
              );
            }

            if (state is ProfileLoadedState) {
              final profile = state.profile;
              return RefreshIndicator(
                color: SkColors.primary,
                onRefresh: () async {
                  context.read<ProfileBloc>().add(const FetchProfileDataEvent());
                  await Future.wait([_fetchLiveProfileStats(), _fetchAttendanceStats()]);
                },
                child: SingleChildScrollView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // 1. Amazon / Flipkart Style Top User Banner Card
                      _buildUserHeaderCard(context, profile),
                      const SizedBox(height: 16),

                      // 2. Section: WORK & EARNINGS
                      _buildSectionLabel('WORK & PAYOUTS'),
                      const SizedBox(height: 6),
                      _buildGroupedCard([
                        _buildMenuTile(
                          icon: Icons.currency_rupee_rounded,
                          iconColor: SkColors.success,
                          title: "This Month's Earnings",
                          subtitle: "₹${_myMonthlyEarnings.toInt()} • ${DateFormat('MMM yyyy').format(DateTime.now())} Payout",
                          trailingBadge: '₹${_myMonthlyEarnings.toInt()}',
                          badgeColor: SkColors.success,
                          onTap: () => context.push(
                            AppRoutes.earningsBreakdown,
                            extra: {
                              'monthlyEarnings': _myMonthlyEarnings,
                              'todayEarnings': 0.0,
                            },
                          ),
                        ),
                        _buildDivider(),
                        _buildMenuTile(
                          icon: Icons.how_to_reg_rounded,
                          iconColor: SkColors.primary,
                          title: 'Attendance & Duty Status',
                          subtitle: '${_presentToday ? 'Present Today' : 'Not Punched In Today'} • $_presentDays/$_workingDays Days ($_attendancePercent%)',
                          trailingBadge: _presentToday ? 'Present' : 'Absent',
                          badgeColor: _presentToday ? SkColors.primary : SkColors.warning,
                          onTap: () => context.push(AppRoutes.attendanceDuty),
                        ),
                        _buildDivider(),
                        _buildMenuTile(
                          icon: Icons.history_rounded,
                          iconColor: SkColors.tertiary,
                          title: 'Job History & Work Done',
                          subtitle: '$_myCompletedJobs Completed CCTV Installations',
                          trailingBadge: '$_myCompletedJobs Jobs',
                          badgeColor: SkColors.tertiary,
                          onTap: () => context.push(AppRoutes.jobs),
                        ),
                        _buildDivider(),
                        _buildMenuTile(
                          icon: Icons.receipt_long_rounded,
                          iconColor: const Color(0xFFF97316),
                          title: 'My Expenses & Claims',
                          subtitle: 'Claim petrol, tools, food & view reimbursement history',
                          trailingBadge: 'Claims',
                          badgeColor: const Color(0xFFF97316),
                          onTap: () => context.push(AppRoutes.expenses),
                        ),
                      ]),
                      const SizedBox(height: 18),

                      // 4. Section: TECHNICIAN TOOLS & ENGAGEMENT
                      _buildSectionLabel('TECHNICIAN TOOLS'),
                      const SizedBox(height: 6),
                      _buildGroupedCard([
                        _buildMenuTile(
                          icon: Icons.qr_code_scanner_rounded,
                          iconColor: SkColors.primary,
                          title: 'QR & Barcode Scanner',
                          subtitle: 'Scan camera serial numbers & job barcodes',
                          onTap: () => context.push(AppRoutes.qrCodes),
                        ),
                        _buildDivider(),
                        _buildMenuTile(
                          icon: Icons.emoji_events_rounded,
                          iconColor: SkColors.warning,
                          title: 'Leadership Board',
                          subtitle: _myRank != null
                              ? 'Rank #$_myRank of $_totalTechs • ₹${_myMonthlyEarnings.toInt()} earned'
                              : 'Not ranked yet • Complete jobs to enter',
                          trailingBadge: _myRank != null ? 'Rank #$_myRank' : null,
                          badgeColor: SkColors.warning,
                          onTap: () => context.push(AppRoutes.leaderboard),
                        ),
                        _buildDivider(),
                        _buildMenuTile(
                          icon: Icons.campaign_rounded,
                          iconColor: const Color(0xFFF472B6), // Rose accent
                          title: 'Announcements & Notices',
                          subtitle: 'Company broadcasts & festive incentives',
                          trailingBadge: _announcementCount > 0 ? '$_announcementCount New' : null,
                          badgeColor: const Color(0xFFF472B6),
                          onTap: () => context.push(AppRoutes.announcements),
                        ),
                        _buildDivider(),
                        _buildMenuTile(
                          icon: Icons.notifications_none_rounded,
                          iconColor: const Color(0xFF818CF8), // Violet
                          title: 'Notifications & Alerts',
                          subtitle: 'Assigned jobs & approval messages',
                          onTap: () => context.push(AppRoutes.notifications),
                        ),
                      ]),
                      const SizedBox(height: 18),

                      // 5. Section: ACCOUNT & PROFILE
                      _buildSectionLabel('ACCOUNT & PROFILE'),
                      const SizedBox(height: 6),
                      _buildGroupedCard([
                        _buildMenuTile(
                          icon: Icons.person_outline_rounded,
                          iconColor: SkColors.primary,
                          title: 'Personal Information',
                          subtitle: 'Phone, email, assigned service region',
                          onTap: () => _showPersonalInfoModal(context, profile.personalInfo),
                        ),
                        _buildDivider(),
                        _buildMenuTile(
                          icon: Icons.badge_outlined,
                          iconColor: SkColors.tertiary,
                          title: 'Professional & Certifications',
                          subtitle: 'Skills, experience, CCTV certification level',
                          onTap: () => _showProfessionalInfoModal(context, profile.professionalInfo),
                        ),
                        _buildDivider(),
                        ValueListenableBuilder<ThemeMode>(
                          valueListenable: ThemeManager.themeModeNotifier,
                          builder: (context, currentMode, _) {
                            final isDarkNow = currentMode == ThemeMode.dark;
                            return _buildMenuTile(
                              icon: isDarkNow ? Icons.dark_mode_rounded : Icons.light_mode_rounded,
                              iconColor: isDarkNow ? const Color(0xFF38BDF8) : const Color(0xFFF59E0B),
                              title: 'Theme & Appearance',
                              subtitle: isDarkNow ? 'Dark Mode 🌙 (Tap to switch)' : 'Light Mode ☀️ (Tap to switch)',
                              trailingBadge: isDarkNow ? 'Dark 🌙' : 'Light ☀️',
                              badgeColor: isDarkNow ? const Color(0xFF38BDF8) : const Color(0xFFF59E0B),
                              onTap: () => _showThemeSelectionModal(context),
                            );
                          },
                        ),
                        _buildDivider(),
                        _buildMenuTile(
                          icon: Icons.tune_rounded,
                          iconColor: SkColors.secondary,
                          title: 'App Information',
                          subtitle: 'Version 2.4.0 • Build 108',
                          onTap: () => _showSettingsModal(context, profile.settings),
                        ),
                      ]),
                      const SizedBox(height: 18),

                      // 6. Logout Tile
                      _buildGroupedCard([
                        InkWell(
                          onTap: () => _showLogoutConfirmation(context),
                          borderRadius: BorderRadius.circular(16),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                            child: Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(8),
                                  decoration: BoxDecoration(
                                    color: SkColors.error.withValues(alpha: 0.15),
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  child: const Icon(Icons.logout_rounded, color: SkColors.error, size: 20),
                                ),
                                const SizedBox(width: 14),
                                const Expanded(
                                  child: Text(
                                    'Log Out',
                                    style: TextStyle(
                                      color: SkColors.error,
                                      fontSize: 15,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                                const Icon(Icons.chevron_right_rounded, color: SkColors.error, size: 20),
                              ],
                            ),
                          ),
                        ),
                      ]),

                      const SizedBox(height: 20),
                      Center(
                        child: Text(
                          'SK Technology v2.4.0 (Build 108)',
                          style: TextStyle(
                            color: isDark ? Colors.white.withValues(alpha: 0.3) : const Color(0xFF94A3B8),
                            fontSize: 11,
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                    ],
                  ),
                ),
              );
            }

            return const SizedBox.shrink();
          },
        ),
        bottomNavigationBar: TechnicianBottomNavigation(
          currentIndex: 4,
          onTap: _onBottomNavTapped,
        ),
      );
        },
      ),
    );
  }

  // --- AMAZON / FLIPKART STYLE COMPONENTS ---

  Widget _buildUserHeaderCard(BuildContext context, TechnicianProfile profile) {
    final personal = profile.personalInfo;
    final initialLetter = personal.fullName.isNotEmpty ? personal.fullName[0].toUpperCase() : 'T';
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1E2638) : Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: isDark ? Colors.white12 : const Color(0xFFE2E8F0)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: isDark ? 0.2 : 0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            children: [
              // Avatar
              CircleAvatar(
                radius: 32,
                backgroundColor: SkColors.primary.withValues(alpha: 0.2),
                child: Text(
                  initialLetter,
                  style: const TextStyle(
                    color: SkColors.primary,
                    fontSize: 26,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              const SizedBox(width: 14),
              // User Details
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      personal.fullName,
                      style: TextStyle(
                        color: isDark ? Colors.white : const Color(0xFF0F172A),
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${profile.professionalInfo.role} • ID: ${personal.id}',
                      style: const TextStyle(
                        color: SkColors.primary,
                        fontSize: 11.5,
                        fontWeight: FontWeight.w600,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      personal.email,
                      style: TextStyle(
                        color: isDark ? SkColors.secondary : const Color(0xFF64748B),
                        fontSize: 11,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Divider(color: isDark ? Colors.white12 : const Color(0xFFE2E8F0), height: 1),
          const SizedBox(height: 10),

          // Duty Toggle Pill Row
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Container(
                    width: 8,
                    height: 8,
                    decoration: BoxDecoration(
                      color: personal.isOnline ? SkColors.success : SkColors.warning,
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 6),
                  Text(
                    personal.isOnline ? 'Active / On-Duty' : 'Offline / Away',
                    style: TextStyle(
                      color: personal.isOnline ? SkColors.success : SkColors.warning,
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
              Transform.scale(
                scale: 0.8,
                child: Switch(
                  value: personal.isOnline,
                  activeThumbColor: SkColors.success,
                  onChanged: (val) {
                    context.read<ProfileBloc>().add(ToggleAvailabilityStatusEvent(val));
                  },
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSectionLabel(String text) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Padding(
      padding: const EdgeInsets.only(left: 4),
      child: Text(
        text,
        style: TextStyle(
          color: isDark ? SkColors.secondary : const Color(0xFF64748B),
          fontSize: 11,
          fontWeight: FontWeight.w700,
          letterSpacing: 1.1,
        ),
      ),
    );
  }

  Widget _buildGroupedCard(List<Widget> children) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1E2638) : Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: isDark ? Colors.white12 : const Color(0xFFE2E8F0)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: isDark ? 0.15 : 0.03),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(children: children),
    );
  }

  Widget _buildMenuTile({
    required IconData icon,
    required Color iconColor,
    required String title,
    required String subtitle,
    String? trailingBadge,
    Color? badgeColor,
    required VoidCallback onTap,
  }) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: iconColor.withValues(alpha: 0.14),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, color: iconColor, size: 20),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      color: isDark ? Colors.white : const Color(0xFF0F172A),
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: TextStyle(
                      color: isDark ? SkColors.secondary : const Color(0xFF64748B),
                      fontSize: 11.5,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            if (trailingBadge != null) ...[
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: (badgeColor ?? SkColors.primary).withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: (badgeColor ?? SkColors.primary).withValues(alpha: 0.3)),
                ),
                child: Text(
                  trailingBadge,
                  style: TextStyle(
                    color: badgeColor ?? SkColors.primary,
                    fontSize: 10.5,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              const SizedBox(width: 6),
            ],
            Icon(Icons.chevron_right_rounded, color: isDark ? Colors.white38 : const Color(0xFF94A3B8), size: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildDivider() {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Divider(color: isDark ? Colors.white10 : const Color(0xFFF1F5F9), height: 1, indent: 52);
  }

  // --- DETAILS BOTTOM SHEETS ---

  void _showThemeSelectionModal(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final currentMode = ThemeManager.currentThemeMode;

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: isDark ? const Color(0xFF1E2638) : Colors.white,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: isDark ? Colors.white24 : const Color(0xFFCBD5E1),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Icon(
                  Icons.palette_rounded,
                  color: isDark ? const Color(0xFF38BDF8) : SkColors.primary,
                  size: 22,
                ),
                const SizedBox(width: 10),
                Text(
                  'Theme & Appearance',
                  style: TextStyle(
                    color: isDark ? Colors.white : const Color(0xFF0F172A),
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              'Choose your preferred visual theme for the technician app',
              style: TextStyle(
                color: isDark ? SkColors.secondary : const Color(0xFF64748B),
                fontSize: 12,
              ),
            ),
            const SizedBox(height: 16),
            _themeOptionTile(
              ctx,
              icon: Icons.dark_mode_rounded,
              title: 'Dark Mode 🌙',
              subtitle: 'Sleek dark obsidian theme, easier on battery',
              isSelected: currentMode == ThemeMode.dark,
              onTap: () async {
                await ThemeManager.setThemeMode(ThemeMode.dark);
                if (ctx.mounted) Navigator.pop(ctx);
              },
              isDark: isDark,
            ),
            const SizedBox(height: 8),
            _themeOptionTile(
              ctx,
              icon: Icons.light_mode_rounded,
              title: 'Light Mode ☀️',
              subtitle: 'Crisp, high-contrast light slate theme',
              isSelected: currentMode == ThemeMode.light,
              onTap: () async {
                await ThemeManager.setThemeMode(ThemeMode.light);
                if (ctx.mounted) Navigator.pop(ctx);
              },
              isDark: isDark,
            ),
            const SizedBox(height: 8),
            _themeOptionTile(
              ctx,
              icon: Icons.settings_brightness_rounded,
              title: 'System Default ⚙️',
              subtitle: 'Follow your mobile device theme setting',
              isSelected: currentMode == ThemeMode.system,
              onTap: () async {
                await ThemeManager.setThemeMode(ThemeMode.system);
                if (ctx.mounted) Navigator.pop(ctx);
              },
              isDark: isDark,
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }

  Widget _themeOptionTile(
    BuildContext context, {
    required IconData icon,
    required String title,
    required String subtitle,
    required bool isSelected,
    required VoidCallback onTap,
    required bool isDark,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: isSelected
              ? SkColors.primary.withValues(alpha: 0.12)
              : (isDark ? Colors.white.withValues(alpha: 0.04) : const Color(0xFFF8FAFC)),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: isSelected
                ? SkColors.primary
                : (isDark ? Colors.white12 : const Color(0xFFE2E8F0)),
            width: isSelected ? 1.5 : 1,
          ),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: isSelected ? SkColors.primary : (isDark ? Colors.white10 : const Color(0xFFE2E8F0)),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(
                icon,
                color: isSelected ? Colors.white : (isDark ? Colors.white70 : const Color(0xFF475569)),
                size: 20,
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      color: isDark ? Colors.white : const Color(0xFF0F172A),
                      fontSize: 14,
                      fontWeight: isSelected ? FontWeight.bold : FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: TextStyle(
                      color: isDark ? SkColors.secondary : const Color(0xFF64748B),
                      fontSize: 11.5,
                    ),
                  ),
                ],
              ),
            ),
            if (isSelected)
              const Icon(Icons.check_circle_rounded, color: SkColors.primary, size: 22),
          ],
        ),
      ),
    );
  }

  void _showPersonalInfoModal(BuildContext context, PersonalInfo info) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: isDark ? const Color(0xFF1E2638) : Colors.white,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: isDark ? Colors.white24 : const Color(0xFFCBD5E1),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              'Personal Information',
              style: TextStyle(
                color: isDark ? Colors.white : const Color(0xFF0F172A),
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            Divider(color: isDark ? Colors.white12 : const Color(0xFFE2E8F0)),
            _sheetRow('Technician Name', info.fullName, isDark: isDark),
            _sheetRow('Technician ID', info.id, isDark: isDark),
            _sheetRow('Email', info.email, isDark: isDark),
            _sheetRow('Phone Number', info.phone.isNotEmpty ? info.phone : '+91 98450 12345', isDark: isDark),
            _sheetRow('Assigned Service Area', info.assignedServiceArea, isDark: isDark),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }

  void _showProfessionalInfoModal(BuildContext context, ProfessionalInfo info) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: isDark ? const Color(0xFF1E2638) : Colors.white,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: isDark ? Colors.white24 : const Color(0xFFCBD5E1),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              'Professional Details',
              style: TextStyle(
                color: isDark ? Colors.white : const Color(0xFF0F172A),
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            Divider(color: isDark ? Colors.white12 : const Color(0xFFE2E8F0)),
            _sheetRow('Role', info.role, isDark: isDark),
            _sheetRow('Experience', info.experience, isDark: isDark),
            _sheetRow('Skills', info.skills.join(', '), isDark: isDark),
            _sheetRow('Certifications', info.certifications.join(', '), isDark: isDark),
            _sheetRow('Workload Status', info.currentWorkloadStatus, isDark: isDark),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }

  void _showSettingsModal(BuildContext context, ProfileSettings settings) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: isDark ? const Color(0xFF1E2638) : Colors.white,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: isDark ? Colors.white24 : const Color(0xFFCBD5E1),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              'App Settings',
              style: TextStyle(
                color: isDark ? Colors.white : const Color(0xFF0F172A),
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            Divider(color: isDark ? Colors.white12 : const Color(0xFFE2E8F0)),
            _sheetRow('Language', 'English', isDark: isDark),
            _sheetRow('Theme Mode', settings.themeMode, isDark: isDark),
            _sheetRow('App Version', settings.appVersion, isDark: isDark),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }

  static Widget _sheetRow(String title, String value, {bool isHighlight = false, bool isNegative = false, required bool isDark}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            title,
            style: TextStyle(
              color: isDark ? SkColors.secondary : const Color(0xFF64748B),
              fontSize: 13,
            ),
          ),
          Text(
            value,
            style: TextStyle(
              color: isNegative
                  ? SkColors.error
                  : isHighlight
                      ? SkColors.success
                      : (isDark ? Colors.white : const Color(0xFF0F172A)),
              fontSize: isHighlight ? 16 : 13,
              fontWeight: isHighlight ? FontWeight.bold : FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  void _showLogoutConfirmation(BuildContext context) {
    showDialog(
      context: context,
      builder: (dialogContext) {
        return LogoutConfirmationDialog(
          onConfirmLogout: () {
            context.read<AuthBloc>().add(const LogoutRequestedEvent());
          },
        );
      },
    );
  }
}
