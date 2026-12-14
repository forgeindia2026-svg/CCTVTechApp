import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:audioplayers/audioplayers.dart';
import 'package:intl/intl.dart';

import '../../../../core/di/injection_container.dart';
import '../../../../core/routes/app_routes.dart';
import '../../../../shared/widgets/technician_bottom_navigation.dart';
import '../../domain/entities/attendance_entity.dart';
import '../bloc/attendance_bloc.dart';
import '../bloc/attendance_event.dart';
import '../bloc/attendance_state.dart';

class AttendanceDutyScreen extends StatelessWidget {
  const AttendanceDutyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<AttendanceBloc>()
        ..add(const FetchAttendanceHistoryEvent())
        ..add(const FetchTodayAttendanceEvent()),
      child: const _AttendanceDutyView(),
    );
  }
}

class _AttendanceDutyView extends StatefulWidget {
  const _AttendanceDutyView();

  @override
  State<_AttendanceDutyView> createState() => _AttendanceDutyViewState();
}

class _AttendanceDutyViewState extends State<_AttendanceDutyView> {
  late int _selectedDay;
  late int _todayDay;
  final AudioPlayer _audioPlayer = AudioPlayer();
  String? _currentlyPlayingUrl;
  bool _isPlaying = false;
  List<AttendanceEntity> _lastHistory = [];
  AttendanceEntity? _lastToday;

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _todayDay = now.day;
    _selectedDay = _todayDay;

