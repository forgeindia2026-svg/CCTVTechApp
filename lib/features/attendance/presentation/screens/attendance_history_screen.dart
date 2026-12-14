import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:audioplayers/audioplayers.dart';

import '../../../../core/constants/app_config.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/di/injection_container.dart';
import '../../../../core/network/api_client.dart';
import '../../../../core/routes/app_routes.dart';
import '../../../../core/services/secure_storage_service.dart';
import '../../../../core/theme/sk_colors.dart';
import '../../../../core/theme/sk_radius.dart';
import '../../../../core/theme/sk_spacing.dart';
import '../../../../core/widgets/sk_empty_state.dart';
import '../../../../core/widgets/sk_error_state.dart';
import '../../../../core/widgets/sk_glass_card.dart';
import '../../../../core/widgets/sk_loading_indicator.dart';
import '../../../../shared/widgets/sk_sidebar_drawer.dart';
import '../../../../shared/widgets/technician_bottom_navigation.dart';
import '../../domain/entities/attendance_entity.dart';
import '../bloc/attendance_bloc.dart';
import '../bloc/attendance_event.dart';
import '../bloc/attendance_state.dart';
import 'punch_out_modal.dart';

/// Data model for Field Work Reports submitted on jobs
class FieldReportItem {
  final String id;
  final String jobCode;
  final String customerName;
  final String location;
  final String date;
  final String time;
  final String jobStatus;
  final String workDescription;
  final List<String> beforePhotos;
  final List<String> afterPhotos;
  final String technicianName;
  final String technicianId;
  final int dayNumber;
  final bool isMultiDay;
  final String createdAt;

  FieldReportItem({
    required this.id,
    required this.jobCode,
    required this.customerName,
    required this.location,
    required this.date,
    required this.time,
    required this.jobStatus,
    required this.workDescription,
    required this.beforePhotos,
    required this.afterPhotos,
    required this.technicianName,
    this.technicianId = '',
    this.dayNumber = 1,
    this.isMultiDay = false,
    required this.createdAt,
  });

  factory FieldReportItem.fromJson(Map<String, dynamic> json) {
    List<String> parsePhotos(dynamic raw) {
      if (raw is List) {
        return raw.map((e) {
          if (e is String) return e;
          if (e is Map) return e['url']?.toString() ?? e['imageUrl']?.toString() ?? '';
          return e.toString();
        }).where((url) => url.isNotEmpty).toList();
      }
      return [];
    }

    return FieldReportItem(
      id: json['_id']?.toString() ?? json['id']?.toString() ?? '',
      jobCode: json['jobCode']?.toString() ?? 'JOB-ORDER',
      customerName: json['customerName']?.toString() ?? 'Customer Site',
      location: json['location']?.toString() ?? 'Service Location',
      date: json['date']?.toString() ?? '',
      time: json['time']?.toString() ?? '',
      jobStatus: json['jobStatus']?.toString() ?? json['status']?.toString() ?? 'IN_PROGRESS',
      workDescription: json['workDescription']?.toString() ?? '',
      beforePhotos: parsePhotos(json['beforePhotos']),
      afterPhotos: parsePhotos(json['afterPhotos']),
      technicianName: json['technicianName']?.toString() ?? 'Field Technician',
      technicianId: json['technicianId']?.toString() ?? '',
      dayNumber: (json['dayNumber'] is num) ? (json['dayNumber'] as num).toInt() : 1,
      isMultiDay: json['isMultiDay'] == true,
      createdAt: json['createdAt']?.toString() ?? '',
    );
  }
}

class AttendanceHistoryScreen extends StatefulWidget {
  const AttendanceHistoryScreen({super.key});

  @override
  State<AttendanceHistoryScreen> createState() => _AttendanceHistoryScreenState();
}

class _AttendanceHistoryScreenState extends State<AttendanceHistoryScreen> {
  // 0: Field Reports (Job Photo & Work reports), 1: Daily Reports (Attendance & Voice Notes)
  int _selectedTabIndex = 0;

  List<FieldReportItem> _fieldReports = [];
  bool _isLoadingFieldReports = false;
  String? _fieldReportsError;

