import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'core/constants/app_config.dart';
import 'core/di/injection_container.dart';
import 'core/routes/app_router.dart';
import 'core/theme/sk_theme.dart';
import 'core/theme/theme_manager.dart';
import 'features/auth/presentation/bloc/auth_bloc.dart';
import 'features/auth/presentation/bloc/auth_state.dart';
import 'features/chat/data/services/call_signaling_service.dart';
import 'features/chat/presentation/widgets/incoming_call_dialog.dart';
import 'core/services/fcm_notification_service.dart';
import 'package:flutter_callkit_incoming/flutter_callkit_incoming.dart';
import 'core/services/flutter_secure_storage_service.dart';
import 'core/constants/app_constants.dart';
import 'l10n/app_localizations.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Live AWS Backend URL
  const String backendUrl = 'https://13.210.104.45.sslip.io/api';

  // Initialize App Configuration to point to live Node.js + MongoDB backend
  AppConfig.initialize(
    environment: Environment.dev,
    apiBaseUrl: backendUrl,
    connectTimeoutMs: 60000,
    receiveTimeoutMs: 60000,
  );

  // Initialize Dependency Injection Container
  await initDependencyInjection();

  // Initialize Firebase & FCM Notification Services
  await FcmNotificationService().initialize();

  // Initialize Theme Preferences
  await ThemeManager.initialize();

  runApp(const SkTechnicianApp());
}

class SkTechnicianApp extends StatelessWidget {
  const SkTechnicianApp({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider<AuthBloc>(
      create: (_) => sl<AuthBloc>(),
      child: Builder(
        builder: (context) {
          final authBloc = context.read<AuthBloc>();
          final router = AppRouter.getRouter(authBloc);

          return ValueListenableBuilder<ThemeMode>(
            valueListenable: ThemeManager.themeModeNotifier,
            builder: (context, currentMode, _) {
              return MaterialApp.router(
                title: 'SK Technology - Technician',
                debugShowCheckedModeBanner: false,
                theme: SkTheme.lightTheme,
                darkTheme: SkTheme.darkTheme,
                themeMode: currentMode,
                routerConfig: router,
                builder: (context, child) => GlobalCallManager(child: child ?? const SizedBox()),
                localizationsDelegates: AppLocalizations.localizationsDelegates,
                supportedLocales: AppLocalizations.supportedLocales,
              );
            },
          );
        },
      ),
    );
  }
}

class GlobalCallManager extends StatefulWidget {
  final Widget child;
  const GlobalCallManager({super.key, required this.child});

  @override
  State<GlobalCallManager> createState() => _GlobalCallManagerState();
}

class _GlobalCallManagerState extends State<GlobalCallManager> {
  StreamSubscription? _subIncomingCall;
  StreamSubscription? _subCallEnded;
  StreamSubscription? _subCallCancelled;
  StreamSubscription? _subOrderApproved;
  StreamSubscription? _subAnnouncement;
  StreamSubscription? _subJobAssigned;
  String? _currentUserId;
  String? _currentUserName;
  String? _currentUserRole;

  @override
  void initState() {
    super.initState();
    final authBloc = context.read<AuthBloc>();
    if (authBloc.state is AuthenticatedState) {
      final user = (authBloc.state as AuthenticatedState).user;
      _currentUserId = user.id;
      _currentUserName = user.name;
      _currentUserRole = user.role;
      CallSignalingService().init(
        userId: user.id,
        userName: user.name,
        userRole: user.role,
      );
      FcmNotificationService().syncTokenWithBackend(user.id);
    }

    _checkActiveCallkitOnLaunch();

    _subIncomingCall = CallSignalingService().incomingCallStream.listen((callData) {
      final isForeground = WidgetsBinding.instance.lifecycleState == AppLifecycleState.resumed;
      final ctx = AppRouter.rootNavigatorKey.currentContext;

      if (isForeground && ctx != null && ctx.mounted) {
        // App is actively open: show beautiful in-app incoming call dialog
        IncomingCallDialog.show(
          ctx,
          callData: callData,
          myId: _currentUserId ?? CallSignalingService().userId,
          myName: _currentUserName ?? CallSignalingService().userName,
          myRole: _currentUserRole ?? CallSignalingService().userRole,
        );
      } else {
        // App is in background or device locked: show CallKit lockscreen alert
        FcmNotificationService.showCallkitCall(
          callerId: callData['callerId']?.toString() ?? callData['from']?.toString() ?? '',
          callerName: callData['callerName']?.toString() ?? callData['fromName']?.toString() ?? 'Incoming Call',
          channel: callData['channel']?.toString() ?? '',
          withVideo: callData['withVideo'] == true || callData['withVideo'] == 'true',
        );
      }
    });

    _subCallEnded = CallSignalingService().callEndedStream.listen((_) {
      FlutterCallkitIncoming.endAllCalls();
    });

    _subCallCancelled = CallSignalingService().callCancelledStream.listen((_) {
      FlutterCallkitIncoming.endAllCalls();
    });

    // Outside Notification for Job Approval & Wallet Earnings
    _subOrderApproved = CallSignalingService().orderApprovedStream.listen((data) {
      FcmNotificationService.showLocalNotification(
        id: DateTime.now().millisecondsSinceEpoch ~/ 1000,
        title: '🎉 Job Approved & ₹ Credited!',
        body: (data['message'] != null && data['message'].toString().isNotEmpty)
            ? data['message'].toString()
            : 'Job ${data['jobCode'] ?? ''} approved! ₹${data['amount'] ?? 500} added to your wallet balance.',
        payload: '/reports',
        channelId: 'earnings_channel',
        channelName: 'Job Approvals & Earnings',
      );
    });

    // Outside Notification for Admin Announcements
    _subAnnouncement = CallSignalingService().announcementStream.listen((data) {
      FcmNotificationService.showLocalNotification(
        id: DateTime.now().millisecondsSinceEpoch ~/ 1000,
        title: '📢 Admin Announcement: ${data['title'] ?? 'Notice'}',
        body: data['description']?.toString() ?? data['message']?.toString() ?? 'New important announcement from admin.',
        payload: '/announcements',
        channelId: 'announcements_channel',
        channelName: 'Announcements',
      );
    });

    // Outside Notification for New Job Assigned
    _subJobAssigned = CallSignalingService().jobAssignedStream.listen((data) {
      FcmNotificationService.showLocalNotification(
        id: DateTime.now().millisecondsSinceEpoch ~/ 1000,
        title: '📋 New Job Assigned!',
        body: data['message']?.toString() ?? 'A new job has been assigned to you. Tap to view details.',
        payload: '/jobs',
        channelId: 'jobs_channel',
        channelName: 'Job Assignments',
      );
    });
  }

