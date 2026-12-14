import 'dart:async';
import 'dart:convert';
import 'dart:math';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:permission_handler/permission_handler.dart';
import 'package:agora_rtc_engine/agora_rtc_engine.dart';
import 'package:flutter_callkit_incoming/flutter_callkit_incoming.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/constants/app_config.dart';
import '../../../../core/routes/app_router.dart';
import '../../../../core/routes/app_routes.dart';
import '../../../../core/services/ringtone_service.dart';
import '../../../../core/theme/sk_colors.dart';
import '../../data/services/call_signaling_service.dart';

class CallScreen extends StatefulWidget {
  static bool isScreenMounted = false;

  final String channel;
  final Map<String, dynamic> contact;
  final String myId;
  final String myName;
  final String myRole;
  final bool withVideo;
  final bool isCaller;

  const CallScreen({
    super.key,
    required this.channel,
    required this.contact,
    required this.myId,
    required this.myName,
    required this.myRole,
    required this.withVideo,
    required this.isCaller,
  });

  @override
  State<CallScreen> createState() => _CallScreenState();
}

class _CallScreenState extends State<CallScreen> with SingleTickerProviderStateMixin {
  final _signaling = CallSignalingService();
  RtcEngine? _engine;
  VideoViewController? _localVideoController;
  VideoViewController? _remoteVideoController;

  bool _isConnecting = true;
  bool _isConnected = false;
  bool _isMuted = false;
  late bool _isVideoOff;
  bool _isSpeakerOn = true;
  bool _isRemoteVideoMuted = false;
  int? _remoteUid;
  late final int _myUid;

  int _callSeconds = 0;
  Timer? _timer;
  late AnimationController _pulseController;

  StreamSubscription? _subAccepted;
  StreamSubscription? _subRejected;
  StreamSubscription? _subCancelled;
  StreamSubscription? _subEnded;

  @override
  void initState() {
    super.initState();
    CallScreen.isScreenMounted = true;
    _isVideoOff = !widget.withVideo;
    _myUid = Random().nextInt(90000) + 10000;
    _signaling.isInCall = true;
    AppRouter.isCallActiveNotifier.value = true;

    if (widget.isCaller) {
      RingtoneService().playOutgoingRing();
    }

    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat(reverse: true);

    _listenSignaling();
    _initAgoraAndJoin();
  }

  void _listenSignaling() {
    _subAccepted = _signaling.callAcceptedStream.listen((_) {
      RingtoneService().stop();
      debugPrint('📞 Signaling: Callee accepted the call');
      if (mounted) {
        setState(() {
          _isConnecting = false;
          _isConnected = true;
        });
        _startCallTimer();
      }
    });

    _subRejected = _signaling.callRejectedStream.listen((_) {
      RingtoneService().stop();
      _showMessageAndEnd('Call declined');
    });

    _subCancelled = _signaling.callCancelledStream.listen((_) {
      RingtoneService().stop();
      _showMessageAndEnd('Call cancelled');
    });

    _subEnded = _signaling.callEndedStream.listen((_) {
      RingtoneService().stop();
      _showMessageAndEnd('Call ended');
    });
  }