  final AudioPlayer _audioPlayer = AudioPlayer();
  String? _currentlyPlayingUrl;
  bool _isPlayingAudio = false;

  @override
  void initState() {
    super.initState();
    context.read<AttendanceBloc>().add(const FetchAttendanceHistoryEvent());
    _fetchFieldReports();

    _audioPlayer.onPlayerStateChanged.listen((state) {
      if (mounted) {
        setState(() {
          _isPlayingAudio = state == PlayerState.playing;
        });
      }
    });
  }

  @override
  void dispose() {
    _audioPlayer.dispose();
    super.dispose();
  }

  Future<void> _fetchFieldReports() async {
    setState(() {
      _isLoadingFieldReports = true;
      _fieldReportsError = null;
    });

    try {
      final apiClient = sl<ApiClient>();
      final secureStorage = sl<SecureStorageService>();
      final storedId = await secureStorage.read(key: AppConstants.userIdKey);
      final storedName = (await secureStorage.read(key: AppConstants.userNameKey) ?? '').trim();
      final storedSession = await secureStorage.read(key: AppConstants.userSessionKey);

      List rawList = [];

      // Query reports strictly for THIS logged-in technician
      try {
        final res = await apiClient.get('/reports', queryParameters: {
          if (storedId != null && storedId.isNotEmpty) 'technicianId': storedId,
          if (storedName.isNotEmpty) 'technicianName': storedName,
          if (storedSession != null && storedSession.isNotEmpty) 'email': storedSession,
        });
        if (res.statusCode == 200 && res.data != null) {
          if (res.data is List) {
            rawList.addAll(res.data as List);
          } else if (res.data is Map && res.data['data'] is List) {
            rawList.addAll(res.data['data'] as List);
          } else if (res.data is Map && res.data['reports'] is List) {
            rawList.addAll(res.data['reports'] as List);
          }
        }
      } catch (e) {
        debugPrint('Notice: Error fetching reports for technician: $e');
      }

      final Map<String, FieldReportItem> uniqueMap = {};
      final myNameClean = storedName.toLowerCase().trim();
      final myIdClean = (storedId ?? '').toLowerCase().trim();
      final myEmailClean = (storedSession ?? '').toLowerCase().trim();

      for (final item in rawList) {
        try {
          final rep = FieldReportItem.fromJson(Map<String, dynamic>.from(item as Map));
          // Ignore check-in attendance punch logs from field reports tab
          if (rep.workDescription.contains('Punched in') || rep.jobCode.isEmpty) {
            continue;
          }

          // STRICT CHECK: Verify report belongs to currently logged-in technician
          final repTechName = rep.technicianName.toLowerCase().trim();
          final repTechId = rep.technicianId.toLowerCase().trim();

          bool isMine = false;
          if (myIdClean.isNotEmpty && repTechId.isNotEmpty) {
            // Both IDs known -> ID (or login email used as ID) must match exactly
            isMine = repTechId == myIdClean || (myEmailClean.isNotEmpty && repTechId == myEmailClean);
          } else if (repTechId.isEmpty && myNameClean.isNotEmpty) {
            // Legacy report without ID -> exact full-name match only
            // (never `contains`: "kathir" must not match "kathiresan sk")
            isMine = repTechName == myNameClean;
          }

          if (!isMine) {
            continue;
          }

          final key = rep.id.isNotEmpty ? rep.id : '${rep.jobCode}_${rep.createdAt}';
          uniqueMap[key] = rep;
        } catch (_) {}
      }

      final list = uniqueMap.values.toList();
      // Sort newest first
      list.sort((a, b) => b.createdAt.compareTo(a.createdAt));

      if (mounted) {
        setState(() {
          _fieldReports = list;
          _isLoadingFieldReports = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _fieldReportsError = 'Failed to load field reports: $e';
          _isLoadingFieldReports = false;
        });
      }
    }
  }

