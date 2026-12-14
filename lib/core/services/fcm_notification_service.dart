import 'dart:async';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_callkit_incoming/entities/entities.dart';
import 'package:flutter_callkit_incoming/flutter_callkit_incoming.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import '../constants/app_config.dart';
import '../constants/app_constants.dart';
import '../routes/app_router.dart';
import '../routes/app_routes.dart';
import 'flutter_secure_storage_service.dart';
import '../../features/chat/data/services/call_signaling_service.dart';

@pragma('vm:entry-point')
Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  await Firebase.initializeApp();
  debugPrint('🌙 Background FCM Message: ${message.messageId}');
  
  final data = message.data;
  if (data['type'] == 'call') {
    await FcmNotificationService.showCallkitCall(
      callerId: data['from'] ?? data['callerId'] ?? '',
      callerName: data['fromName'] ?? data['callerName'] ?? 'Incoming Call',
      channel: data['channel'] ?? '',
      withVideo: data['withVideo'] == 'true' || data['withVideo'] == true,
    );
    return;
  }

  // If remote message did NOT contain a notification block (pure data message),
  // display via local notification so it creates heads-up status bar alert.
  if (message.notification == null) {
    final rawTitle = (data['title'] ?? data['heading'] ?? data['announcementTitle'] ?? data['subject'] ?? '').toString().trim();
    final rawBody = (data['body'] ?? data['message'] ?? data['content'] ?? data['description'] ?? data['text'] ?? '').toString().trim();

    // CRITICAL: If both title and body are empty (silent background ping/sync), DO NOT SHOW BLANK NOTIFICATION!
    if (rawTitle.isEmpty && rawBody.isEmpty) {
      debugPrint('🛡️ Ignoring empty/silent background FCM message.');
      return;
    }

    final type = (data['type'] ?? '').toString().toLowerCase();
    final String resolvedTitle = rawTitle.isNotEmpty
        ? rawTitle
        : (type == 'announcement'
            ? '📢 New Announcement'
            : type == 'job'
                ? '🔧 Job Update'
                : type == 'chat'
                    ? '💬 New Message'
                    : 'SK CCTV Notification');

    final channelId = data['channelId'] ?? (type == 'announcement' ? 'announcements_channel' : type == 'chat' ? 'chats_channel' : 'jobs_channel');
    final channelName = data['channelName'] ?? (type == 'announcement' ? 'Announcements' : type == 'chat' ? 'Chat Messages' : 'General Notifications');

    await FcmNotificationService.showLocalNotification(
      id: message.hashCode,
      title: resolvedTitle,
      body: rawBody,
      payload: jsonEncode(data),
      channelId: channelId,
      channelName: channelName,
    );
  }
}

class FcmNotificationService {
  static final FcmNotificationService _instance = FcmNotificationService._internal();
  factory FcmNotificationService() => _instance;
  FcmNotificationService._internal();

  static final FlutterLocalNotificationsPlugin _localNotifs = FlutterLocalNotificationsPlugin();
  static bool _isInitialized = false;
  String? _fcmToken;
  String? get fcmToken => _fcmToken;

  static const AndroidNotificationChannel _jobsChannel = AndroidNotificationChannel(
    'jobs_channel',
    'Job Assignments',
    description: 'Notifications for new jobs and assignment updates',
    importance: Importance.max,
    playSound: true,
    enableVibration: true,
  );

  static const AndroidNotificationChannel _earningsChannel = AndroidNotificationChannel(
    'earnings_channel',
    'Job Approvals & Earnings',
    description: 'Notifications for completed jobs approval and wallet earnings',
    importance: Importance.max,
    playSound: true,
    enableVibration: true,
  );

  static const AndroidNotificationChannel _announcementsChannel = AndroidNotificationChannel(
    'announcements_channel',
    'Announcements',
    description: 'Important announcements from admin',
    importance: Importance.max,
    playSound: true,
    enableVibration: true,
  );