  void _showMessageAndEnd(String message) {
    if (!mounted) return;
    try {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(message),
          duration: const Duration(seconds: 2),
          behavior: SnackBarBehavior.floating,
        ),
      );
    } catch (_) {}
    _endCall(notifySignaling: false);
  }

  Future<void> _initAgoraAndJoin() async {
    try {
      debugPrint('🎙️ Agora: Checking permissions for channel: ${widget.channel}, myUid: $_myUid');
      if (!kIsWeb) {
        final micStatus = await Permission.microphone.request();
        debugPrint('🎙️ Agora: Microphone permission status: $micStatus');
        if (widget.withVideo) {
          final camStatus = await Permission.camera.request();
          debugPrint('🎙️ Agora: Camera permission status: $camStatus');
        }
      }

      // Fetch RTC token from backend
      final base = AppConfig.apiBaseUrl;
      debugPrint('🎙️ Agora: Requesting token from $base/agora/token');
      final res = await http.post(
        Uri.parse('$base/agora/token'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'channelName': widget.channel,
          'uid': _myUid,
        }),
      ).timeout(const Duration(seconds: 10));

      String token = '';
      String appId = AppConfig.agoraAppId;

      if (res.statusCode == 200) {
        final data = jsonDecode(res.body);
        if (data['success'] == true) {
          token = data['token'] ?? '';
          if (data['appId'] != null && (data['appId'] as String).isNotEmpty) {
            appId = data['appId'];
          }
        }
      }
      debugPrint('🎙️ Agora: Token status -> appId: $appId, tokenLength: ${token.length}');

      _engine = createAgoraRtcEngine();
      await _engine!.initialize(RtcEngineContext(
        appId: appId,
        channelProfile: ChannelProfileType.channelProfileCommunication,
      ));
      debugPrint('🎙️ Agora: RtcEngine initialized with channelProfileCommunication');

      _engine!.registerEventHandler(
        RtcEngineEventHandler(
          onJoinChannelSuccess: (RtcConnection connection, int elapsed) {
            debugPrint('✅ Agora onJoinChannelSuccess: channel=${connection.channelId}, localUid=${connection.localUid}');
            if (mounted) {
              setState(() {
                _isConnecting = false;
                if (!widget.isCaller) {
                  // Callee answered and joined -> connected!
                  _isConnected = true;
                  _startCallTimer();
                  RingtoneService().stop();
                } else {
                  // Caller joined Agora -> still waiting for callee to answer!
                  _isConnected = false;
                }
              });
            }
            try { _engine?.setDefaultAudioRouteToSpeakerphone(_isSpeakerOn); } catch (_) {}
            try { _engine?.setEnableSpeakerphone(_isSpeakerOn); } catch (_) {}
            try { _engine?.adjustRecordingSignalVolume(100); } catch (_) {}
            try { _engine?.adjustPlaybackSignalVolume(100); } catch (_) {}
          },
          onUserJoined: (RtcConnection connection, int remoteUid, int elapsed) {
            debugPrint('✅ Agora onUserJoined: remoteUid=$remoteUid');
            RingtoneService().stop();
            if (mounted) {
              setState(() {
                _remoteUid = remoteUid;
                _isConnecting = false;
                _isConnected = true;
                if (widget.withVideo && _engine != null) {
                  _remoteVideoController = VideoViewController.remote(
                    rtcEngine: _engine!,
                    canvas: VideoCanvas(
                      uid: remoteUid,
                      renderMode: RenderModeType.renderModeHidden,
                    ),
                    connection: connection,
                    useAndroidSurfaceView: true,
                  );
                }
              });
              _startCallTimer();
            }
          },
          onFirstRemoteVideoFrame: (RtcConnection connection, int remoteUid, int width, int height, int elapsed) {
            debugPrint('📹 Agora onFirstRemoteVideoFrame: remoteUid=$remoteUid');
            if (mounted && widget.withVideo && _engine != null) {
              setState(() {
                _remoteUid = remoteUid;
                _remoteVideoController ??= VideoViewController.remote(
                  rtcEngine: _engine!,
                  canvas: VideoCanvas(
                    uid: remoteUid,
                    renderMode: RenderModeType.renderModeHidden,
                  ),
                  connection: connection,
                  useAndroidSurfaceView: true,
                );
              });
            }
          },
          onUserMuteVideo: (RtcConnection connection, int remoteUid, bool muted) {
            debugPrint('📹 Agora onUserMuteVideo: $remoteUid, muted: $muted');
            if (mounted) {
              setState(() {
                _isRemoteVideoMuted = muted;
              });
            }
          },
          onUserOffline: (RtcConnection connection, int remoteUid, UserOfflineReasonType reason) {
            debugPrint('📴 Agora onUserOffline: $remoteUid, reason: $reason');
            RingtoneService().stop();
            _showMessageAndEnd('User disconnected');
          },
          onError: (ErrorCodeType err, String msg) {
            debugPrint('❌ Agora onError: $err, $msg');
          },
        ),
      );

      // Safe audio setup for crystal-clear two-way VoIP audio
      try {
        await _engine!.setAudioProfile(
          profile: AudioProfileType.audioProfileSpeechStandard,
          scenario: AudioScenarioType.audioScenarioGameStreaming,
        );
        await _engine!.enableAudio();
        await _engine!.enableLocalAudio(true);
      } catch (e) {
        debugPrint('⚠️ Agora audio setup error: $e');
      }

      // Video preview setup
      if (widget.withVideo) {
        await _engine!.enableVideo();
        await _engine!.startPreview();
        if (mounted) {
          setState(() {
            _localVideoController = VideoViewController(
              rtcEngine: _engine!,
              canvas: const VideoCanvas(
                uid: 0,
                renderMode: RenderModeType.renderModeHidden,
              ),
              useAndroidSurfaceView: true,
            );
          });
        }
      } else {
        await _engine!.disableVideo();
      }

      // Join channel
      debugPrint('🎙️ Agora: Calling joinChannel for ${widget.channel} as uid $_myUid');
      await _engine!.joinChannel(
        token: token,
        channelId: widget.channel,
        uid: _myUid,
        options: ChannelMediaOptions(
          clientRoleType: ClientRoleType.clientRoleBroadcaster,
          channelProfile: ChannelProfileType.channelProfileCommunication,
          publishCameraTrack: widget.withVideo,
          publishMicrophoneTrack: true,
          autoSubscribeAudio: true,
          autoSubscribeVideo: widget.withVideo,
        ),
      );
      debugPrint('🎙️ Agora: joinChannel call completed successfully');
    } catch (e, stack) {
      debugPrint('⚠️ Agora join error: $e\n$stack');
      if (mounted) {
        setState(() => _isConnecting = false);
      }
    }
  }

  void _startCallTimer() {
    if (_timer != null) return;
    _callSeconds = 0;
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (mounted) {
        setState(() => _callSeconds++);
      }
    });
  }

  String _formatCallDuration() {
    final m = (_callSeconds ~/ 60).toString().padLeft(2, '0');
    final s = (_callSeconds % 60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  Future<void> _toggleMute() async {
    setState(() => _isMuted = !_isMuted);
    await _engine?.muteLocalAudioStream(_isMuted);
  }

  Future<void> _toggleVideo() async {
    setState(() => _isVideoOff = !_isVideoOff);
    await _engine?.muteLocalVideoStream(_isVideoOff);
  }

  Future<void> _switchCamera() async {
    await _engine?.switchCamera();
  }

  Future<void> _toggleSpeaker() async {
    setState(() => _isSpeakerOn = !_isSpeakerOn);
    await _engine?.setEnableSpeakerphone(_isSpeakerOn);
  }

  Future<void> _endCall({bool notifySignaling = true}) async {
    RingtoneService().stop();
    FlutterCallkitIncoming.endAllCalls();
    _timer?.cancel();
    _timer = null;

    if (notifySignaling) {
      final recipientId = widget.contact['_id']?.toString() ?? widget.contact['id']?.toString() ?? '';
      final isGroup = widget.contact['isGroup'] == true;
      if (!_isConnected && widget.isCaller) {
        _signaling.cancelCall(to: recipientId, isGroup: isGroup);
      } else {
        _signaling.endCall(to: recipientId, isGroup: isGroup);
      }
    }

    _signaling.isInCall = false;
    CallScreen.isScreenMounted = false;
    AppRouter.isCallActiveNotifier.value = false;

    // Pop the screen immediately or navigate cleanly to home
    if (mounted) {
      final nav = Navigator.of(context);
      if (nav.canPop()) {
        nav.pop();
      } else {
        context.go(AppRoutes.home);
      }
    }

    final engine = _engine;
    _engine = null;
    _localVideoController?.dispose();
    _localVideoController = null;
    _remoteVideoController?.dispose();
    _remoteVideoController = null;

    if (engine != null) {
      Future(() async {
        try {
          await engine.leaveChannel().timeout(const Duration(milliseconds: 800));
        } catch (_) {}
        try {
          await engine.release().timeout(const Duration(milliseconds: 800));
        } catch (_) {}
      });
    }
  }

  @override
  void dispose() {
    CallScreen.isScreenMounted = false;
    _signaling.isInCall = false;
    AppRouter.isCallActiveNotifier.value = false;
    RingtoneService().stop();
    FlutterCallkitIncoming.endAllCalls();
    _timer?.cancel();
    _pulseController.dispose();
    _subAccepted?.cancel();
    _subRejected?.cancel();
    _subCancelled?.cancel();
    _subEnded?.cancel();

    final engine = _engine;
    _engine = null;
    _localVideoController?.dispose();
    _localVideoController = null;
    _remoteVideoController?.dispose();
    _remoteVideoController = null;

    if (engine != null) {
      Future(() async {
        try {
          await engine.leaveChannel().timeout(const Duration(milliseconds: 800));
        } catch (_) {}
        try {
          await engine.release().timeout(const Duration(milliseconds: 800));
        } catch (_) {}
      });
    }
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

  @override
  Widget build(BuildContext context) {
    final name = widget.contact['name'] as String? ?? 'Contact';
    final role = widget.contact['role'] as String? ?? 'TECHNICIAN';
    final isGroup = widget.contact['isGroup'] == true;
    final color = _getRoleColor(role);

    return Scaffold(
      backgroundColor: const Color(0xFF0F172A),
      body: SafeArea(
        child: Stack(
          children: [
            // Video Streams or Audio Avatar
            if (widget.withVideo)
              _buildVideoView(color, name, isGroup)
            else
              _buildAudioView(color, name, role, isGroup),

            // Top Header: Contact name & Call Status
            Positioned(
              top: 20,
              left: 20,
              right: 20,
              child: Column(
                children: [
                  Text(
                    name,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      shadows: [Shadow(color: Colors.black54, blurRadius: 8)],
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 6),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                    decoration: BoxDecoration(
                      color: color.withValues(alpha: 0.25),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      isGroup ? 'Group Call' : role,
                      style: TextStyle(
                        color: color,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    _isConnecting
                        ? 'Connecting...'
                        : !_isConnected
                            ? (widget.isCaller ? 'Ringing...' : 'Connecting...')
                            : _formatCallDuration(),
                    style: const TextStyle(
                      color: Colors.white70,
                      fontSize: 15,
                      fontWeight: FontWeight.w500,
                      letterSpacing: 0.5,
                      shadows: [Shadow(color: Colors.black54, blurRadius: 6)],
                    ),
                  ),
                ],
              ),
            ),

            // Bottom Floating Controls
            Positioned(
              bottom: 30,
              left: 20,
              right: 20,
              child: _buildControlsBar(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAudioView(Color color, String name, String role, bool isGroup) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          ScaleTransition(
            scale: Tween<double>(begin: 0.95, end: 1.08).animate(
              CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
            ),
            child: Container(
              width: 140,
              height: 140,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: LinearGradient(
                  colors: [color, color.withValues(alpha: 0.6)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                boxShadow: [
                  BoxShadow(
                    color: color.withValues(alpha: 0.35),
                    blurRadius: 36,
                    spreadRadius: 8,
                  ),
                ],
              ),
              child: Center(
                child: Text(
                  isGroup ? '👥' : _getInitials(name),
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 44,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 80),
        ],
      ),
    );
  }

  Widget _buildVideoView(Color color, String name, bool isGroup) {
    return Stack(
      children: [
        // Remote Video (Full Screen)
        if (_engine != null && _remoteUid != null && _remoteVideoController != null && !_isRemoteVideoMuted)
          AgoraVideoView(
            controller: _remoteVideoController!,
          )
        else
          Container(
            color: const Color(0xFF0F172A),
            child: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    width: 100,
                    height: 100,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: color.withValues(alpha: 0.2),
                      border: Border.all(color: color.withValues(alpha: 0.4), width: 2),
                    ),
                    child: Center(
                      child: Text(
                        isGroup ? '👥' : _getInitials(name),
                        style: TextStyle(color: color, fontSize: 32, fontWeight: FontWeight.bold),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    _isConnecting
                        ? 'Connecting...'
                        : !_isConnected
                            ? (widget.isCaller ? 'Ringing...' : 'Connecting...')
                            : (_isRemoteVideoMuted ? 'Remote camera paused' : 'Waiting for remote camera...'),
                    style: const TextStyle(color: Colors.white54, fontSize: 14),
                  ),
                ],
              ),
            ),
          ),

        // Local Video Preview (Picture in Picture)
        if (_engine != null && !_isVideoOff && _localVideoController != null)
          Positioned(
            top: 20,
            right: 20,
            width: 110,
            height: 160,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: Colors.white24, width: 2),
                ),
                child: AgoraVideoView(
                  controller: _localVideoController!,
                ),
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildControlsBar() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      decoration: BoxDecoration(
        color: const Color(0xFF1E293B).withValues(alpha: 0.92),
        borderRadius: BorderRadius.circular(32),
        border: Border.all(color: Colors.white.withValues(alpha: 0.1)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.4),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          // Mute / Unmute
          _circleButton(
            icon: _isMuted ? Icons.mic_off_rounded : Icons.mic_rounded,
            color: _isMuted ? const Color(0xFFEF4444) : Colors.white24,
            iconColor: Colors.white,
            onTap: _toggleMute,
          ),

          // Video On / Off (if video call)
          if (widget.withVideo)
            _circleButton(
              icon: _isVideoOff ? Icons.videocam_off_rounded : Icons.videocam_rounded,
              color: _isVideoOff ? const Color(0xFFEF4444) : Colors.white24,
              iconColor: Colors.white,
              onTap: _toggleVideo,
            ),

          // Switch Camera (if video call)
          if (widget.withVideo)
            _circleButton(
              icon: Icons.flip_camera_ios_rounded,
              color: Colors.white24,
              iconColor: Colors.white,
              onTap: _switchCamera,
            ),

          // Speaker Toggle
          _circleButton(
            icon: _isSpeakerOn ? Icons.volume_up_rounded : Icons.volume_off_rounded,
            color: _isSpeakerOn ? SkColors.primary : Colors.white24,
            iconColor: Colors.white,
            onTap: _toggleSpeaker,
          ),

          // End Call Button (Red circle)
          GestureDetector(
            onTap: () => _endCall(),
            child: Container(
              width: 56,
              height: 56,
              decoration: const BoxDecoration(
                color: Color(0xFFEF4444),
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: Color(0x66EF4444),
                    blurRadius: 14,
                    spreadRadius: 2,
                  ),
                ],
              ),
              child: const Icon(
                Icons.call_end_rounded,
                color: Colors.white,
                size: 28,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _circleButton({
    required IconData icon,
    required Color color,
    required Color iconColor,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 48,
        height: 48,
        decoration: BoxDecoration(
          color: color,
          shape: BoxShape.circle,
        ),
        child: Icon(icon, color: iconColor, size: 22),
      ),
    );
  }
}
