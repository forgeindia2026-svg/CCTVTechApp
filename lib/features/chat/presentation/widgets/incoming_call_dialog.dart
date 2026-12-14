import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_callkit_incoming/flutter_callkit_incoming.dart';
import '../../../../core/routes/app_router.dart';
import '../../../../core/services/ringtone_service.dart';
import '../../data/services/call_signaling_service.dart';

class IncomingCallDialog extends StatefulWidget {
  final Map<String, dynamic> callData;
  final String myId;
  final String myName;
  final String myRole;

  const IncomingCallDialog({
    super.key,
    required this.callData,
    required this.myId,
    required this.myName,
    required this.myRole,
  });

  static bool isShowing = false;

  static void show(
    BuildContext context, {
    required Map<String, dynamic> callData,
    required String myId,
    required String myName,
    required String myRole,
  }) {
    if (isShowing) {
      debugPrint('🛡️ IncomingCallDialog is already open, ignoring duplicate alert.');
      return;
    }
    isShowing = true;
    showDialog(
      context: context,
      barrierDismissible: false,
      barrierColor: Colors.black.withValues(alpha: 0.8),
      builder: (_) => IncomingCallDialog(
        callData: callData,
        myId: myId,
        myName: myName,
        myRole: myRole,
      ),
    ).then((_) {
      isShowing = false;
    });
  }

  @override
  State<IncomingCallDialog> createState() => _IncomingCallDialogState();
}

class _IncomingCallDialogState extends State<IncomingCallDialog> with SingleTickerProviderStateMixin {
  final _signaling = CallSignalingService();
  late AnimationController _animController;
  StreamSubscription? _subCancelled;
  StreamSubscription? _subEnded;

  @override
  void initState() {
    super.initState();
    RingtoneService().playIncomingRing();

    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    )..repeat(reverse: true);

    _subCancelled = _signaling.callCancelledStream.listen((_) {
      RingtoneService().stop();
      if (mounted) Navigator.of(context).pop();
    });

    _subEnded = _signaling.callEndedStream.listen((_) {
      RingtoneService().stop();
      if (mounted) Navigator.of(context).pop();
    });
  }

  @override
  void dispose() {
    IncomingCallDialog.isShowing = false;
    RingtoneService().stop();
    _animController.dispose();
    _subCancelled?.cancel();
    _subEnded?.cancel();
    super.dispose();
  }

  Color _getRoleColor(String? role) {
    switch ((role ?? '').toUpperCase()) {
      case 'ADMIN': return const Color(0xFF3B82F6);
      case 'HR': return const Color(0xFFA855F7);
      default: return const Color(0xFF10B981);
    }
  }

  String _getInitials(String name) {
    final parts = name.trim().split(RegExp(r'\s+'));
    if (parts.isEmpty) return '?';
    if (parts.length == 1) return parts[0][0].toUpperCase();
    return (parts[0][0] + parts[1][0]).toUpperCase();
  }

  void _reject() {
    RingtoneService().stop();
    FlutterCallkitIncoming.endAllCalls();
    final callerId = widget.callData['callerId']?.toString() ?? widget.callData['from']?.toString() ?? '';
    final isGroup = widget.callData['isGroup'] == true;
    _signaling.rejectCall(to: callerId, isGroup: isGroup);
    Navigator.of(context).pop();
  }

  void _accept() {
    RingtoneService().stop();
    final callerId = widget.callData['callerId']?.toString() ?? widget.callData['from']?.toString() ?? '';
    final callerName = widget.callData['callerName']?.toString() ?? widget.callData['fromName']?.toString() ?? 'Caller';
    final callerRole = widget.callData['callerRole']?.toString() ?? widget.callData['fromRole']?.toString() ?? 'TECHNICIAN';
    final channel = widget.callData['channel']?.toString() ?? '';
    final withVideo = widget.callData['withVideo'] == true || widget.callData['withVideo'] == 'true';
    final isGroup = widget.callData['isGroup'] == true;

    _signaling.acceptCall(to: callerId, isGroup: isGroup);
    Navigator.of(context).pop();

    AppRouter.pushCallScreen({
      'channel': channel,
      'contact': {
        '_id': callerId,
        'id': callerId,
        'name': callerName,
        'role': callerRole,
        'isGroup': isGroup,
      },
      'myId': widget.myId,
      'myName': widget.myName,
      'myRole': widget.myRole,
      'withVideo': withVideo,
      'isCaller': false,
    });
  }

  @override
  Widget build(BuildContext context) {
    final callerName = widget.callData['callerName']?.toString() ?? widget.callData['fromName']?.toString() ?? 'Incoming Call';
    final callerRole = widget.callData['callerRole']?.toString() ?? widget.callData['fromRole']?.toString() ?? 'TECHNICIAN';
    final withVideo = widget.callData['withVideo'] == true || widget.callData['withVideo'] == 'true';
    final isGroup = widget.callData['isGroup'] == true;
    final color = _getRoleColor(callerRole);

    return Dialog(
      backgroundColor: Colors.transparent,
      elevation: 0,
      child: Container(
        width: 320,
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
        decoration: BoxDecoration(
          color: const Color(0xFF1E293B),
          borderRadius: BorderRadius.circular(28),
          border: Border.all(color: Colors.white.withValues(alpha: 0.12)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.6),
              blurRadius: 30,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Calling mode badge
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  withVideo ? Icons.videocam_rounded : Icons.call_rounded,
                  color: color,
                  size: 18,
                ),
                const SizedBox(width: 8),
                Text(
                  withVideo ? 'Incoming Video Call' : 'Incoming Voice Call',
                  style: TextStyle(
                    color: color,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 0.5,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),

            // Pulsing Avatar
            ScaleTransition(
              scale: Tween<double>(begin: 0.94, end: 1.06).animate(
                CurvedAnimation(parent: _animController, curve: Curves.easeInOut),
              ),
              child: Container(
                width: 90,
                height: 90,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: LinearGradient(
                    colors: [color, color.withValues(alpha: 0.6)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: color.withValues(alpha: 0.4),
                      blurRadius: 24,
                      spreadRadius: 4,
                    ),
                  ],
                ),
                child: Center(
                  child: Text(
                    isGroup ? '👥' : _getInitials(callerName),
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 32,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 20),

            // Caller Name
            Text(
              callerName,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 4),
            Text(
              isGroup ? 'Group Call' : callerRole,
              style: TextStyle(
                color: Colors.white.withValues(alpha: 0.5),
                fontSize: 12,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 36),

            // Action Buttons: Reject & Accept
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                // Decline (Red)
                Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    GestureDetector(
                      onTap: _reject,
                      child: Container(
                        width: 58,
                        height: 58,
                        decoration: const BoxDecoration(
                          color: Color(0xFFEF4444),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.call_end_rounded,
                          color: Colors.white,
                          size: 28,
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Decline',
                      style: TextStyle(color: Colors.white70, fontSize: 12),
                    ),
                  ],
                ),

                // Accept (Green)
                Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    GestureDetector(
                      onTap: _accept,
                      child: Container(
                        width: 58,
                        height: 58,
                        decoration: const BoxDecoration(
                          color: Color(0xFF10B981),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          withVideo ? Icons.videocam_rounded : Icons.call_rounded,
                          color: Colors.white,
                          size: 28,
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Accept',
                      style: TextStyle(color: Colors.white70, fontSize: 12),
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
