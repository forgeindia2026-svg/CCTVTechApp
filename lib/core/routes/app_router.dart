import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../core/di/injection_container.dart';
import '../../features/auth/presentation/bloc/auth_bloc.dart';
import '../../features/auth/presentation/bloc/auth_state.dart';
import '../../features/auth/presentation/screens/forgot_password_screen.dart';
import '../../features/auth/presentation/screens/login_screen.dart';
import '../../features/auth/presentation/screens/splash_screen.dart';
import '../../features/before_photos/presentation/bloc/before_photos_bloc.dart';
import '../../features/before_photos/presentation/screens/before_photos_screen.dart';
import '../../features/attendance/presentation/bloc/attendance_bloc.dart';
import '../../features/attendance/presentation/bloc/attendance_event.dart';
import '../../features/attendance/presentation/screens/attendance_history_screen.dart';
import '../../features/dashboard/presentation/bloc/dashboard_bloc.dart';
import '../../features/dashboard/presentation/screens/dashboard_screen.dart';
import '../../features/completion/presentation/bloc/completion_bloc.dart';
import '../../features/completion/presentation/screens/completion_screen.dart';
import '../../features/notifications/presentation/bloc/notifications_bloc.dart';
import '../../features/notifications/presentation/bloc/notifications_event.dart';
import '../../features/notifications/presentation/screens/notifications_screen.dart';
import '../../features/analytics/presentation/screens/performance_analytics_screen.dart';
import '../../features/profile/presentation/bloc/profile_bloc.dart';
import '../../features/profile/presentation/screens/profile_screen.dart';
import '../../features/after_photos/presentation/bloc/after_photos_bloc.dart';
import '../../features/after_photos/presentation/screens/after_photos_screen.dart';
import '../../features/inspection/presentation/bloc/inspection_bloc.dart';
import '../../features/inspection/presentation/screens/inspection_screen.dart';

import '../../features/installation/presentation/bloc/installation_bloc.dart';
import '../../features/installation/presentation/screens/installation_screen.dart';
import '../../features/work_progress/presentation/bloc/work_progress_bloc.dart';
import '../../features/work_progress/presentation/screens/work_progress_screen.dart';
import '../../features/work_progress/presentation/screens/work_status_screen.dart';
import '../../features/jobs/presentation/bloc/jobs_bloc.dart';
import '../../features/jobs/presentation/screens/jobs_screen.dart';
import '../../features/chat/data/services/call_signaling_service.dart';
import '../../features/chat/presentation/screens/chat_conversations_screen.dart';
import '../../features/chat/presentation/screens/chat_room_screen.dart';
import '../../features/chat/presentation/screens/call_screen.dart';
import '../../features/announcements/presentation/screens/announcements_screen.dart';
import '../../features/earnings/presentation/screens/earnings_breakdown_screen.dart';
import '../../features/qr_codes/presentation/screens/qr_codes_screen.dart';
import '../../features/leaderboard/presentation/screens/leaderboard_screen.dart';
import '../../features/attendance/presentation/screens/attendance_duty_screen.dart';
import '../../features/expenses/presentation/bloc/expenses_bloc.dart';
import '../../features/expenses/presentation/screens/my_expenses_screen.dart';
import '../../features/expenses/presentation/screens/claim_expense_screen.dart';
import 'app_routes.dart';

abstract class AppRouter {
  static final GlobalKey<NavigatorState> rootNavigatorKey = GlobalKey<NavigatorState>();
  static String? pendingRoute;
  static Object? pendingExtra;
  static final ValueNotifier<bool> isCallActiveNotifier = ValueNotifier<bool>(false);

  /// Pushes the CallScreen directly on the root navigator.
  /// Bypasses GoRouter so that CallScreen stays cleanly on top of whatever screen is currently open.
  static void pushCallScreen(Map<String, dynamic> extra) {
    if (CallScreen.isScreenMounted) {
      debugPrint('🛡️ CallScreen is already mounted, ignoring duplicate push.');
      return;
    }
    isCallActiveNotifier.value = true;
    CallSignalingService().isInCall = true;
    final nav = rootNavigatorKey.currentState;
    if (nav != null) {
      debugPrint('📞 AppRouter: Pushing CallScreen directly on root navigator');
      nav.push(
        MaterialPageRoute(
          builder: (_) => CallScreen(
            channel: extra['channel'] as String? ?? '',
            contact: (extra['contact'] as Map<String, dynamic>?) ?? {},
            myId: extra['myId'] as String? ?? '',
            myName: extra['myName'] as String? ?? '',
            myRole: extra['myRole'] as String? ?? 'TECHNICIAN',
            withVideo: extra['withVideo'] as bool? ?? false,
            isCaller: extra['isCaller'] as bool? ?? false,
          ),
        ),
      );
    } else {
      debugPrint('⏳ AppRouter: Navigator not ready, storing pending call');
      pendingRoute = AppRoutes.call;
      pendingExtra = extra;
    }
  }