  Future<void> _toggleAudio(String url) async {
    try {
      if (_currentlyPlayingUrl == url && _isPlayingAudio) {
        await _audioPlayer.pause();
        setState(() {
          _isPlayingAudio = false;
        });
      } else {
        _currentlyPlayingUrl = url;
        await _audioPlayer.stop();
        if (kIsWeb) {
          await _audioPlayer.play(UrlSource(url));
        } else {
          await _audioPlayer.play(UrlSource(url));
        }
        setState(() {
          _isPlayingAudio = true;
        });
      }
    } catch (e) {
      debugPrint('Audio playback error: $e');
    }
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
        break; // Already on Reports
      case 4:
        context.go(AppRoutes.profile);
        break;
    }
  }

  static String _resolveImageUrl(String originalUrl) {
    if (originalUrl.isEmpty) return originalUrl;
    // On web, direct S3 image URLs are blocked by browser CanvasKit CORS policies
    // Route them through our backend image proxy endpoint which adds Access-Control-Allow-Origin: *
    if (kIsWeb && originalUrl.contains('.amazonaws.com/')) {
      final baseUrl = AppConfig.apiBaseUrl;
      return '$baseUrl/upload/proxy-image?url=${Uri.encodeComponent(originalUrl)}';
    }
    if (originalUrl.startsWith('/')) {
      final host = AppConfig.apiBaseUrl.replaceAll('/api', '');
      return '$host$originalUrl';
    }
    return originalUrl;
  }

  void _showImagePreviewDialog(BuildContext context, String rawUrl, String caption) {
    final imageUrl = _resolveImageUrl(rawUrl);
    showDialog(
      context: context,
      builder: (ctx) => Dialog(
        backgroundColor: Colors.transparent,
        insetPadding: const EdgeInsets.all(12),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              decoration: BoxDecoration(
                color: SkColors.surface,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: SkColors.outlineVariant),
              ),
              clipBehavior: Clip.antiAlias,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    color: SkColors.surfaceVariant.withValues(alpha: 0.3),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            caption,
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 14,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        IconButton(
                          icon: const Icon(Icons.close_rounded, color: Colors.white),
                          onPressed: () => Navigator.of(ctx).pop(),
                          padding: EdgeInsets.zero,
                          constraints: const BoxConstraints(),
                        ),
                      ],
                    ),
                  ),
                  InteractiveViewer(
                    maxScale: 4.0,
                    child: Image.network(
                      imageUrl,
                      fit: BoxFit.contain,
                      loadingBuilder: (c, child, progress) {
                        if (progress == null) return child;
                        return const SizedBox(
                          height: 250,
                          child: Center(child: CircularProgressIndicator()),
                        );
                      },
                      errorBuilder: (c, e, s) => Container(
                        height: 200,
                        color: Colors.black26,
                        child: const Center(
                          child: Icon(Icons.broken_image_rounded, size: 48, color: Colors.white54),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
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
      child: Scaffold(
        backgroundColor: isDark ? SkColors.background : const Color(0xFFF1F5F9),
        drawer: const SkSidebarDrawer(),
        appBar: AppBar(
          backgroundColor: isDark ? const Color(0xFF1E2638) : Colors.white,
          elevation: 0,
          iconTheme: IconThemeData(color: isDark ? Colors.white : const Color(0xFF0F172A)),
          title: Text(
            'Reports & History',
            style: TextStyle(
              color: isDark ? Colors.white : const Color(0xFF0F172A),
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          leading: Builder(
            builder: (context) {
              if (Navigator.of(context).canPop()) {
                return IconButton(
                  icon: const Icon(Icons.arrow_back_rounded),
                  onPressed: () => Navigator.of(context).pop(),
                );
              }
              return IconButton(
                icon: const Icon(Icons.menu_rounded),
                onPressed: () => Scaffold.of(context).openDrawer(),
              );
            },
          ),
          actions: [
            IconButton(
              icon: const Icon(Icons.refresh_rounded),
              tooltip: 'Refresh Reports',
              onPressed: () {
                _fetchFieldReports();
                context.read<AttendanceBloc>().add(const FetchAttendanceHistoryEvent());
              },
            ),
          ],
        ),
        body: SafeArea(
          child: Column(
            children: [
              // 🔀 Sub-Tab Segment Selector (Field Reports vs Daily Reports)
              _buildTopSegmentSelector(isDark),

              // Content based on selected tab
              Expanded(
                child: _selectedTabIndex == 0
                    ? _buildFieldReportsTab(isDark)
                    : _buildDailyReportsTab(),
              ),
            ],
          ),
        ),
        bottomNavigationBar: TechnicianBottomNavigation(
          currentIndex: 3,
          onTap: _onBottomNavTapped,
        ),
      ),
    );
  }

  /// Segmented Tab Header (Field Reports vs Daily Reports)
  Widget _buildTopSegmentSelector(bool isDark) {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 12, 16, 10),
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: isDark ? SkColors.surfaceVariant.withValues(alpha: 0.35) : const Color(0xFFE2E8F0),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: isDark ? SkColors.outlineVariant.withValues(alpha: 0.5) : const Color(0xFFCBD5E1)),
      ),
      child: Row(
        children: [
          Expanded(
            child: _buildSegmentButton(
              index: 0,
              label: 'Field Reports',
              icon: Icons.assignment_turned_in_rounded,
              count: _fieldReports.length,
              isDark: isDark,
            ),
          ),
          const SizedBox(width: 4),
          Expanded(
            child: BlocBuilder<AttendanceBloc, AttendanceState>(
              builder: (context, state) {
                int dailyCount = 0;
                if (state is AttendanceHistoryLoaded) {
                  dailyCount = state.history.length;
                }
                return _buildSegmentButton(
                  index: 1,
                  label: 'Daily Reports',
                  icon: Icons.mic_rounded,
                  count: dailyCount,
                  isDark: isDark,
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSegmentButton({
    required int index,
    required String label,
    required IconData icon,
    required int count,
    required bool isDark,
  }) {
    final isSelected = _selectedTabIndex == index;

    return InkWell(
      onTap: () {
        setState(() {
          _selectedTabIndex = index;
        });
        if (index == 0 && _fieldReports.isEmpty) {
          _fetchFieldReports();
        }
      },
      borderRadius: BorderRadius.circular(10),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
        decoration: BoxDecoration(
          color: isSelected ? SkColors.primary : Colors.transparent,
          borderRadius: BorderRadius.circular(10),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: SkColors.primary.withValues(alpha: 0.35),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ]
              : null,
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: 16,
              color: isSelected ? SkColors.onPrimary : (isDark ? SkColors.onSurfaceVariant : const Color(0xFF475569)),
            ),
            const SizedBox(width: 6),
            Text(
              label,
              style: TextStyle(
                fontSize: 13,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.w600,
                color: isSelected ? SkColors.onPrimary : (isDark ? SkColors.onSurfaceVariant : const Color(0xFF475569)),
              ),
            ),
            if (count > 0) ...[
              const SizedBox(width: 6),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
                decoration: BoxDecoration(
                  color: isSelected
                      ? Colors.white.withValues(alpha: 0.25)
                      : (isDark ? SkColors.primary.withValues(alpha: 0.15) : SkColors.primary.withValues(alpha: 0.12)),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  count.toString(),
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                    color: isSelected ? Colors.white : SkColors.primary,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // TAB 1: FIELD REPORTS (Job site reports with photos & status)
  // ---------------------------------------------------------------------------
  Widget _buildFieldReportsTab(bool isDark) {
    if (_isLoadingFieldReports) {
      return const Center(child: SkLoadingIndicator(size: 36));
    }

    if (_fieldReportsError != null) {
      return SkErrorState(
        title: 'Failed to load field reports',
        message: _fieldReportsError!,
        actionLabel: 'Retry',
        onRetry: _fetchFieldReports,
      );
    }

    if (_fieldReports.isEmpty) {
      return RefreshIndicator(
        color: SkColors.primary,
        onRefresh: _fetchFieldReports,
        child: ListView(
          padding: const EdgeInsets.all(24),
          children: [
            const SizedBox(height: 60),
            const SkEmptyState(
              title: 'No Field Reports Yet',
              message: 'Reports created from installation jobs (Before/After photos) will appear here.',
              icon: Icons.camera_alt_outlined,
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      color: SkColors.primary,
      onRefresh: _fetchFieldReports,
      child: ListView.separated(
        padding: const EdgeInsets.all(16),
        itemCount: _fieldReports.length,
        separatorBuilder: (context, index) => const SizedBox(height: 14),
        itemBuilder: (context, index) {
          final report = _fieldReports[index];
          return _buildFieldReportCard(report, isDark);
        },
      ),
    );
  }

  Widget _buildFieldReportCard(FieldReportItem report, bool isDark) {
    final isCompleted = report.jobStatus.toUpperCase() == 'COMPLETED';
    final allPhotos = [...report.beforePhotos, ...report.afterPhotos];

    return SkGlassCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header: Job Code, Visit badge, and Status badge
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: SkColors.primary.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(6),
                      border: Border.all(color: SkColors.primary.withValues(alpha: 0.3)),
                    ),
                    child: Text(
                      report.jobCode.startsWith('#') ? report.jobCode : '#${report.jobCode}',
                      style: const TextStyle(
                        fontFamily: 'monospace',
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: SkColors.primary,
                      ),
                    ),
                  ),
                  if (report.dayNumber > 1) ...[
                    const SizedBox(width: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
                      decoration: BoxDecoration(
                        color: Colors.amber.withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(6),
                        border: Border.all(color: Colors.amber.withValues(alpha: 0.4)),
                      ),
                      child: Text(
                        'Visit ${report.dayNumber}',
                        style: const TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                          color: Colors.amber,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: isCompleted
                      ? SkColors.success.withValues(alpha: 0.2)
                      : SkColors.primary.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: isCompleted
                        ? SkColors.success.withValues(alpha: 0.4)
                        : SkColors.primary.withValues(alpha: 0.4),
                  ),
                ),
                child: Text(
                  isCompleted ? 'COMPLETED' : 'IN PROGRESS',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                    color: isCompleted ? SkColors.success : SkColors.primary,
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 12),

          // Customer and Location info
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(Icons.person_rounded, size: 16, color: isDark ? SkColors.onSurfaceVariant : const Color(0xFF64748B)),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  report.customerName,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: isDark ? Colors.white : const Color(0xFF0F172A),
                  ),
                ),
              ),
            ],
          ),
          if (report.location.isNotEmpty) ...[
            const SizedBox(height: 4),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(Icons.location_on_rounded, size: 16, color: SkColors.error),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    report.location,
                    style: TextStyle(
                      fontSize: 11,
                      color: isDark ? Colors.white.withValues(alpha: 0.7) : const Color(0xFF475569),
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ],

          // Date & Time
          const SizedBox(height: 8),
          Row(
            children: [
              Icon(Icons.calendar_today_rounded, size: 14, color: isDark ? SkColors.onSurfaceVariant : const Color(0xFF64748B)),
              const SizedBox(width: 6),
              Text(
                '${report.date} • ${report.time}',
                style: TextStyle(
                  fontSize: 11,
                  color: isDark ? SkColors.onSurfaceVariant : const Color(0xFF64748B),
                ),
              ),
            ],
          ),

          // Work Description / Technician Notes
          if (report.workDescription.isNotEmpty) ...[
            const SizedBox(height: 10),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: isDark ? SkColors.surfaceVariant.withValues(alpha: 0.3) : const Color(0xFFF1F5F9),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                report.workDescription,
                style: TextStyle(
                  fontSize: 12,
                  color: isDark ? Colors.white.withValues(alpha: 0.9) : const Color(0xFF1E293B),
                ),
              ),
            ),
          ],

          // Photo Evidence Section
          if (allPhotos.isNotEmpty) ...[
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    const Icon(Icons.photo_library_rounded, size: 15, color: SkColors.primary),
                    const SizedBox(width: 6),
                    Text(
                      'Evidence Photos (${allPhotos.length})',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: isDark ? Colors.white : const Color(0xFF0F172A),
                      ),
                    ),
                  ],
                ),
                Text(
                  '${report.beforePhotos.length} Before • ${report.afterPhotos.length} After',
                  style: TextStyle(
                    fontSize: 11,
                    color: isDark ? SkColors.onSurfaceVariant : const Color(0xFF64748B),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            SizedBox(
              height: 72,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: allPhotos.length,
                separatorBuilder: (context, i) => const SizedBox(width: 8),
                itemBuilder: (context, i) {
                  final photoUrl = allPhotos[i];
                  final isBefore = i < report.beforePhotos.length;
                  final label = isBefore ? 'Before Photo ${i + 1}' : 'After Photo ${i - report.beforePhotos.length + 1}';
                  final resolvedUrl = _resolveImageUrl(photoUrl);

                  return InkWell(
                    onTap: () => _showImagePreviewDialog(context, photoUrl, label),
                    borderRadius: BorderRadius.circular(8),
                    child: Stack(
                      children: [
                        Container(
                          width: 72,
                          height: 72,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(
                              color: isBefore ? SkColors.primary.withValues(alpha: 0.6) : SkColors.success.withValues(alpha: 0.6),
                              width: 1.5,
                            ),
                          ),
                          clipBehavior: Clip.antiAlias,
                          child: Image.network(
                            resolvedUrl,
                            fit: BoxFit.cover,
                            errorBuilder: (c, e, s) => Container(
                              color: Colors.white12,
                              child: const Icon(Icons.broken_image_rounded, size: 24, color: Colors.white38),
                            ),
                          ),
                        ),
                        Positioned(
                          bottom: 2,
                          right: 2,
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
                            decoration: BoxDecoration(
                              color: isBefore ? SkColors.primary : SkColors.success,
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: Text(
                              isBefore ? 'B' : 'A',
                              style: const TextStyle(
                                fontSize: 9,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
          ],
        ],
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // TAB 2: DAILY REPORTS (Attendance & Logout Voice Notes)
  // ---------------------------------------------------------------------------
  Widget _buildDailyReportsTab() {
    return BlocBuilder<AttendanceBloc, AttendanceState>(
      buildWhen: (previous, current) =>
          current is AttendanceHistoryLoaded ||
          current is AttendanceLoading ||
          current is AttendanceError,
      builder: (context, state) {
        if (state is AttendanceLoading) {
          return const Center(child: SkLoadingIndicator(size: 36));
        }

        if (state is AttendanceError) {
          return SkErrorState(
            title: 'Failed to load daily reports',
            message: state.message,
            actionLabel: 'Retry',
            onRetry: () {
              context.read<AttendanceBloc>().add(const FetchAttendanceHistoryEvent());
            },
          );
        }

        if (state is AttendanceHistoryLoaded) {
          final history = state.history;

          return Scaffold(
            backgroundColor: Colors.transparent,
            floatingActionButton: FloatingActionButton.extended(
              backgroundColor: SkColors.primary,
              foregroundColor: SkColors.onPrimary,
              icon: const Icon(Icons.mic_rounded),
              label: const Text('Record Logout Report', style: TextStyle(fontWeight: FontWeight.bold)),
              onPressed: () {
                showModalBottomSheet(
                  context: context,
                  isScrollControlled: true,
                  backgroundColor: Colors.transparent,
                  builder: (_) => BlocProvider.value(
                    value: context.read<AttendanceBloc>(),
                    child: const PunchOutModal(),
                  ),
                );
              },
            ),
            body: history.isEmpty
                ? RefreshIndicator(
                    color: SkColors.primary,
                    onRefresh: () async {
                      context.read<AttendanceBloc>().add(const FetchAttendanceHistoryEvent());
                    },
                    child: ListView(
                      padding: const EdgeInsets.all(24),
                      children: [
                        const SizedBox(height: 60),
                        const SkEmptyState(
                          title: 'No Daily Reports Found',
                          message: 'When you punch out with a voice note at the end of the day, your daily reports will appear here.',
                          icon: Icons.mic_none_rounded,
                        ),
                      ],
                    ),
                  )
                : RefreshIndicator(
                    color: SkColors.primary,
                    onRefresh: () async {
                      context.read<AttendanceBloc>().add(const FetchAttendanceHistoryEvent());
                    },
                    child: ListView.separated(
                      padding: const EdgeInsets.fromLTRB(16, 12, 16, 80),
                      itemCount: history.length,
                      separatorBuilder: (context, index) => const SizedBox(height: 14),
                      itemBuilder: (context, index) {
                        final item = history[index];
                        return _buildDailyReportCard(context, item);
                      },
                    ),
                  ),
          );
        }

        return const SizedBox.shrink();
      },
    );
  }

  Widget _buildDailyReportCard(BuildContext context, AttendanceEntity item) {
    final hasVoiceNote = item.voiceNoteUrl != null && item.voiceNoteUrl!.isNotEmpty;
    final isPlayingThis = _currentlyPlayingUrl == item.voiceNoteUrl && _isPlayingAudio;

    return SkGlassCard(
      padding: SkSpacing.paddingMd,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                item.date,
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: SkColors.primary,
                    ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: item.status == 'PRESENT'
                      ? SkColors.success.withValues(alpha: 0.2)
                      : SkColors.outlineVariant.withValues(alpha: 0.2),
                  borderRadius: SkRadius.borderSm,
                ),
                child: Text(
                  item.status,
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        color: item.status == 'PRESENT' ? SkColors.success : SkColors.onSurfaceVariant,
                        fontWeight: FontWeight.bold,
                      ),
                ),
              ),
            ],
          ),
          const SizedBox(height: SkSpacing.sm),
          Divider(color: SkColors.outlineVariant.withValues(alpha: 0.5)),
          const SizedBox(height: SkSpacing.sm),

          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _buildTimeColumn(context, 'Punch In', item.checkInTime),
              _buildTimeColumn(
                context,
                'Punch Out',
                item.checkOutTime?.isNotEmpty == true ? item.checkOutTime! : '--:--',
              ),
              _buildTimeColumn(context, 'Total Hours', '${item.totalHours.toStringAsFixed(1)}h'),
            ],
          ),

          if (item.notes?.isNotEmpty == true) ...[
            const SizedBox(height: SkSpacing.md),
            Text(
              'End of Day Notes:',
              style: Theme.of(context).textTheme.labelMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 4),
            Container(
              width: double.infinity,
              padding: SkSpacing.paddingSm,
              decoration: BoxDecoration(
                color: SkColors.surfaceVariant.withValues(alpha: 0.3),
                borderRadius: SkRadius.borderSm,
              ),
              child: Text(
                item.notes!,
                style: Theme.of(context).textTheme.bodyMedium,
              ),
            ),
          ],

          // 🎙️ Voice Note Audio Player
          if (hasVoiceNote) ...[
            const SizedBox(height: SkSpacing.md),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: SkColors.primary.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: SkColors.primary.withValues(alpha: 0.3)),
              ),
              child: Row(
                children: [
                  InkWell(
                    onTap: () => _toggleAudio(item.voiceNoteUrl!),
                    borderRadius: BorderRadius.circular(24),
                    child: Container(
                      width: 42,
                      height: 42,
                      decoration: const BoxDecoration(
                        color: SkColors.primary,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        isPlayingThis ? Icons.pause_rounded : Icons.play_arrow_rounded,
                        color: SkColors.onPrimary,
                        size: 26,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          isPlayingThis ? 'Playing Voice Note...' : 'Daily Logout Voice Memo',
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          isPlayingThis ? 'Tap to pause' : 'Tap play to listen to audio report',
                          style: TextStyle(
                            fontSize: 11,
                            color: Colors.white.withValues(alpha: 0.7),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const Icon(Icons.graphic_eq_rounded, color: SkColors.primary, size: 24),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildTimeColumn(BuildContext context, String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: Theme.of(context).textTheme.labelSmall?.copyWith(
                color: SkColors.onSurfaceVariant,
              ),
        ),
        const SizedBox(height: 2),
        Text(
          value,
          style: Theme.of(context).textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.bold,
                color: SkColors.onSurface,
              ),
        ),
      ],
    );
  }
}