  Future<void> _checkActiveCallkitOnLaunch() async {
    if (kIsWeb) return;
    try {
      final activeCalls = await FlutterCallkitIncoming.activeCalls();
      if (activeCalls.isNotEmpty) {
        final dynamic rawCall = activeCalls.first;
        Map<dynamic, dynamic> extra = {};
        String channel = '';
        String callerId = '';
        String callerName = 'Incoming Call';
        bool withVideo = false;

        if (rawCall is Map) {
          extra = (rawCall['extra'] as Map?) ?? {};
          channel = extra['channel']?.toString() ?? rawCall['id']?.toString() ?? '';
          callerId = extra['callerId']?.toString() ?? extra['from']?.toString() ?? '';
          callerName = extra['callerName']?.toString() ?? rawCall['nameCaller']?.toString() ?? 'Incoming Call';
          withVideo = extra['withVideo'] == true || extra['withVideo'] == 'true';
        } else {
          try {
            final dynamic d = rawCall;
            extra = (d.extra as Map?) ?? {};
            channel = extra['channel']?.toString() ?? d.id?.toString() ?? '';
            callerId = extra['callerId']?.toString() ?? extra['from']?.toString() ?? '';
            callerName = extra['callerName']?.toString() ?? d.nameCaller?.toString() ?? 'Incoming Call';
            withVideo = extra['withVideo'] == true || extra['withVideo'] == 'true';
          } catch (_) {}
        }

        if (channel.isNotEmpty && callerId.isNotEmpty) {
          final storage = FlutterSecureStorageServiceImpl();
          final myId = _currentUserId ?? await storage.read(key: AppConstants.userIdKey) ?? await storage.read(key: 'user_id') ?? '';
          final myName = _currentUserName ?? await storage.read(key: AppConstants.userNameKey) ?? await storage.read(key: 'user_name') ?? 'Technician';
          final myRole = _currentUserRole ?? await storage.read(key: 'user_role') ?? 'TECHNICIAN';

          if (myId.isNotEmpty) {
            CallSignalingService().init(userId: myId, userName: myName, userRole: myRole);
          }
          CallSignalingService().isInCall = true;
          CallSignalingService().acceptCall(to: callerId);
          try {
            await FlutterCallkitIncoming.setCallConnected(channel);
          } catch (_) {}
          final callData = {
            'channel': channel,
            'contact': {
              'id': callerId,
              '_id': callerId,
              'name': callerName,
              'role': 'CALLER',
            },
            'myId': myId,
            'myName': myName,
            'myRole': myRole,
            'withVideo': withVideo,
            'isCaller': false,
          };
          AppRouter.pushCallScreen(callData);
        }
      }
    } catch (e) {
      debugPrint('⚠️ Error checking active callkit calls: $e');
    }
  }

  @override
  void dispose() {
    _subIncomingCall?.cancel();
    _subCallEnded?.cancel();
    _subCallCancelled?.cancel();
    _subOrderApproved?.cancel();
    _subAnnouncement?.cancel();
    _subJobAssigned?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<AuthBloc, AuthState>(
      listener: (context, state) {
        if (state is AuthenticatedState) {
          _currentUserId = state.user.id;
          _currentUserName = state.user.name;
          _currentUserRole = state.user.role;
          CallSignalingService().init(
            userId: state.user.id,
            userName: state.user.name,
            userRole: state.user.role,
          );
          FcmNotificationService().syncTokenWithBackend(state.user.id);
        } else if (state is UnauthenticatedState) {
          _currentUserId = null;
          CallSignalingService().dispose();
        }
      },
      child: widget.child,
    );
  }
}