  static void navigateToRoute(String route, {Object? extra}) {
    if (route == AppRoutes.call && extra is Map<String, dynamic>) {
      pushCallScreen(extra);
      return;
    }

    final ctx = rootNavigatorKey.currentContext;
    if (ctx != null && ctx.mounted) {
      GoRouter.of(ctx).push(route, extra: extra);
    } else {
      pendingRoute = route;
      pendingExtra = extra;
    }
  }

  static GoRouter getRouter(AuthBloc authBloc) {
    return GoRouter(
      navigatorKey: rootNavigatorKey,
      initialLocation: AppRoutes.splash,
      refreshListenable: Listenable.merge([
        _GoRouterRefreshStream(authBloc.stream),
        isCallActiveNotifier,
      ]),
      redirect: (context, state) {
        // CRITICAL: Suppress GoRouter redirects during active calls so CallScreen is never wiped or replaced by Dashboard!
        if (CallSignalingService().isInCall || CallScreen.isScreenMounted || isCallActiveNotifier.value || pendingRoute == AppRoutes.call) {
          debugPrint('🛡️ AppRouter redirect: Active call in progress (isInCall=${CallSignalingService().isInCall}, isScreenMounted=${CallScreen.isScreenMounted}, isCallActiveNotifier=${isCallActiveNotifier.value}). Suppressing GoRouter redirect to protect CallScreen.');
          return null;
        }

        final authState = authBloc.state;
        final isSplashLocation = state.matchedLocation == AppRoutes.splash;
        final isLoggingIn = state.matchedLocation == AppRoutes.login;
        final isForgotPassword = state.matchedLocation == AppRoutes.forgotPassword;

        if (authState is AuthInitialState || authState is AuthLoadingState) {
          return isSplashLocation ? null : AppRoutes.splash;
        }

        final isAuthenticated = authState is AuthenticatedState;

        if (!isAuthenticated) {
          if (isLoggingIn || isForgotPassword) {
            return null;
          }
          return AppRoutes.login;
        }

        if (isAuthenticated && (isSplashLocation || isLoggingIn || isForgotPassword)) {
          if (pendingRoute != null && pendingRoute!.isNotEmpty) {
            final route = pendingRoute!;
            final extra = pendingExtra;
            pendingRoute = null;
            pendingExtra = null;
            debugPrint('🚀 AppRouter: Dispatching pending route after auth redirect: $route');
            WidgetsBinding.instance.addPostFrameCallback((_) {
              if (route == AppRoutes.call && extra is Map<String, dynamic>) {
                pushCallScreen(extra);
              } else {
                navigateToRoute(route, extra: extra);
              }
            });
          }
          return AppRoutes.home;
        }

        return null;
      },
      routes: [
        GoRoute(
          path: AppRoutes.splash,
          builder: (context, state) => const SplashScreen(),
        ),
        GoRoute(
          path: AppRoutes.login,
          builder: (context, state) => const LoginScreen(),
        ),
        GoRoute(
          path: AppRoutes.forgotPassword,
          builder: (context, state) => const ForgotPasswordScreen(),
        ),
        GoRoute(
          path: AppRoutes.home,
          builder: (context, state) => MultiBlocProvider(
            providers: [
              BlocProvider<DashboardBloc>(create: (_) => sl<DashboardBloc>()),
              BlocProvider<AttendanceBloc>(
                create: (_) => sl<AttendanceBloc>()..add(const FetchTodayAttendanceEvent()),
              ),
            ],
            child: const DashboardScreen(),
          ),
        ),
        GoRoute(
          path: AppRoutes.jobs,
          builder: (context, state) => BlocProvider<JobsBloc>(
            create: (_) => sl<JobsBloc>(),
            child: const JobsScreen(),
          ),
        ),
        GoRoute(
          path: AppRoutes.workProgress,
          builder: (context, state) {
            final uriOrderId = state.uri.queryParameters['orderId'];
            final String? extraOrderId = state.extra as String?;
            final String orderId = (extraOrderId != null && extraOrderId.trim().isNotEmpty)
                ? extraOrderId.trim()
                : ((uriOrderId != null && uriOrderId.trim().isNotEmpty)
                    ? Uri.decodeComponent(uriOrderId.trim())
                    : '#SK-ORD-67930');
            return BlocProvider<WorkProgressBloc>(
              create: (_) => sl<WorkProgressBloc>(),
              child: WorkProgressScreen(orderId: orderId),
            );
          },
        ),
        GoRoute(
          path: AppRoutes.beforePhotos,
          builder: (context, state) {
            final uriOrderId = state.uri.queryParameters['orderId'];
            final String? extraOrderId = state.extra as String?;
            final String orderId = (extraOrderId != null && extraOrderId.trim().isNotEmpty)
                ? extraOrderId.trim()
                : ((uriOrderId != null && uriOrderId.trim().isNotEmpty)
                    ? Uri.decodeComponent(uriOrderId.trim())
                    : '#ORD-88241');
            return BlocProvider<BeforePhotosBloc>(
              create: (_) => sl<BeforePhotosBloc>(),
              child: BeforePhotosScreen(orderId: orderId),
            );
          },
        ),
        GoRoute(
          path: AppRoutes.inspection,
          builder: (context, state) {
            final uriOrderId = state.uri.queryParameters['orderId'];
            final String? extraOrderId = state.extra as String?;
            final String orderId = (extraOrderId != null && extraOrderId.trim().isNotEmpty)
                ? extraOrderId.trim()
                : ((uriOrderId != null && uriOrderId.trim().isNotEmpty)
                    ? Uri.decodeComponent(uriOrderId.trim())
                    : '#ORD-88241');
            return BlocProvider<InspectionBloc>(
              create: (_) => sl<InspectionBloc>(),
              child: InspectionScreen(orderId: orderId),
            );
          },
        ),
        GoRoute(
          path: AppRoutes.installation,
          builder: (context, state) {
            final uriOrderId = state.uri.queryParameters['orderId'];
            final String? extraOrderId = state.extra as String?;
            final String orderId = (extraOrderId != null && extraOrderId.trim().isNotEmpty)
                ? extraOrderId.trim()
                : ((uriOrderId != null && uriOrderId.trim().isNotEmpty)
                    ? Uri.decodeComponent(uriOrderId.trim())
                    : '#ORD-88241');
            return BlocProvider<InstallationBloc>(
              create: (_) => sl<InstallationBloc>(),
              child: InstallationScreen(orderId: orderId),
            );
          },
        ),
        GoRoute(
          path: AppRoutes.afterPhotos,
          builder: (context, state) {
            final uriOrderId = state.uri.queryParameters['orderId'];
            final String? extraOrderId = state.extra as String?;
            final String orderId = (extraOrderId != null && extraOrderId.trim().isNotEmpty)
                ? extraOrderId.trim()
                : ((uriOrderId != null && uriOrderId.trim().isNotEmpty)
                    ? Uri.decodeComponent(uriOrderId.trim())
                    : '#ORD-88241');
            return BlocProvider<AfterPhotosBloc>(
              create: (_) => sl<AfterPhotosBloc>(),
              child: AfterPhotosScreen(orderId: orderId),
            );
          },
        ),
        GoRoute(
          path: AppRoutes.workStatus,
          builder: (context, state) {
            final uriOrderId = state.uri.queryParameters['orderId'];
            final String? extraOrderId = state.extra as String?;
            final String orderId = (extraOrderId != null && extraOrderId.trim().isNotEmpty)
                ? extraOrderId.trim()
                : ((uriOrderId != null && uriOrderId.trim().isNotEmpty)
                    ? Uri.decodeComponent(uriOrderId.trim())
                    : '#ORD-88241');
            return WorkStatusScreen(orderId: orderId);
          },
        ),
        GoRoute(
          path: AppRoutes.completion,
          builder: (context, state) {
            final uriOrderId = state.uri.queryParameters['orderId'];
            final String? extraOrderId = state.extra as String?;
            final String orderId = (extraOrderId != null && extraOrderId.trim().isNotEmpty)
                ? extraOrderId.trim()
                : ((uriOrderId != null && uriOrderId.trim().isNotEmpty)
                    ? Uri.decodeComponent(uriOrderId.trim())
                    : '#ORD-88241');
            return BlocProvider<CompletionBloc>(
              create: (_) => sl<CompletionBloc>(),
              child: CompletionScreen(orderId: orderId),
            );
          },
        ),
        GoRoute(
          path: AppRoutes.notifications,
          builder: (context, state) => BlocProvider<NotificationsBloc>(
            create: (_) => sl<NotificationsBloc>()..add(const FetchNotificationsEvent()),
            child: const NotificationsScreen(),
          ),
        ),
        GoRoute(
          path: AppRoutes.chat,
          builder: (context, state) => const ChatConversationsScreen(),
          routes: [
            GoRoute(
              path: 'room',
              builder: (context, state) {
                final extra = state.extra as Map<String, dynamic>?;
                final contact = (extra?['contact'] as Map<String, dynamic>?) ?? {};
                final myId = extra?['myId'] as String? ?? '';
                final myName = extra?['myName'] as String? ?? '';
                final myRole = extra?['myRole'] as String? ?? 'TECHNICIAN';
                return ChatRoomScreen(
                  contact: contact,
                  myId: myId,
                  myName: myName,
                  myRole: myRole,
                );
              },
            ),
          ],
        ),
        GoRoute(
          path: AppRoutes.announcements,
          builder: (context, state) => const AnnouncementsScreen(),
        ),
        GoRoute(
          path: AppRoutes.call,
          builder: (context, state) {
            final extra = state.extra as Map<String, dynamic>?;
            final channel = extra?['channel'] as String? ?? '';
            final contact = (extra?['contact'] as Map<String, dynamic>?) ?? {};
            final myId = extra?['myId'] as String? ?? '';
            final myName = extra?['myName'] as String? ?? '';
            final myRole = extra?['myRole'] as String? ?? 'TECHNICIAN';
            final withVideo = extra?['withVideo'] as bool? ?? false;
            final isCaller = extra?['isCaller'] as bool? ?? false;
            return CallScreen(
              channel: channel,
              contact: contact,
              myId: myId,
              myName: myName,
              myRole: myRole,
              withVideo: withVideo,
              isCaller: isCaller,
            );
          },
        ),
        GoRoute(
          path: AppRoutes.profile,
          builder: (context, state) => BlocProvider<ProfileBloc>(
            create: (_) => sl<ProfileBloc>(),
            child: const ProfileScreen(),
          ),
        ),
        GoRoute(
          path: AppRoutes.performanceAnalytics,
          builder: (context, state) => const PerformanceAnalyticsScreen(),
        ),
        GoRoute(
          path: AppRoutes.reports,
          builder: (context, state) => BlocProvider<AttendanceBloc>(
            create: (_) => sl<AttendanceBloc>(),
            child: const AttendanceHistoryScreen(),
          ),
        ),
        GoRoute(
          path: AppRoutes.earningsBreakdown,
          builder: (context, state) {
            final extra = state.extra as Map<String, dynamic>?;
            final monthly = extra?['monthlyEarnings'] as double?;
            final today = extra?['todayEarnings'] as double?;
            return EarningsBreakdownScreen(
              initialMonthlyEarnings: monthly,
              initialTodayEarnings: today,
            );
          },
        ),
        GoRoute(
          path: AppRoutes.qrCodes,
          builder: (context, state) => const QrCodesScreen(),
        ),
        GoRoute(
          path: AppRoutes.leaderboard,
          builder: (context, state) => const LeaderboardScreen(),
        ),
        GoRoute(
          path: AppRoutes.attendanceDuty,
          builder: (context, state) => const AttendanceDutyScreen(),
        ),
        GoRoute(
          path: AppRoutes.expenses,
          builder: (context, state) => const MyExpensesScreen(),
        ),
        GoRoute(
          path: AppRoutes.claimExpense,
          builder: (context, state) => BlocProvider<ExpensesBloc>(
            create: (_) => sl<ExpensesBloc>(),
            child: const ClaimExpenseScreen(),
          ),
        ),
        // Technician route aliases for external notifications and deep-links
        GoRoute(
          path: '/technician',
          redirect: (context, state) => AppRoutes.jobs,
        ),
        GoRoute(
          path: '/technician/orders',
          redirect: (context, state) => AppRoutes.jobs,
        ),
      ],
      errorBuilder: (context, state) {
        debugPrint('⚠️ GoRouter error: ${state.error} for uri: ${state.uri}');
        final loc = state.uri.toString().toLowerCase();
        if (loc.contains('technician') || loc.contains('job') || loc.contains('order')) {
          return BlocProvider<JobsBloc>(
            create: (_) => sl<JobsBloc>(),
            child: const JobsScreen(),
          );
        }
        return MultiBlocProvider(
          providers: [
            BlocProvider<DashboardBloc>(create: (_) => sl<DashboardBloc>()),
            BlocProvider<AttendanceBloc>(
              create: (_) => sl<AttendanceBloc>()..add(const FetchTodayAttendanceEvent()),
            ),
          ],
          child: const DashboardScreen(),
        );
      },
    );
  }
}

class _GoRouterRefreshStream extends ChangeNotifier {
  _GoRouterRefreshStream(Stream<dynamic> stream) {
    notifyListeners();
    stream.asBroadcastStream().listen((_) => notifyListeners());
  }
}