    _audioPlayer.onPlayerStateChanged.listen((state) {
      if (mounted) {
        setState(() {
          _isPlaying = state == PlayerState.playing;
        });
      }
    });
  }

  @override
  void dispose() {
    _audioPlayer.dispose();
    super.dispose();
  }

  Future<void> _playVoiceNote(String url) async {
    try {
      if (_currentlyPlayingUrl == url && _isPlaying) {
        await _audioPlayer.pause();
      } else {
        _currentlyPlayingUrl = url;
        await _audioPlayer.play(UrlSource(url));
      }
    } catch (e) {
      debugPrint('Voice note play error: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AttendanceBloc, AttendanceState>(
      builder: (context, state) {
        if (state is AttendanceHistoryLoaded) {
          if (state.history.isNotEmpty) _lastHistory = state.history;
          if (state.todayAttendance != null) _lastToday = state.todayAttendance;
        } else if (state is AttendanceLoaded) {
          if (state.attendance != null) _lastToday = state.attendance;
          if (state.history.isNotEmpty) _lastHistory = state.history;
        } else if (state is AttendanceActionSuccess) {
          _lastToday = state.attendance;
          if (state.history.isNotEmpty) _lastHistory = state.history;
        }

        List<AttendanceEntity> historyList = _lastHistory;
        AttendanceEntity? todayAttendance = _lastToday;

        final now = DateTime.now();
        final currentMonth = now.month;
        final currentYear = now.year;
        final monthName = DateFormat('MMMM yyyy').format(now);
        final todayStr = DateFormat('yyyy-MM-dd').format(now);

        // If today's attendance belongs to a previous date, do not treat as today's active session
        if (todayAttendance != null) {
          final attDate = todayAttendance.date.split('T')[0];
          if (attDate != todayStr) {
            todayAttendance = null;
          }
        }

        // Map attendance records by day for current month
        final Map<int, AttendanceEntity> recordsByDay = {};
        for (final item in historyList) {
          int? day;
          int? month;
          int? year;
          
          final clean = item.date.split('T')[0];
          final parts = clean.split('-');
          if (parts.length >= 3) {
            year = int.tryParse(parts[0]);
            month = int.tryParse(parts[1]);
            day = int.tryParse(parts[2]);
          }
          if (day == null) {
            final dt = item.checkInTimestamp.toLocal();
            year = dt.year;
            month = dt.month;
            day = dt.day;
          }
          if (year == currentYear && month == currentMonth) {
            recordsByDay[day] = item;
          }
        }

        // If today's attendance loaded separately, merge it in
        if (todayAttendance != null) {
          recordsByDay[_todayDay] = todayAttendance;
        }

        // Calculate dynamic KPIs up to today
        int presentCount = 0;
        int absentCount = 0;
        int workingDays = 0;

        for (int day = 1; day <= _todayDay; day++) {
          final dt = DateTime(currentYear, currentMonth, day);
          final isSunday = dt.weekday == DateTime.sunday;
          if (!isSunday) {
            workingDays++;
            final rec = recordsByDay[day];
            if (rec != null && (rec.status == 'PRESENT' || rec.status == 'OFF_DUTY')) {
              presentCount++;
            } else if (day < _todayDay) {
              absentCount++;
            } else if (day == _todayDay) {
              // If today and checked in
              if (rec != null) {
                presentCount++;
              }
            }
          }
        }

        final int percentage = workingDays > 0 ? ((presentCount / workingDays) * 100).round() : 100;

        final isDark = Theme.of(context).brightness == Brightness.dark;
        final bgColor = isDark ? const Color(0xFF0F172A) : const Color(0xFFF8FAFC);
        final appBarBg = isDark ? const Color(0xFF1E293B) : Colors.white;
        final textColor = isDark ? Colors.white : const Color(0xFF0F172A);
        final textMuted = isDark ? Colors.white60 : const Color(0xFF64748B);

        return Scaffold(
          backgroundColor: bgColor,
          appBar: AppBar(
            backgroundColor: appBarBg,
            elevation: isDark ? 0 : 0.5,
            leading: IconButton(
              icon: Icon(Icons.arrow_back_ios_new_rounded, color: textColor, size: 20),
              onPressed: () => Navigator.of(context).canPop() ? Navigator.of(context).pop() : context.go(AppRoutes.home),
            ),
            title: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Attendance & Duty Status',
                  style: TextStyle(color: textColor, fontSize: 18, fontWeight: FontWeight.bold),
                ),
                Text(
                  '$monthName • $presentCount/$workingDays Days ($percentage%)',
                  style: TextStyle(color: textMuted, fontSize: 11),
                ),
              ],
            ),
            actions: [
              IconButton(
                icon: const Icon(Icons.refresh_rounded, color: Color(0xFF38BDF8)),
                tooltip: 'Refresh Attendance',
                onPressed: () {
                  context.read<AttendanceBloc>().add(const FetchAttendanceHistoryEvent());
                  context.read<AttendanceBloc>().add(const FetchTodayAttendanceEvent());
                },
              ),
              IconButton(
                icon: const Icon(Icons.receipt_long_rounded, color: Color(0xFF38BDF8)),
                tooltip: 'View Field Reports',
                onPressed: () => context.push(AppRoutes.reports),
              ),
            ],
          ),
          bottomNavigationBar: TechnicianBottomNavigation(
            currentIndex: 4,
            onTap: (index) {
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
                  context.go(AppRoutes.profile);
                  break;
              }
            },
          ),
          body: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              // 1. Today's Duty Radar Card
              _buildTodayDutyCard(todayAttendance ?? recordsByDay[_todayDay]),
              const SizedBox(height: 16),

              // 2. Monthly Stats Summary Bar
              _buildMonthlyStatsRow(presentCount, absentCount, workingDays, percentage, isDark),
              const SizedBox(height: 20),

              // 3. Interactive Current Month Calendar Grid (Live DB Sync)
              _buildCalendarSection(recordsByDay, isDark),
              const SizedBox(height: 20),

              // 4. Selected Day Attendance Punch Log Card
              _buildSelectedDayDetailCard(recordsByDay[_selectedDay], isDark),
              const SizedBox(height: 20),

              // 5. Recent Attendance Activity List
              _buildRecentLogsList(recordsByDay, isDark),
              const SizedBox(height: 24),
            ],
          ),
        );
      },
    );
  }

  Widget _buildTodayDutyCard(AttendanceEntity? todayRec) {
    final isPresent = todayRec != null;
    final isCheckedOut = todayRec?.checkOutTime != null && todayRec!.checkOutTime!.isNotEmpty;

    String inTime = '--:--';
    if (todayRec != null) {
      if (todayRec.checkInTime.isNotEmpty) {
        inTime = todayRec.checkInTime;
      } else {
        inTime = DateFormat('hh:mm a').format(todayRec.checkInTimestamp.toLocal());
      }
    }
    final outTime = isCheckedOut ? todayRec.checkOutTime! : (isPresent ? 'In Progress' : '--:--');
    final duration = todayRec != null
        ? (todayRec.totalHours > 0 ? '${todayRec.totalHours.toStringAsFixed(1)} Hrs' : 'Active Duty')
        : '0.0 Hrs';

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: isPresent
              ? [const Color(0xFF065F46), const Color(0xFF047857)]
              : [const Color(0xFF1E293B), const Color(0xFF0F172A)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: isPresent ? const Color(0xFF34D399).withValues(alpha: 0.3) : Colors.white10,
        ),
        boxShadow: isPresent
            ? [
                BoxShadow(
                  color: const Color(0xFF047857).withValues(alpha: 0.35),
                  blurRadius: 14,
                  offset: const Offset(0, 4),
                ),
              ]
            : null,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 10,
                    height: 10,
                    decoration: BoxDecoration(
                      color: isPresent ? const Color(0xFF34D399) : Colors.orangeAccent,
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    isPresent ? (isCheckedOut ? 'DUTY COMPLETED' : 'TODAY ON DUTY') : 'NOT PUNCHED IN',
                    style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w900, letterSpacing: 0.8),
                  ),
                ],
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  isPresent ? (isCheckedOut ? 'Completed' : 'Present') : 'Pending',
                  style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Check-In Time', style: TextStyle(color: Colors.white70, fontSize: 11)),
                    const SizedBox(height: 4),
                    Text(
                      inTime,
                      style: const TextStyle(color: Colors.white, fontSize: 17, fontWeight: FontWeight.w900),
                    ),
                  ],
                ),
              ),
              Container(height: 36, width: 1, color: Colors.white24),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    const Text('Punch Out Time', style: TextStyle(color: Colors.white70, fontSize: 11)),
                    const SizedBox(height: 4),
                    Text(
                      outTime,
                      style: const TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.w800),
                    ),
                  ],
                ),
              ),
              Container(height: 36, width: 1, color: Colors.white24),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    const Text('Duty Duration', style: TextStyle(color: Colors.white70, fontSize: 11)),
                    const SizedBox(height: 4),
                    Text(
                      duration,
                      style: const TextStyle(color: Color(0xFFA7F3D0), fontSize: 16, fontWeight: FontWeight.w900),
                    ),
                  ],
                ),
              ),
            ],
          ),
          if (todayRec?.location != null && todayRec!.location!.isNotEmpty) ...[
            const SizedBox(height: 12),
            Row(
              children: [
                const Icon(Icons.location_on_rounded, size: 14, color: Colors.white70),
                const SizedBox(width: 4),
                Expanded(
                  child: Text(
                    todayRec.location!,
                    style: const TextStyle(color: Colors.white70, fontSize: 11),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildMonthlyStatsRow(int present, int absent, int working, int pct, bool isDark) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 14),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1E293B) : Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: isDark ? Colors.white10 : const Color(0xFFE2E8F0)),
        boxShadow: isDark
            ? null
            : [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.03),
                  blurRadius: 6,
                  offset: const Offset(0, 2),
                ),
              ],
      ),
      child: Row(
        children: [
          Expanded(child: _statItem('$present Days', 'Present', const Color(0xFF10B981), isDark)),
          _divider(isDark),
          Expanded(child: _statItem('$absent Days', 'Absent', const Color(0xFFEF4444), isDark)),
          _divider(isDark),
          Expanded(child: _statItem('$working Days', 'Working Days', isDark ? Colors.white : const Color(0xFF0F172A), isDark)),
          _divider(isDark),
          Expanded(child: _statItem('$pct%', 'Monthly SLA', const Color(0xFF38BDF8), isDark)),
        ],
      ),
    );
  }

  Widget _statItem(String val, String label, Color col, bool isDark) {
    return Column(
      children: [
        Text(val, style: TextStyle(color: col, fontSize: 14, fontWeight: FontWeight.w900)),
        const SizedBox(height: 2),
        Text(label, style: TextStyle(color: isDark ? Colors.white54 : const Color(0xFF64748B), fontSize: 10)),
      ],
    );
  }

  Widget _divider(bool isDark) => Container(height: 28, width: 1, color: isDark ? Colors.white10 : const Color(0xFFE2E8F0));

  Widget _buildCalendarSection(Map<int, AttendanceEntity> recordsByDay, bool isDark) {
    final daysOfWeek = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1E293B) : Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: isDark ? Colors.white10 : const Color(0xFFE2E8F0)),
        boxShadow: isDark
            ? null
            : [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.03),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.calendar_month_rounded, color: Color(0xFF38BDF8), size: 18),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  '${DateFormat('MMMM yyyy').format(DateTime.now())} Duty Calendar',
                  style: TextStyle(color: isDark ? Colors.white : const Color(0xFF0F172A), fontSize: 13, fontWeight: FontWeight.bold),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              _legendDot(const Color(0xFF10B981), 'Present', isDark),
              const SizedBox(width: 6),
              _legendDot(const Color(0xFFEF4444), 'Leave', isDark),
              const SizedBox(width: 6),
              _legendDot(isDark ? Colors.white38 : const Color(0xFF94A3B8), 'Off', isDark),
            ],
          ),
          const SizedBox(height: 14),

          // Days of Week Header
          Row(
            children: daysOfWeek
                .map((d) => Expanded(
                      child: Center(
                        child: Text(
                          d,
                          style: TextStyle(
                            color: d == 'S' ? const Color(0xFFF59E0B) : (isDark ? Colors.white38 : const Color(0xFF94A3B8)),
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ))
                .toList(),
          ),
          const SizedBox(height: 10),

          // 7-column calendar grid
          _buildMonthGrid(recordsByDay, isDark),
        ],
      ),
    );
  }

  Widget _legendDot(Color color, String label, bool isDark) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(width: 7, height: 7, decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
        const SizedBox(width: 3),
        Text(label, style: TextStyle(color: isDark ? Colors.white60 : const Color(0xFF64748B), fontSize: 9.5)),
      ],
    );
  }

  Widget _buildMonthGrid(Map<int, AttendanceEntity> recordsByDay, bool isDark) {
    final now = DateTime.now();
    final firstDayOfMonth = DateTime(now.year, now.month, 1);
    final totalDaysInMonth = DateTime(now.year, now.month + 1, 0).day;

    // Monday=1, ..., Sunday=7 in Dart DateTime. We map Monday=0 ... Sunday=6
    final startWeekday = (firstDayOfMonth.weekday - 1) % 7;

    final List<List<int?>> weeks = [];
    List<int?> currentWeek = List.filled(7, null);

    int dayCounter = 1;
    // Fill first week
    for (int col = startWeekday; col < 7 && dayCounter <= totalDaysInMonth; col++) {
      currentWeek[col] = dayCounter++;
    }
    weeks.add(currentWeek);

    // Fill remaining weeks
    while (dayCounter <= totalDaysInMonth) {
      currentWeek = List.filled(7, null);
      for (int col = 0; col < 7 && dayCounter <= totalDaysInMonth; col++) {
        currentWeek[col] = dayCounter++;
      }
      weeks.add(currentWeek);
    }

    return Column(
      children: weeks.map((week) {
        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 3),
          child: Row(
            children: week.map((day) {
              if (day == null) {
                return const Expanded(child: SizedBox(height: 36));
              }

              final dt = DateTime(now.year, now.month, day);
              final isSunday = dt.weekday == DateTime.sunday;
              final rec = recordsByDay[day];
              final hasRecord = rec != null && (rec.status == 'PRESENT' || rec.status == 'OFF_DUTY');
              final isPast = day < _todayDay;
              final isSelected = _selectedDay == day;
              final isToday = day == _todayDay;

              Color bgColor = Colors.transparent;
              Color textColor = isDark ? Colors.white70 : const Color(0xFF475569);
              Border? border;

              if (hasRecord) {
                bgColor = const Color(0xFF10B981).withValues(alpha: 0.2);
                textColor = isDark ? const Color(0xFF34D399) : const Color(0xFF059669);
              } else if (isSunday) {
                bgColor = isDark ? Colors.white.withValues(alpha: 0.04) : const Color(0xFFF1F5F9);
                textColor = isDark ? Colors.white38 : const Color(0xFF94A3B8);
              } else if (isPast) {
                bgColor = const Color(0xFFEF4444).withValues(alpha: 0.15);
                textColor = isDark ? const Color(0xFFF87171) : const Color(0xFFDC2626);
              } else {
                bgColor = Colors.transparent;
                textColor = isDark ? Colors.white54 : const Color(0xFF64748B);
              }

              if (isToday) {
                border = Border.all(color: const Color(0xFF38BDF8), width: 2);
              } else if (isSelected) {
                border = Border.all(color: isDark ? Colors.white : const Color(0xFF0F172A), width: 1.5);
              }

              return Expanded(
                child: InkWell(
                  onTap: () => setState(() => _selectedDay = day),
                  borderRadius: BorderRadius.circular(8),
                  child: Container(
                    height: 36,
                    margin: const EdgeInsets.symmetric(horizontal: 2),
                    decoration: BoxDecoration(
                      color: bgColor,
                      borderRadius: BorderRadius.circular(8),
                      border: border,
                    ),
                    child: Center(
                      child: Text(
                        '$day',
                        style: TextStyle(
                          color: isSelected ? (isDark ? Colors.white : const Color(0xFF0F172A)) : textColor,
                          fontSize: 12,
                          fontWeight: isSelected || isToday ? FontWeight.bold : FontWeight.w500,
                        ),
                      ),
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildSelectedDayDetailCard(AttendanceEntity? rec, bool isDark) {
    final now = DateTime.now();
    final dt = DateTime(now.year, now.month, _selectedDay);
    final isSunday = dt.weekday == DateTime.sunday;
    final isPresent = rec != null && (rec.status == 'PRESENT' || rec.status == 'OFF_DUTY');
    final isPast = _selectedDay < _todayDay;

    String displayStatus = 'Present';
    Color statusColor = const Color(0xFF10B981);
    if (isSunday) {
      displayStatus = 'Weekly Off';
      statusColor = isDark ? Colors.white54 : const Color(0xFF64748B);
    } else if (isPresent) {
      displayStatus = rec.checkOutTime != null && rec.checkOutTime!.isNotEmpty ? 'Completed' : 'Present';
      statusColor = const Color(0xFF10B981);
    } else if (isPast) {
      displayStatus = 'Absent / Leave';
      statusColor = const Color(0xFFEF4444);
    } else {
      displayStatus = 'Upcoming';
      statusColor = isDark ? Colors.white38 : const Color(0xFF94A3B8);
    }

    final cardBg = isDark ? const Color(0xFF1E293B) : Colors.white;
    final cardBorder = isDark ? Colors.white10 : const Color(0xFFE2E8F0);
    final titleText = isDark ? Colors.white : const Color(0xFF0F172A);
    final dividerCol = isDark ? Colors.white10 : const Color(0xFFE2E8F0);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: cardBorder),
        boxShadow: isDark
            ? null
            : [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.03),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '${DateFormat('MMMM').format(now)} $_selectedDay, ${now.year} Details',
                style: TextStyle(color: titleText, fontWeight: FontWeight.bold, fontSize: 14),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: statusColor.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: statusColor.withValues(alpha: 0.3)),
                ),
                child: Text(
                  displayStatus,
                  style: TextStyle(color: statusColor, fontSize: 11, fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Divider(color: dividerCol, height: 1),
          const SizedBox(height: 12),

          if (isPresent) ...[
            // Check-in selfie photo if available
            if (rec.punchInPhoto != null && rec.punchInPhoto!.isNotEmpty) ...[
              Container(
                height: 120,
                width: double.infinity,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  color: isDark ? const Color(0xFF0F172A) : const Color(0xFFF1F5F9),
                ),
                clipBehavior: Clip.antiAlias,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    Image.network(
                      rec.punchInPhoto!,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => Center(
                        child: Icon(Icons.person_pin_rounded, color: isDark ? Colors.white24 : const Color(0xFF94A3B8), size: 40),
                      ),
                    ),
                    Positioned(
                      bottom: 8,
                      left: 8,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: Colors.black.withValues(alpha: 0.7),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Row(
                          children: [
                            Icon(Icons.verified_user_rounded, color: Color(0xFF10B981), size: 12),
                            SizedBox(width: 4),
                            Text('Punch-In Selfie Verified', style: TextStyle(color: Colors.white, fontSize: 10)),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
            ],

            _detailRow('Punch In Time', rec.checkInTime.isNotEmpty ? rec.checkInTime : '--:--', isDark),
            if (rec.location != null && rec.location!.isNotEmpty)
              _detailRow('Punch In Location', rec.location!, isDark),
            _detailRow(
              'Punch Out Time',
              rec.checkOutTime != null && rec.checkOutTime!.isNotEmpty
                  ? rec.checkOutTime!
                  : (_selectedDay == _todayDay ? 'In Progress (Active)' : '--:--'),
              isDark,
            ),
            if (rec.checkOutLocation != null && rec.checkOutLocation!.isNotEmpty)
              _detailRow('Punch Out Location', rec.checkOutLocation!, isDark),
            _detailRow(
              'Total Shift Hours',
              rec.totalHours > 0 ? '${rec.totalHours.toStringAsFixed(2)} Hours' : 'Active Duty',
              isDark,
            ),

            // Voice Note Player if recorded
            if (rec.voiceNoteUrl != null && rec.voiceNoteUrl!.isNotEmpty) ...[
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: BoxDecoration(
                  color: isDark ? const Color(0xFF0F172A) : const Color(0xFFF0F9FF),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: const Color(0xFF38BDF8).withValues(alpha: 0.3)),
                ),
                child: Row(
                  children: [
                    IconButton(
                      icon: Icon(
                        (_currentlyPlayingUrl == rec.voiceNoteUrl && _isPlaying)
                            ? Icons.pause_circle_filled_rounded
                            : Icons.play_circle_fill_rounded,
                      ),
                      color: const Color(0xFF38BDF8),
                      iconSize: 32,
                      onPressed: () => _playVoiceNote(rec.voiceNoteUrl!),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      'Play Work Voice Note',
                      style: TextStyle(color: isDark ? Colors.white : const Color(0xFF0F172A), fontSize: 12, fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
              ),
            ],
            if (rec.notes != null && rec.notes!.isNotEmpty) ...[
              const SizedBox(height: 6),
              _detailRow('Work Notes', rec.notes!, isDark),
            ],
          ] else if (isSunday) ...[
            _detailRow('Punch In Time', '--:--', isDark),
            _detailRow('Punch Out Time', '--:--', isDark),
            _detailRow('Total Shift Hours', '0 Hours', isDark),
            _detailRow('Duty Status', 'Weekly Off (Sunday)', isDark),
          ] else if (isPast) ...[
            _detailRow('Punch In Time', '--:--', isDark),
            _detailRow('Punch Out Time', '--:--', isDark),
            _detailRow('Total Shift Hours', '0 Hours', isDark),
            _detailRow('Duty Status', 'Absent (Leave)', isDark),
          ] else ...[
            _detailRow('Duty Status', 'Scheduled Working Day', isDark),
          ],
        ],
      ),
    );
  }

  Widget _detailRow(String label, String value, bool isDark) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: TextStyle(color: isDark ? Colors.white60 : const Color(0xFF64748B), fontSize: 12.5)),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: TextStyle(color: isDark ? Colors.white : const Color(0xFF0F172A), fontWeight: FontWeight.w600, fontSize: 12.5),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRecentLogsList(Map<int, AttendanceEntity> recordsByDay, bool isDark) {
    final recentDays = [_todayDay, _todayDay - 1, _todayDay - 2, _todayDay - 3, _todayDay - 4]
        .where((d) => d >= 1)
        .toList();
    final now = DateTime.now();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Recent Duty Logs',
          style: TextStyle(color: isDark ? Colors.white : const Color(0xFF0F172A), fontSize: 15, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 10),
        ...recentDays.map((day) {
          final dt = DateTime(now.year, now.month, day);
          final isSunday = dt.weekday == DateTime.sunday;
          final rec = recordsByDay[day];
          final isPresent = rec != null && (rec.status == 'PRESENT' || rec.status == 'OFF_DUTY');
          final isPast = day < _todayDay;

          String badgeText = 'Present';
          Color badgeColor = const Color(0xFF10B981);
          IconData iconData = Icons.check_circle_rounded;
          String timeText = '09:00 AM - 06:30 PM • 9.5 Hrs';

          if (isSunday) {
            badgeText = 'Weekly Off';
            badgeColor = isDark ? Colors.white60 : const Color(0xFF64748B);
            iconData = Icons.weekend_rounded;
            timeText = 'Weekly Off (Sunday)';
          } else if (isPresent) {
            badgeText = rec.checkOutTime != null && rec.checkOutTime!.isNotEmpty ? 'Completed' : 'Present';
            badgeColor = const Color(0xFF10B981);
            iconData = Icons.check_circle_rounded;
            final inT = rec.checkInTime.isNotEmpty ? rec.checkInTime : 'Checked In';
            final outT = rec.checkOutTime?.isNotEmpty == true ? rec.checkOutTime! : (day == _todayDay ? 'Active' : '--');
            final hrs = rec.totalHours > 0 ? '${rec.totalHours.toStringAsFixed(1)} Hrs' : 'Duty Logged';
            timeText = '$inT - $outT • $hrs';
          } else if (isPast) {
            badgeText = 'Absent';
            badgeColor = const Color(0xFFEF4444);
            iconData = Icons.cancel_rounded;
            timeText = 'Leave / Absent';
          } else {
            badgeText = 'Scheduled';
            badgeColor = isDark ? Colors.white38 : const Color(0xFF94A3B8);
            iconData = Icons.schedule_rounded;
            timeText = 'Scheduled Duty';
          }

          return Container(
            margin: const EdgeInsets.only(bottom: 8),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              color: isDark ? const Color(0xFF1E293B) : Colors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: isDark ? Colors.white.withValues(alpha: 0.05) : const Color(0xFFE2E8F0)),
              boxShadow: isDark
                  ? null
                  : [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.03),
                        blurRadius: 4,
                        offset: const Offset(0, 1),
                      ),
                    ],
            ),
            child: Row(
              children: [
                Container(
                  width: 36,
                  height: 36,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: badgeColor.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(iconData, color: badgeColor, size: 18),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${DateFormat('MMMM').format(now)} $day, ${now.year}',
                        style: TextStyle(color: isDark ? Colors.white : const Color(0xFF0F172A), fontSize: 13, fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        timeText,
                        style: TextStyle(color: isDark ? Colors.white54 : const Color(0xFF64748B), fontSize: 11),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                  decoration: BoxDecoration(
                    color: badgeColor.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(6),
                    border: Border.all(color: badgeColor.withValues(alpha: 0.3)),
                  ),
                  child: Text(
                    badgeText,
                    style: TextStyle(
                      color: badgeColor,
                      fontSize: 10.5,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
          );
        }),
      ],
    );
  }
}
