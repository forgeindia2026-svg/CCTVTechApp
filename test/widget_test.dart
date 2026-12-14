import 'package:flutter_test/flutter_test.dart';
import 'package:sktechapp/core/constants/app_config.dart';
import 'package:sktechapp/core/constants/app_constants.dart';
import 'package:sktechapp/core/routes/app_routes.dart';

void main() {
  group('Core Foundation Tests', () {
    test('AppConfig initialization test', () {
      AppConfig.initialize(
        environment: Environment.dev,
        apiBaseUrl: 'https://test.sktech.com',
      );

      expect(AppConfig.environment, Environment.dev);
      expect(AppConfig.apiBaseUrl, 'https://test.sktech.com');
      expect(AppConfig.isDev, isTrue);
      expect(AppConfig.isProd, isFalse);
    });

    test('AppRoutes constants test', () {
      expect(AppRoutes.splash, '/splash');
      expect(AppRoutes.login, '/login');
      expect(AppRoutes.home, '/home');
      expect(AppRoutes.workProgress, '/work-progress');
      expect(AppRoutes.notifications, '/notifications');
      expect(AppRoutes.chat, '/chat');
      expect(AppRoutes.profile, '/profile');
    });

    test('AppConstants key prefix test', () {
      expect(AppConstants.tokenKey, contains('sk_tech_'));
      expect(AppConstants.refreshTokenKey, contains('sk_tech_'));
    });
  });
}
