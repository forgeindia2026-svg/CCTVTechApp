import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';

import '../bloc/attendance_bloc.dart';
import '../bloc/attendance_state.dart';
import '../../domain/entities/attendance_entity.dart';
import '../screens/punch_in_modal.dart';
import '../screens/punch_out_modal.dart';

class AttendanceCard extends StatelessWidget {
  const AttendanceCard({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AttendanceBloc, AttendanceState>(
      builder: (context, state) {
        if (state is AttendanceLoading) {
          return Card(
            elevation: 4,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
            child: Container(
              height: 140,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(20),
                color: const Color(0xFF1E293B),
              ),
              child: const Center(
                child: CircularProgressIndicator(color: Color(0xFFF97316)),
              ),
            ),
          );
        }

        bool isPunchedIn = false;
        bool isPunchedOut = false;
        String? punchInTimeStr;
        String? punchOutTimeStr;
        DateTime? checkInTimestamp;
        double totalHours = 0;
        String? punchInLocation;

        AttendanceEntity? todayAtt;
        if (state is AttendanceLoaded) {
          todayAtt = state.attendance;
        } else if (state is AttendanceHistoryLoaded) {
          todayAtt = state.todayAttendance;
        } else if (state is AttendanceActionSuccess) {
          todayAtt = state.attendance;
        }

        // Verify that todayAtt belongs strictly to TODAY's date (IST)
        final todayStr = DateFormat('yyyy-MM-dd').format(DateTime.now());
        if (todayAtt != null) {
          final attDate = todayAtt.date.split('T')[0];
          if (attDate != todayStr) {
            // Outdated session from yesterday or earlier; do not treat as active today
            todayAtt = null;
          }
        }

        if (todayAtt != null) {
          isPunchedIn = true;
          checkInTimestamp = todayAtt.checkInTimestamp;
          punchInTimeStr = todayAtt.checkInTime.isNotEmpty
              ? todayAtt.checkInTime
              : DateFormat.jm().format(todayAtt.checkInTimestamp);
          isPunchedOut = todayAtt.checkOutTimestamp != null ||
              (todayAtt.checkOutTime != null && todayAtt.checkOutTime!.isNotEmpty);
          punchOutTimeStr = todayAtt.checkOutTime;
          totalHours = todayAtt.totalHours;
          punchInLocation = todayAtt.location;
        }

        return Card(
          elevation: 6,
          shadowColor: isPunchedOut
              ? Colors.black26
              : isPunchedIn
                  ? const Color(0xFF0D9488).withValues(alpha: 0.3)
                  : const Color(0xFFF97316).withValues(alpha: 0.35),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.all(22),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              gradient: LinearGradient(
                colors: isPunchedOut
                    ? [const Color(0xFF1E293B), const Color(0xFF0F172A)]
                    : isPunchedIn
                        ? [const Color(0xFF0D9488), const Color(0xFF047857)]
                        : [const Color(0xFFFF9800), const Color(0xFFF57C00)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              border: Border.all(
                color: isPunchedOut
                    ? const Color(0xFF10B981).withValues(alpha: 0.4)
                    : isPunchedIn
                        ? Colors.tealAccent.withValues(alpha: 0.4)
                        : Colors.orangeAccent.withValues(alpha: 0.3),
                width: 1.5,
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header Row
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        Text(
                          'Today\'s Attendance',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 0.3,
                          ),
                        ),
                        const SizedBox(width: 8),
                        if (isPunchedIn && !isPunchedOut)
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                            decoration: BoxDecoration(
                              color: Colors.black26,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: const Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                _PulsingLiveDot(),
                                SizedBox(width: 5),
                                Text(
                                  'ON DUTY',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 10,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ],
                            ),
                          ),
                      ],
                    ),
                    Icon(
                      isPunchedOut
                          ? Icons.check_circle_rounded
                          : isPunchedIn
                              ? Icons.work_history_rounded
                              : Icons.access_time_filled_rounded,
                      color: isPunchedOut
                          ? const Color(0xFF10B981)
                          : Colors.white,
                      size: 26,
                    ),
                  ],
                ),
                const SizedBox(height: 14),

                // State 1: Not Punched In
                if (!isPunchedIn) ...[
                  const Text(
                    'You haven\'t punched in yet.',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 14,
                      fontWeight: FontWeight.w400,
                    ),
                  ),
                  const SizedBox(height: 18),
                  ElevatedButton(
                    onPressed: () {
                      showModalBottomSheet(
                        context: context,
                        isScrollControlled: true,
                        backgroundColor: Colors.transparent,
                        builder: (ctx) => BlocProvider.value(
                          value: context.read<AttendanceBloc>(),
                          child: const PunchInModal(),
                        ),
                      );
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.white,
                      foregroundColor: const Color(0xFFE65100),
                      minimumSize: const Size(double.infinity, 46),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                      elevation: 2,
                    ),
                    child: const Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.camera_alt_outlined, size: 18),
                        SizedBox(width: 8),
                        Text(
                          'Punch In',
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                ]
                // State 2: Punched In & Active Duty (Live Timer)
                else if (isPunchedIn && !isPunchedOut) ...[
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Punched in at $punchInTimeStr',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 15,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          if (punchInLocation != null && punchInLocation.isNotEmpty) ...[
                            const SizedBox(height: 4),
                            Row(
                              children: [
                                const Icon(Icons.location_on, size: 13, color: Colors.white70),
                                const SizedBox(width: 4),
                                ConstrainedBox(
                                  constraints: const BoxConstraints(maxWidth: 220),
                                  child: Text(
                                    punchInLocation,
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
                      if (checkInTimestamp != null)
                        _LiveDutyTimerWidget(startTime: checkInTimestamp),
                    ],
                  ),
                  const SizedBox(height: 18),
                  ElevatedButton(
                    onPressed: () {
                      showModalBottomSheet(
                        context: context,
                        isScrollControlled: true,
                        backgroundColor: Colors.transparent,
                        builder: (ctx) => BlocProvider.value(
                          value: context.read<AttendanceBloc>(),
                          child: const PunchOutModal(),
                        ),
                      );
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.white,
                      foregroundColor: const Color(0xFF0F766E),
                      minimumSize: const Size(double.infinity, 46),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                      elevation: 2,
                    ),
                    child: const Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.logout_rounded, size: 18),
                        SizedBox(width: 8),
                        Text(
                          'End Day & Punch Out',
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                ]
                // State 3: Punched Out / Duty Completed
                else ...[
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: const Color(0xFF10B981).withValues(alpha: 0.15),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(Icons.done_all_rounded, color: Color(0xFF10B981), size: 20),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Duty Completed for Today',
                              style: TextStyle(
                                color: Color(0xFF10B981),
                                fontSize: 15,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              'In: $punchInTimeStr  •  Out: ${punchOutTimeStr ?? "Done"}'
                              '${totalHours > 0 ? "  •  ${totalHours.toStringAsFixed(2)} hrs" : ""}',
                              style: const TextStyle(color: Colors.white70, fontSize: 12),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        );
      },
    );
  }
}

/// Pulsing live green indicator for active duty
class _PulsingLiveDot extends StatefulWidget {
  const _PulsingLiveDot();

  @override
  State<_PulsingLiveDot> createState() => _PulsingLiveDotState();
}

class _PulsingLiveDotState extends State<_PulsingLiveDot> with SingleTickerProviderStateMixin {
  late AnimationController _anim;

  @override
  void initState() {
    super.initState();
    _anim = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _anim.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _anim,
      builder: (context, child) {
        return Container(
          width: 7,
          height: 7,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: Color.lerp(Colors.tealAccent, Colors.greenAccent, _anim.value),
            boxShadow: [
              BoxShadow(
                color: Colors.greenAccent.withValues(alpha: 0.8 * _anim.value),
                blurRadius: 6,
                spreadRadius: 1,
              ),
            ],
          ),
        );
      },
    );
  }
}

