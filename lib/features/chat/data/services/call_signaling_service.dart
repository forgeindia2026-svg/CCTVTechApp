import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:socket_io_client/socket_io_client.dart' as socket_io;
import '../../../../core/constants/app_config.dart';

class CallSignalingService {
  static final CallSignalingService _instance = CallSignalingService._internal();
  factory CallSignalingService() => _instance;
  CallSignalingService._internal();

  socket_io.Socket? _socket;
  String? _userId;
  String? _userName;
  String? _userRole;
  bool isInCall = false;

  String get userId => _userId ?? '';
  String get userName => _userName ?? 'Technician';
  String get userRole => _userRole ?? 'TECHNICIAN';

  final _incomingCallController = StreamController<Map<String, dynamic>>.broadcast();
  final _callAcceptedController = StreamController<Map<String, dynamic>>.broadcast();
  final _callRejectedController = StreamController<Map<String, dynamic>>.broadcast();
  final _callCancelledController = StreamController<Map<String, dynamic>>.broadcast();
  final _callEndedController = StreamController<Map<String, dynamic>>.broadcast();
  final _orderApprovedController = StreamController<Map<String, dynamic>>.broadcast();
  final _announcementController = StreamController<Map<String, dynamic>>.broadcast();
  final _jobAssignedController = StreamController<Map<String, dynamic>>.broadcast();

  Stream<Map<String, dynamic>> get incomingCallStream => _incomingCallController.stream;
  Stream<Map<String, dynamic>> get callAcceptedStream => _callAcceptedController.stream;
  Stream<Map<String, dynamic>> get callRejectedStream => _callRejectedController.stream;
  Stream<Map<String, dynamic>> get callCancelledStream => _callCancelledController.stream;
  Stream<Map<String, dynamic>> get callEndedStream => _callEndedController.stream;
  Stream<Map<String, dynamic>> get orderApprovedStream => _orderApprovedController.stream;
  Stream<Map<String, dynamic>> get announcementStream => _announcementController.stream;
  Stream<Map<String, dynamic>> get jobAssignedStream => _jobAssignedController.stream;

  void init({
    required String userId,
    required String userName,
    required String userRole,
  }) {
    if (_socket != null && _userId == userId && _socket!.connected) return;

    _userId = userId;
    _userName = userName;
    _userRole = userRole;

    final base = AppConfig.apiBaseUrl;
    final socketUrl = base.endsWith('/api') ? base.substring(0, base.length - 4) : base;

    try {
      _socket?.dispose();
      _socket = socket_io.io(
        socketUrl,
        socket_io.OptionBuilder()
            .setTransports(['websocket', 'polling'])
            .enableAutoConnect()
            .enableReconnection()
            .build(),
      );

      _pendingSocketActions.clear();

      _socket!.onConnect((_) {
        debugPrint('🔌 CallSignalingService: Connected to $socketUrl');
        _socket!.emit('join_user', _userId);
        _socket!.emit('join_role', _userRole?.toLowerCase() ?? 'technician');
        while (_pendingSocketActions.isNotEmpty) {
          final act = _pendingSocketActions.removeAt(0);
          try {
            act();
          } catch (e) {
            debugPrint('⚠️ Error executing queued socket action: $e');
          }
        }
      });

      _socket!.on('call:incoming', (data) {
        debugPrint('📞 Incoming call event: $data');
        if (data is Map) {
          final mapped = Map<String, dynamic>.from(data);
          if (!isInCall) {
            _incomingCallController.add(mapped);
          } else {
            // Already in a call, reject automatically
            rejectCall(to: mapped['from']?.toString() ?? '', isGroup: mapped['isGroup'] == true);
          }
        }
      });

      _socket!.on('call:accepted', (data) {
        debugPrint('✅ Call accepted event: $data');
        if (data is Map) _callAcceptedController.add(Map<String, dynamic>.from(data));
      });

      _socket!.on('call:rejected', (data) {
        debugPrint('❌ Call rejected event: $data');
        if (data is Map) _callRejectedController.add(Map<String, dynamic>.from(data));
      });

      _socket!.on('call:cancelled', (data) {
        debugPrint('🚫 Call cancelled event: $data');
        if (data is Map) _callCancelledController.add(Map<String, dynamic>.from(data));
      });

      _socket!.on('call:ended', (data) {
        debugPrint('📴 Call ended event: $data');
        if (data is Map) _callEndedController.add(Map<String, dynamic>.from(data));
      });

      _socket!.on('order:approved', (data) {
        debugPrint('🎉 Order approved event: $data');
        if (data is Map) _orderApprovedController.add(Map<String, dynamic>.from(data));
      });

      _socket!.on('job:approved', (data) {
        debugPrint('🎉 Job approved event: $data');
        if (data is Map) _orderApprovedController.add(Map<String, dynamic>.from(data));
      });

      _socket!.on('jobs:refresh', (data) {
        debugPrint('🔄 Jobs refresh event: $data');
        if (data is Map) _orderApprovedController.add(Map<String, dynamic>.from(data));
      });

      _socket!.on('announcement:new', (data) {
        debugPrint('📢 Announcement event: $data');
        if (data is Map) _announcementController.add(Map<String, dynamic>.from(data));
      });

      _socket!.on('job:assigned', (data) {
        debugPrint('📋 Job assigned event: $data');
        if (data is Map) _jobAssignedController.add(Map<String, dynamic>.from(data));
      });

      _socket!.onDisconnect((_) {
        debugPrint('🔌 CallSignalingService: Disconnected');
      });
    } catch (e) {
      debugPrint('⚠️ CallSignalingService init error: $e');
    }
  }