  static const AndroidNotificationChannel _chatsChannel = AndroidNotificationChannel(
    'chats_channel',
    'Chat Messages',
    description: 'Incoming chat messages from admin and team',
    importance: Importance.high,
    playSound: true,
    enableVibration: true,
  );

  Future<void> initialize() async {
    if (_isInitialized) return;
    if (kIsWeb) {
      debugPrint('ℹ️ FCM & CallKit are disabled on Web platform');
      _isInitialized = true;
      return;
    }
    try {
      await Firebase.initializeApp();
      FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);

      // Local notifications setup
      const androidInit = AndroidInitializationSettings('@mipmap/ic_launcher');
      const initSettings = InitializationSettings(android: androidInit);

      await _localNotifs.initialize(
        settings: initSettings,
        onDidReceiveNotificationResponse: (response) {
          final payload = response.payload;
          if (payload != null && payload.isNotEmpty) {
            try {
              final decoded = jsonDecode(payload);
              if (decoded is Map<String, dynamic>) {
                handleNotificationData(decoded);
                return;
              }
            } catch (_) {}
            handleNotificationData({'targetRoute': payload});
          }
        },
      );

      // Register Android Channels
      final androidPlatform = _localNotifs.resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>();
      if (androidPlatform != null) {
        await androidPlatform.createNotificationChannel(_jobsChannel);
        await androidPlatform.createNotificationChannel(_earningsChannel);
        await androidPlatform.createNotificationChannel(_announcementsChannel);
        await androidPlatform.createNotificationChannel(_chatsChannel);
        await androidPlatform.requestNotificationsPermission();
      }

      // Request FCM permission
      final messaging = FirebaseMessaging.instance;
      await messaging.requestPermission(
        alert: true,
        badge: true,
        sound: true,
        provisional: false,
      );

      // Retrieve FCM Token
      _fcmToken = await messaging.getToken();
      debugPrint('🔥 Firebase FCM Token: $_fcmToken');

      // Auto-sync token immediately if user is already logged in
      try {
        final storage = FlutterSecureStorageServiceImpl();
        final savedUserId = await storage.read(key: 'user_id') ?? await storage.read(key: AppConstants.userIdKey);
        final savedUserName = await storage.read(key: 'user_name') ?? await storage.read(key: AppConstants.userNameKey);
        if (savedUserId != null && savedUserId.isNotEmpty) {
          debugPrint('📲 Auto-syncing FCM Token on launch for: $savedUserId ($savedUserName)');
          unawaited(syncTokenWithBackend(savedUserId, userName: savedUserName));
        }
      } catch (e) {
        debugPrint('⚠️ Error auto-syncing FCM token on launch: $e');
      }

      // Foreground message listener with deduplication
      final Set<String> recentAlertIds = {};
      FirebaseMessaging.onMessage.listen((RemoteMessage message) {
        debugPrint('🔔 Foreground FCM Message: ${message.data}');
        final data = message.data;
        if (data['type'] == 'call') {
          final isForeground = WidgetsBinding.instance.lifecycleState == AppLifecycleState.resumed;
          if (isForeground) {
            debugPrint('🛡️ App is in foreground, socket incomingCallStream handles dialog. Skipping duplicate CallKit.');
            return;
          }
          showCallkitCall(
            callerId: data['callerId'] ?? data['from'] ?? '',
            callerName: data['callerName'] ?? data['fromName'] ?? 'Incoming Call',
            channel: data['channel'] ?? '',
            withVideo: data['withVideo'] == 'true' || data['withVideo'] == true,
          );
        } else {
          final rawTitle = (message.notification?.title ?? data['title'] ?? data['heading'] ?? data['announcementTitle'] ?? data['subject'] ?? '').toString().trim();
          final rawBody = (message.notification?.body ?? data['body'] ?? data['message'] ?? data['content'] ?? data['description'] ?? data['text'] ?? '').toString().trim();

          // CRITICAL: If both title and body are empty, DO NOT show blank notification!
          if (rawTitle.isEmpty && rawBody.isEmpty) {
            debugPrint('🛡️ Ignoring empty foreground FCM message.');
            return;
          }

          final type = (data['type'] ?? '').toString().toLowerCase();
          final String title = rawTitle.isNotEmpty
              ? rawTitle
              : (type == 'announcement'
                  ? '📢 New Announcement'
                  : type == 'job'
                      ? '🔧 Job Update'
                      : type == 'chat'
                          ? '💬 New Message'
                          : 'SK CCTV Notification');
          final body = rawBody;

          final alertKey = '${message.messageId}_${title}_$body';
          if (recentAlertIds.contains(alertKey)) {
            debugPrint('🛡️ Suppressing duplicate FCM notification: $alertKey');
            return;
          }
          recentAlertIds.add(alertKey);
          if (recentAlertIds.length > 30) recentAlertIds.clear();

          final channelId = data['channelId'] ?? (type == 'announcement' ? 'announcements_channel' : type == 'chat' ? 'chats_channel' : 'jobs_channel');
          final channelName = data['channelName'] ?? (type == 'announcement' ? 'Announcements' : type == 'chat' ? 'Chat Messages' : 'General Notifications');

          showLocalNotification(
            id: message.hashCode,
            title: title,
            body: body,
            payload: jsonEncode(data),
            channelId: channelId,
            channelName: channelName,
          );
        }
      });

      // Notification opened while app in background
      FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
        final Map<String, dynamic> mergedData = Map<String, dynamic>.from(message.data);
        if (message.notification != null) {
          mergedData.putIfAbsent('title', () => message.notification?.title);
          mergedData.putIfAbsent('body', () => message.notification?.body);
        }
        debugPrint('📱 Notification clicked from background: $mergedData');
        handleNotificationData(mergedData);
      });

      // App launched from terminated state via notification click
      FirebaseMessaging.instance.getInitialMessage().then((RemoteMessage? initialMsg) {
        if (initialMsg != null) {
          final Map<String, dynamic> mergedData = Map<String, dynamic>.from(initialMsg.data);
          if (initialMsg.notification != null) {
            mergedData.putIfAbsent('title', () => initialMsg.notification?.title);
            mergedData.putIfAbsent('body', () => initialMsg.notification?.body);
          }
          debugPrint('📱 Notification clicked from terminated state: $mergedData');
          handleNotificationData(mergedData);
        }
      });

      // Callkit Event listener (Accept / Decline on Lock Screen)
      FlutterCallkitIncoming.onEvent.listen((event) async {
        if (event == null) return;
        debugPrint('📞 CallKit event received: ${event.eventName}');
        if (event is CallEventActionCallAccept) {
          debugPrint('📞 CallKit: User accepted call on lock screen: $event');
          CallSignalingService().isInCall = true;
          AppRouter.isCallActiveNotifier.value = true;

          final params = event.callKitParams;
          final extra = params.extra ?? {};
          final channel = extra['channel']?.toString() ?? params.id;
          final callerId = extra['callerId']?.toString() ?? extra['from']?.toString() ?? '';
          final callerName = extra['callerName']?.toString() ?? params.nameCaller ?? 'Incoming Call';
          final withVideo = extra['withVideo'] == true || extra['withVideo'] == 'true';

          if (callerId.isNotEmpty) {
            CallSignalingService().acceptCall(to: callerId);
          }
          try {
            await FlutterCallkitIncoming.setCallConnected(params.id.isNotEmpty ? params.id : channel);
          } catch (_) {}

          final storage = FlutterSecureStorageServiceImpl();
          final savedUserId = await storage.read(key: AppConstants.userIdKey) ?? await storage.read(key: 'user_id') ?? CallSignalingService().userId;
          final savedUserName = await storage.read(key: AppConstants.userNameKey) ?? await storage.read(key: 'user_name') ?? CallSignalingService().userName;
          final savedUserRole = await storage.read(key: 'user_role') ?? CallSignalingService().userRole;

          if (savedUserId.isNotEmpty) {
            CallSignalingService().init(userId: savedUserId, userName: savedUserName, userRole: savedUserRole);
          }

          final callData = {
            'channel': channel,
            'contact': {
              'id': callerId,
              '_id': callerId,
              'name': callerName,
              'role': 'CALLER',
            },
            'myId': savedUserId,
            'myName': savedUserName,
            'myRole': savedUserRole,
            'withVideo': withVideo,
            'isCaller': false,
          };

          AppRouter.pushCallScreen(callData);
        } else if (event is CallEventActionCallDecline) {
          debugPrint('📞 CallKit: User declined call on lock screen: $event');
          final params = event.callKitParams;
          final extra = params.extra ?? {};
          final callerId = extra['callerId']?.toString() ?? extra['from']?.toString() ?? '';
          if (callerId.isNotEmpty) {
            CallSignalingService().rejectCall(to: callerId);
          }
          await FlutterCallkitIncoming.endAllCalls();
        } else if (event is CallEventActionCallEnded) {
          debugPrint('📞 CallKit: Call notification ended/dismissed: $event');
          // Notification dismissed: do NOT reject or end the active call!
        }
      });

      // Token refresh listener
      FirebaseMessaging.instance.onTokenRefresh.listen((newToken) {
        _fcmToken = newToken;
        debugPrint('🔥 Firebase FCM Token refreshed: $_fcmToken');
        final currentUserId = CallSignalingService().userId;
        if (currentUserId.isNotEmpty) {
          syncTokenWithBackend(currentUserId);
        }
      });

      _isInitialized = true;
    } catch (e) {
      debugPrint('⚠️ FcmNotificationService init error: $e');
    }
  }

  Future<void> syncTokenWithBackend(String userId, {String? userName}) async {
    if (kIsWeb || userId.isEmpty) return;
    try {
      if (_fcmToken == null || _fcmToken!.isEmpty) {
        _fcmToken = await FirebaseMessaging.instance.getToken();
      }
      if (_fcmToken == null || _fcmToken!.isEmpty) return;

      final base = AppConfig.apiBaseUrl;
      debugPrint('📲 Syncing FCM Token with backend for user: $userId ($userName)');
      final res = await http.post(
        Uri.parse('$base/users/fcm-token'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'userId': userId,
          'userName': userName,
          'fcmToken': _fcmToken,
        }),
      ).timeout(const Duration(seconds: 10));

      debugPrint('📲 FCM Token sync response: ${res.statusCode}');
    } catch (e) {
      debugPrint('⚠️ FCM Token sync error: $e');
    }
  }

  /// Unregisters FCM token on backend and clears local push credentials so logged-out users never receive calls
  Future<void> unregisterTokenFromBackend({String? userId}) async {
    if (kIsWeb) return;
    try {
      final base = AppConfig.apiBaseUrl;
      final token = _fcmToken ?? await FirebaseMessaging.instance.getToken();
      debugPrint('🗑️ Unregistering FCM token for user $userId (token: $token)');

      if (token != null && token.isNotEmpty) {
        final res = await http.post(
          Uri.parse('$base/users/fcm-token/unregister'),
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode({
            'userId': userId,
            'fcmToken': token,
          }),
        ).timeout(const Duration(seconds: 5));
        debugPrint('🗑️ Backend unregister response: ${res.statusCode}');
      }

      // Delete FCM token from Firebase SDK to ensure no ghost notifications
      try {
        await FirebaseMessaging.instance.deleteToken();
      } catch (e) {
        debugPrint('⚠️ Firebase deleteToken error: $e');
      }
      _fcmToken = null;

      // Disconnect signaling socket & end CallKit calls
      CallSignalingService().dispose();
      await FlutterCallkitIncoming.endAllCalls();
      debugPrint('✅ Successfully unregistered FCM token, disconnected socket, and cleared CallKit');
    } catch (e) {
      debugPrint('⚠️ Error in unregisterTokenFromBackend: $e');
    }
  }

  static Future<void> handleNotificationData(Map<String, dynamic> data) async {
    debugPrint('🔔 FCM Notification Dispatcher: $data');
    final type = data['type']?.toString().toLowerCase();
    final rawTargetRoute = data['targetRoute']?.toString() ?? '';
    final title = (data['title'] ?? '').toString();
    final body = (data['body'] ?? '').toString();
    final combinedText = '$title $body $rawTargetRoute'.toLowerCase();

    // 1. CHAT NOTIFICATION
    if (type == 'chat' || rawTargetRoute.startsWith('/chat')) {
      final senderId = data['senderId']?.toString() ?? data['roomId']?.toString() ?? '';
      final senderName = data['senderName']?.toString() ?? data['title']?.toString() ?? 'Chat';
      final senderRole = data['senderRole']?.toString() ?? 'TECHNICIAN';
      final isGroup = data['isGroup'] == 'true' || data['isGroup'] == true;

      final storage = FlutterSecureStorageServiceImpl();
      final myId = await storage.read(key: 'user_id') ?? await storage.read(key: AppConstants.userIdKey) ?? CallSignalingService().userId;
      final myName = await storage.read(key: 'user_name') ?? await storage.read(key: AppConstants.userNameKey) ?? CallSignalingService().userName;
      final myRole = await storage.read(key: 'user_role') ?? CallSignalingService().userRole;

      if (senderId.isNotEmpty) {
        // WhatsApp-like: Open exact Chat Room
        AppRouter.navigateToRoute(
          '/chat/room',
          extra: {
            'contact': {
              '_id': senderId,
              'id': senderId,
              'name': senderName,
              'role': senderRole,
              'isGroup': isGroup,
            },
            'myId': myId,
            'myName': myName,
            'myRole': myRole,
          },
        );
        return;
      } else {
        AppRouter.navigateToRoute(AppRoutes.chat);
        return;
      }
    }

    // 2. ORDER OR JOB NOTIFICATION -> DIRECT TO WORK PROGRESS / ORDER PAGE
    String? orderId = data['orderId']?.toString() ??
        data['orderNumber']?.toString() ??
        data['jobCode']?.toString() ??
        data['jobId']?.toString() ??
        data['order_id']?.toString() ??
        data['job_code']?.toString();

    // Check if orderId is inside query parameters of rawTargetRoute
    if ((orderId == null || orderId.isEmpty) && rawTargetRoute.contains('orderId=')) {
      try {
        final uri = Uri.parse(rawTargetRoute);
        orderId = uri.queryParameters['orderId'];
      } catch (_) {}
    }

    // Extract order identifier from notification text (e.g. "SK-ORD-38013", "ORD-12345", "#SK-ORD-...")
    if (orderId == null || orderId.isEmpty) {
      final orderRegex = RegExp(r'(?:SK-ORD-|ORD-|TASK-|SRV-|VISIT-|#SK-ORD-|#ORD-)[A-Za-z0-9-]+', caseSensitive: false);
      final match = orderRegex.firstMatch('$title $body');
      if (match != null) {
        orderId = match.group(0);
      } else {
        final colonRegex = RegExp(r'(?:order|job)(?:\s*(?:assigned to|code|id|#|:)\s*)+([A-Za-z0-9#-]+)', caseSensitive: false);
        final colonMatch = colonRegex.firstMatch('$title $body');
        if (colonMatch != null) {
          orderId = colonMatch.group(1);
        }
      }
    }

    // If an order ID was extracted, navigate directly to that order's work progress screen!
    if (orderId != null && orderId.trim().isNotEmpty) {
      final cleanOrderId = orderId.trim();
      final encoded = Uri.encodeComponent(cleanOrderId);
      debugPrint('🚀 Opening Work Progress screen directly for order: $cleanOrderId');
      AppRouter.navigateToRoute(
        '${AppRoutes.workProgress}?orderId=$encoded',
        extra: cleanOrderId,
      );
      return;
    }

    // If it is a job/order assignment or technician portal link without specific orderId, navigate to JobsScreen
    final isJobRelated = type == 'job' ||
        type == 'order' ||
        rawTargetRoute.startsWith('/job') ||
        rawTargetRoute.startsWith('/order') ||
        rawTargetRoute == '/technician' ||
        rawTargetRoute.startsWith('/technician') ||
        combinedText.contains('order') ||
        combinedText.contains('job') ||
        combinedText.contains('assigned');

    if (isJobRelated) {
      debugPrint('🚀 Opening Jobs screen for general job/order notification');
      AppRouter.navigateToRoute(AppRoutes.jobs);
      return;
    }

    // 3. ANNOUNCEMENTS
    if (type == 'announcement' || rawTargetRoute.startsWith('/announcement')) {
      AppRouter.navigateToRoute(AppRoutes.announcements);
      return;
    }

    // 4. EARNINGS / REPORTS
    if (type == 'earnings' || rawTargetRoute.startsWith('/report')) {
      AppRouter.navigateToRoute(AppRoutes.reports);
      return;
    }

    // 5. DEFAULT ROUTE (Fallback safely to home, never navigate to unhandled /technician)
    if (rawTargetRoute.isNotEmpty &&
        rawTargetRoute != '/technician' &&
        !rawTargetRoute.startsWith('/technician') &&
        !rawTargetRoute.contains('technician')) {
      AppRouter.navigateToRoute(rawTargetRoute);
    } else {
      AppRouter.navigateToRoute(AppRoutes.home);
    }
  }

  static Future<void> showLocalNotification({
    required int id,
    required String title,
    required String body,
    String? payload,
    String channelId = 'jobs_channel',
    String channelName = 'Jobs',
  }) async {
    try {
      final androidDetails = AndroidNotificationDetails(
        channelId,
        channelName,
        importance: Importance.max,
        priority: Priority.high,
        playSound: true,
        enableVibration: true,
        styleInformation: BigTextStyleInformation(body),
      );
      final details = NotificationDetails(android: androidDetails);
      await _localNotifs.show(
        id: id,
        title: title,
        body: body,
        notificationDetails: details,
        payload: payload,
      );
    } catch (e) {
      debugPrint('⚠️ Error showing local notification: $e');
    }
  }

  static Future<void> showCallkitCall({
    required String callerId,
    required String callerName,
    required String channel,
    required bool withVideo,
  }) async {
    if (kIsWeb) return;
    try {
      final params = CallKitParams(
        id: channel,
        nameCaller: callerName,
        appName: 'SK CCTV',
        avatar: 'https://cdn-icons-png.flaticon.com/512/3135/3135715.png',
        handle: 'Voice Call',
        type: withVideo ? 1 : 0,
        missedCallNotification: const NotificationParams(
          showNotification: true,
          isShowCallback: false,
          subtitle: 'Missed Call',
          callbackText: 'Call back',
        ),
        duration: 30000,
        extra: <String, dynamic>{
          'from': callerId,
          'callerId': callerId,
          'callerName': callerName,
          'channel': channel,
          'withVideo': withVideo,
        },
        android: const AndroidParams(
          isCustomNotification: false,
          isShowLogo: false,
          ringtonePath: 'system_ringtone_default',
          backgroundColor: '#0F172A',
          actionColor: '#10B981',
          textColor: '#FFFFFF',
          textAccept: 'Accept',
          textDecline: 'Decline',
        ),
      );
      await FlutterCallkitIncoming.showCallkitIncoming(params);
    } catch (e) {
      debugPrint('⚠️ Error showing CallKit: $e');
    }
  }
}