/// Dynamic live ticking timer widget
class _LiveDutyTimerWidget extends StatefulWidget {
  final DateTime startTime;

  const _LiveDutyTimerWidget({required this.startTime});

  @override
  State<_LiveDutyTimerWidget> createState() => _LiveDutyTimerWidgetState();
}

class _LiveDutyTimerWidgetState extends State<_LiveDutyTimerWidget> {
  Timer? _ticker;
  late Duration _elapsed;

  @override
  void initState() {
    super.initState();
    _updateElapsed();
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) {
        setState(() {
          _updateElapsed();
        });
      }
    });
  }

  void _updateElapsed() {
    final diff = DateTime.now().difference(widget.startTime);
    _elapsed = diff.isNegative ? Duration.zero : diff;
  }

  @override
  void dispose() {
    _ticker?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final hours = _elapsed.inHours.toString().padLeft(2, '0');
    final minutes = (_elapsed.inMinutes % 60).toString().padLeft(2, '0');
    final seconds = (_elapsed.inSeconds % 60).toString().padLeft(2, '0');

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.black26,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: Colors.white24, width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          const Text(
            'DUTY TIME',
            style: TextStyle(color: Colors.white60, fontSize: 9, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 1),
          Text(
            '$hours:$minutes:$seconds',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 13,
              fontWeight: FontWeight.bold,
              fontFamily: 'monospace',
            ),
          ),
        ],
      ),
    );
  }
}