  final List<void Function()> _pendingSocketActions = [];

  void _emitOrQueue(void Function() action) {
    if (_socket != null && _socket!.connected) {
      action();
    } else {
      debugPrint('⏳ Socket not connected yet, queueing signaling action...');
      _pendingSocketActions.add(action);
    }
  }

  void initiateCall({
    required String to,
    required String channel,
    required bool withVideo,
    bool isGroup = false,
  }) {
    _emitOrQueue(() {
      if (_socket == null || _userId == null) return;
      debugPrint('📤 CallSignalingService: Emitting call:initiate -> to: $to, from: $_userId, channel: $channel');
      _socket!.emit('call:initiate', {
        'from': _userId,
        'fromName': _userName ?? 'Technician',
        'fromRole': _userRole ?? 'TECHNICIAN',
        'to': to,
        'channel': channel,
        'withVideo': withVideo,
        'isGroup': isGroup,
      });
    });
  }

  void acceptCall({required String to, bool isGroup = false}) {
    _emitOrQueue(() {
      if (_socket == null || _userId == null) return;
      debugPrint('📤 CallSignalingService: Emitting call:accepted -> to: $to, from: $_userId');
      _socket!.emit('call:accepted', {
        'from': _userId,
        'to': to,
        'isGroup': isGroup,
      });
    });
  }

  void rejectCall({required String to, bool isGroup = false}) {
    _emitOrQueue(() {
      if (_socket == null || _userId == null) return;
      debugPrint('📤 CallSignalingService: Emitting call:rejected -> to: $to, from: $_userId');
      _socket!.emit('call:rejected', {
        'from': _userId,
        'to': to,
        'isGroup': isGroup,
      });
    });
  }

  void cancelCall({required String to, bool isGroup = false}) {
    _emitOrQueue(() {
      if (_socket == null || _userId == null) return;
      debugPrint('📤 CallSignalingService: Emitting call:cancelled -> to: $to, from: $_userId');
      _socket!.emit('call:cancelled', {
        'from': _userId,
        'to': to,
        'isGroup': isGroup,
      });
    });
  }

  void endCall({required String to, bool isGroup = false}) {
    _emitOrQueue(() {
      if (_socket == null || _userId == null) return;
      debugPrint('📤 CallSignalingService: Emitting call:ended -> to: $to, from: $_userId');
      _socket!.emit('call:ended', {
        'from': _userId,
        'to': to,
        'isGroup': isGroup,
      });
    });
  }

  void dispose() {
    _socket?.disconnect();
    _socket?.dispose();
    _socket = null;
  }
}
